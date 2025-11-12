import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:intl/intl.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String _selectedPaymentMethod = 'COD';
  final currencyFormat = NumberFormat.currency(locale: 'en_PH', symbol: '₱');

  // Track selected items
  Set<String> _selectedItems = {};
  bool _selectAll = false;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: const Color(0xFFFF6B9D),
      ),
      body: cartProvider.items.isEmpty
          ? const Center(
        child: Text(
          'Your cart is empty 🛍️',
          style: TextStyle(fontSize: 16),
        ),
      )
          : Column(
        children: [
          // Select All Checkbox
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(
                bottom: BorderSide(color: Colors.grey[300]!),
              ),
            ),
            child: Row(
              children: [
                Checkbox(
                  value: _selectAll,
                  activeColor: const Color(0xFFFF6B9D),
                  onChanged: (value) {
                    setState(() {
                      _selectAll = value ?? false;
                      if (_selectAll) {
                        _selectedItems = cartProvider.items.map((item) => item.id).toSet();
                      } else {
                        _selectedItems.clear();
                      }
                    });
                  },
                ),
                const Text(
                  'Select All',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_selectedItems.length} selected',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Cart Items List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: cartProvider.items.length,
              itemBuilder: (context, index) {
                final item = cartProvider.items[index];
                final isSelected = _selectedItems.contains(item.id);

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        // Checkbox
                        Checkbox(
                          value: isSelected,
                          activeColor: const Color(0xFFFF6B9D),
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selectedItems.add(item.id);
                              } else {
                                _selectedItems.remove(item.id);
                              }
                              // Update select all checkbox
                              _selectAll = _selectedItems.length == cartProvider.items.length;
                            });
                          },
                        ),

                        // Product Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                currencyFormat.format(item.price),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Total: ${currencyFormat.format(item.price * item.quantity)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4CAF50),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Quantity Controls
                        Column(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                cartProvider.removeItem(item.id);
                                setState(() {
                                  _selectedItems.remove(item.id);
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Item removed from cart'),
                                    duration: Duration(seconds: 1),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 8),
                            Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 20),
                                    onPressed: () => cartProvider.decreaseItem(item.id),
                                    padding: const EdgeInsets.all(4),
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    child: Text(
                                      '${item.quantity}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 20),
                                    onPressed: () => cartProvider.increaseItem(item.id),
                                    padding: const EdgeInsets.all(4),
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // Bottom Checkout Summary
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRow('Subtotal', _calculateSelectedSubtotal(cartProvider)),
            _buildRow('VAT (12%)', _calculateSelectedVat(cartProvider)),
            const Divider(),
            _buildRow('Total', _calculateSelectedTotal(cartProvider), isBold: true, fontSize: 18),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: _selectedItems.isEmpty
                  ? null
                  : () => _showCheckoutConfirmation(context, cartProvider),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B9D),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                _selectedItems.isEmpty
                    ? 'Select items to checkout'
                    : 'Proceed to Checkout (${_selectedItems.length})',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Calculate totals for selected items only
  double _calculateSelectedSubtotal(CartProvider cartProvider) {
    return cartProvider.items
        .where((item) => _selectedItems.contains(item.id))
        .fold(0.0, (sum, item) => sum + (item.price * item.quantity));
  }

  double _calculateSelectedVat(CartProvider cartProvider) {
    return _calculateSelectedSubtotal(cartProvider) * 0.12;
  }

  double _calculateSelectedTotal(CartProvider cartProvider) {
    final subtotal = _calculateSelectedSubtotal(cartProvider);
    return subtotal + (subtotal * 0.12);
  }

  Widget _buildRow(String label, double value,
      {bool isBold = false, double fontSize = 15}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            NumberFormat.currency(locale: 'en_PH', symbol: '₱').format(value),
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckoutConfirmation(BuildContext context, CartProvider cartProvider) {
    showDialog(
      context: context,
      builder: (context) {
        String selectedPayment = _selectedPaymentMethod;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Select Payment Method',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Amount:'),
                            Text(
                              NumberFormat.currency(locale: 'en_PH', symbol: '₱')
                                  .format(_calculateSelectedTotal(cartProvider)),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF4CAF50),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildPaymentOption('COD', 'Cash on Delivery', Icons.money, selectedPayment,
                          (value) {
                        setDialogState(() {
                          selectedPayment = value;
                        });
                      }),
                  const SizedBox(height: 12),
                  _buildPaymentOption('GCash', 'GCash', Icons.phone_android, selectedPayment,
                          (value) {
                        setDialogState(() {
                          selectedPayment = value;
                        });
                      }),
                  const SizedBox(height: 12),
                  _buildPaymentOption('Bank', 'Bank Transfer', Icons.account_balance,
                      selectedPayment, (value) {
                        setDialogState(() {
                          selectedPayment = value;
                        });
                      }),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    setState(() => _selectedPaymentMethod = selectedPayment);

                    try {
                      // Get selected items to checkout
                      final selectedCartItems = cartProvider.items
                          .where((item) => _selectedItems.contains(item.id))
                          .toList();

                      // You'll need to update your placeOrder method to accept selected items
                      await cartProvider.placeOrder(
                        paymentMethod: selectedPayment,
                        selectedItems: selectedCartItems,
                      );

                      if (context.mounted) {
                        // Clear selected items after successful checkout
                        setState(() {
                          _selectedItems.clear();
                          _selectAll = false;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Order placed successfully via $selectedPayment! 🎉'),
                            backgroundColor: const Color(0xFF4CAF50),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                        Navigator.pop(context);
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B9D)),
                  child: const Text('Place Order', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildPaymentOption(
      String value, String label, IconData icon, String selectedValue, Function(String) onTap) {
    final isSelected = selectedValue == value;
    return InkWell(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? const Color(0xFFFF6B9D) : Colors.grey[300]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(10),
          color: isSelected ? const Color(0xFFFF6B9D).withOpacity(0.1) : Colors.white,
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: isSelected ? const Color(0xFFFF6B9D) : Colors.grey, width: 2),
                color: isSelected ? const Color(0xFFFF6B9D) : Colors.white,
              ),
              child: isSelected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Icon(icon, color: isSelected ? const Color(0xFFFF6B9D) : Colors.grey[600], size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? const Color(0xFFFF6B9D) : Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}