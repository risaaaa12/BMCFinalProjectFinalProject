import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// 🌸💚 Whimsical colors
const Color kPrimaryGreen = Color(0xFF4CAF50);
const Color kPrimaryPink = Color(0xFFFF6B9D);
const Color kLightPink = Color(0xFFFFB3D9);

class OrderCard extends StatelessWidget {
  final Map<String, dynamic> orderData;

  const OrderCard({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    // Date formatting
    final Timestamp? timestamp = orderData['createdAt'];
    final String formattedDate = timestamp != null
        ? DateFormat('MM/dd/yyyy - hh:mm a').format(timestamp.toDate())
        : 'Date not available';

    final double totalPrice = _getTotalPrice();
    final int itemCount = _getItemCount();
    final String status = _getStatus();
    final Color statusColor = _getStatusColor(status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          // Navigate to OrderDetailScreen (replace with your screen)
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OrderDetailScreen(orderData: orderData),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                kPrimaryGreen.withOpacity(0.03),
              ],
            ),
          ),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: Total price, items, and date
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total: ₱${totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Color(0xFF2C3E50),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Items: $itemCount',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Status Badge
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: statusColor.withOpacity(0.5),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getStatusIcon(status),
                      size: 16,
                      color: statusColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatStatus(status),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _getTotalPrice() {
    final price = orderData['totalPrice'] ??
        orderData['total'] ??
        orderData['totalAmount'] ??
        orderData['amount'] ??
        0;
    return (price as num).toDouble();
  }

  int _getItemCount() {
    if (orderData['itemCount'] != null) {
      return orderData['itemCount'] as int;
    }
    if (orderData['items'] != null && orderData['items'] is List) {
      return (orderData['items'] as List).length;
    }
    if (orderData['cartItems'] != null && orderData['cartItems'] is List) {
      return (orderData['cartItems'] as List).length;
    }
    return 0;
  }

  String _getStatus() {
    final status = orderData['status'];
    if (status == null || status.toString().isEmpty) return 'pending';
    return status.toString().toLowerCase();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
      case 'completed':
        return kPrimaryGreen;
      case 'processing':
      case 'confirmed':
        return Colors.blue;
      case 'to_ship':
      case 'shipping':
      case 'out_for_delivery':
        return Colors.orange;
      case 'cancelled':
      case 'failed':
        return Colors.red;
      case 'pending':
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
      case 'completed':
        return Icons.check_circle;
      case 'processing':
      case 'confirmed':
        return Icons.hourglass_empty;
      case 'to_ship':
      case 'shipping':
      case 'out_for_delivery':
        return Icons.local_shipping;
      case 'cancelled':
      case 'failed':
        return Icons.cancel;
      case 'pending':
      default:
        return Icons.pending;
    }
  }

  String _formatStatus(String status) {
    switch (status.toLowerCase()) {
      case 'to_ship':
        return 'To Ship';
      case 'out_for_delivery':
        return 'Out for Delivery';
      case 'processing':
        return 'Processing';
      case 'delivered':
        return 'Delivered';
      case 'cancelled':
        return 'Cancelled';
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'completed':
        return 'Completed';
      default:
        return status.substring(0, 1).toUpperCase() +
            status.substring(1);
    }
  }
}

class OrderDetailScreen extends StatelessWidget {
  final Map<String, dynamic> orderData;
  const OrderDetailScreen({super.key, required this.orderData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          'Order details for: ${orderData['id'] ?? 'Unknown'}',
          style: const TextStyle(fontSize: 16),
        ),
      ),
    );
  }
}
