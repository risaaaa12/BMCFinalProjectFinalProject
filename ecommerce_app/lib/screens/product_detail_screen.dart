import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:google_fonts/google_fonts.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> productData;
  final String productId;

  const ProductDetailScreen({
    super.key,
    required this.productData,
    required this.productId,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  void _incrementQuantity() => setState(() => _quantity++);
  void _decrementQuantity() {
    if (_quantity > 1) setState(() => _quantity--);
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context, listen: false);
    final name = widget.productData['name'];
    final description = widget.productData['description'];
    final imageUrl = widget.productData['imageUrl'];
    final price = (widget.productData['price'] as num).toDouble();

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Image.network(imageUrl),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(name,
                      style: GoogleFonts.poppins(
                          fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('₱${price.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                          fontSize: 20, color: Colors.grey)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: _decrementQuantity),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text('$_quantity',
                            style: GoogleFonts.poppins(
                                fontSize: 24, fontWeight: FontWeight.bold)),
                      ),
                      IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: _incrementQuantity),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () {
                      cart.addToCart({
                        'id': widget.productId,
                        'name': name,
                        'price': price,
                        'imageUrl': imageUrl,
                      }, quantity: _quantity);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text('Added $_quantity x $name to cart!'),
                        duration: const Duration(seconds: 2),
                      ));
                    },
                    icon: const Icon(Icons.shopping_cart_outlined),
                    label: const Text('Add to Cart'),
                    style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(height: 20),
                  Text(description,
                      style: GoogleFonts.poppins(
                          fontSize: 16, color: Colors.black87))
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
