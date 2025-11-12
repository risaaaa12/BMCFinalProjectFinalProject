import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartItem {
  final String id;
  final String name;
  final double price;
  int quantity;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1,
  });
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0, (sum, item) => sum + item.price * item.quantity);

  double get vat => subtotal * 0.12;

  double get totalPriceWithVat => subtotal + vat;

  void addToCart(Map<String, dynamic> product, {int quantity = 1}) {
    final index = _items.indexWhere((item) => item.id == product['id']);
    if (index != -1) {
      _items[index].quantity += quantity;
    } else {
      _items.add(CartItem(
        id: product['id'],
        name: product['name'],
        price: (product['price'] as num).toDouble(),
        quantity: quantity,
      ));
    }
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void decreaseItem(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void increaseItem(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index != -1) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  // Remove selected items from cart
  void removeSelectedItems(List<CartItem> selectedItems) {
    final selectedIds = selectedItems.map((item) => item.id).toSet();
    _items.removeWhere((item) => selectedIds.contains(item.id));
    notifyListeners();
  }

  Future<void> placeOrder({
    String paymentMethod = 'COD',
    required List<CartItem> selectedItems,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('User not logged in.');

    if (selectedItems.isEmpty) {
      throw Exception('No items selected for checkout.');
    }

    // Calculate totals for selected items only
    final selectedSubtotal = selectedItems.fold(
      0.0,
          (sum, item) => sum + (item.price * item.quantity),
    );
    final selectedVat = selectedSubtotal * 0.12;
    final selectedTotal = selectedSubtotal + selectedVat;

    final ordersRef = FirebaseFirestore.instance.collection('orders');
    await ordersRef.add({
      'userId': user.uid,
      'items': selectedItems
          .map((item) => {
        'id': item.id,
        'name': item.name,
        'price': item.price,
        'quantity': item.quantity,
      })
          .toList(),
      'subtotal': selectedSubtotal,
      'vat': selectedVat,
      'total': selectedTotal,
      'paymentMethod': paymentMethod,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Remove only the selected items from cart
    removeSelectedItems(selectedItems);
  }
}