import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math';

class AdminOrderScreen extends StatefulWidget {
  const AdminOrderScreen({super.key});

  @override
  State<AdminOrderScreen> createState() => _AdminOrderScreenState();
}

class _AdminOrderScreenState extends State<AdminOrderScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      final orderDoc = await _firestore.collection('orders').doc(orderId).get();
      final orderData = orderDoc.data();
      final userId = orderData?['userId'];


      await _firestore.collection('orders').doc(orderId).update({
        'status': newStatus,
      });

      if (userId != null) {
        await _firestore.collection('notifications').add({
          'userId': userId,
          'title': 'Order Status Updated',
          'body': 'Your order ($orderId) has been updated to "$newStatus".',
          'orderId': orderId,
          'createdAt': FieldValue.serverTimestamp(),
          'isRead': false,
        });
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
          Text('Order status updated to "$newStatus" and user notified!'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _showStatusDialog(String orderId, String currentStatus) {
    const statuses = [
      'Pending',
      'Processing',
      'Shipped',
      'Delivered',
      'Cancelled'
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Update Order Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: statuses.map((status) {
              return ListTile(
                title: Text(status),
                trailing: currentStatus == status
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  _updateOrderStatus(orderId, status);
                  Navigator.of(dialogContext).pop();
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            )
          ],
        );
      },
    );
  }

  Widget _buildStatusButtons(String orderId, String currentStatus) {
    switch (currentStatus.toLowerCase()) {
      case 'pending':
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ElevatedButton.icon(
              onPressed: () => _updateOrderStatus(orderId, 'Processing'),
              icon: const Icon(Icons.play_arrow, size: 16),
              label: const Text('Process', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _updateOrderStatus(orderId, 'Cancelled'),
              icon: const Icon(Icons.cancel, size: 16),
              label: const Text('Cancel', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, size: 18),
              onPressed: () => _showStatusDialog(orderId, currentStatus),
              tooltip: 'More options',
            ),
          ],
        );

      case 'processing':
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ElevatedButton.icon(
              onPressed: () => _updateOrderStatus(orderId, 'Shipped'),
              icon: const Icon(Icons.local_shipping, size: 16),
              label: const Text('Ship', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _updateOrderStatus(orderId, 'Cancelled'),
              icon: const Icon(Icons.cancel, size: 16),
              label: const Text('Cancel', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, size: 18),
              onPressed: () => _showStatusDialog(orderId, currentStatus),
              tooltip: 'More options',
            ),
          ],
        );

      case 'shipped':
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            ElevatedButton.icon(
              onPressed: () => _updateOrderStatus(orderId, 'Delivered'),
              icon: const Icon(Icons.check_circle, size: 16),
              label: const Text('Deliver', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, size: 18),
              onPressed: () => _showStatusDialog(orderId, currentStatus),
              tooltip: 'More options',
            ),
          ],
        );

      case 'delivered':
      case 'cancelled':
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: currentStatus.toLowerCase() == 'delivered'
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: currentStatus.toLowerCase() == 'delivered'
                      ? Colors.green
                      : Colors.red,
                ),
              ),
              child: Text(
                '${currentStatus.toLowerCase() == 'delivered' ? '✓' : '✗'} Completed',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: currentStatus.toLowerCase() == 'delivered'
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.more_vert, size: 18),
              onPressed: () => _showStatusDialog(orderId, currentStatus),
              tooltip: 'Change status',
            ),
          ],
        );

      default:
        return IconButton(
          icon: const Icon(Icons.edit, size: 18),
          onPressed: () => _showStatusDialog(orderId, currentStatus),
          tooltip: 'Update status',
        );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Processing':
        return Colors.blue;
      case 'Shipped':
        return Colors.deepPurple;
      case 'Delivered':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Orders'),
        centerTitle: true,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_bag_outlined,
                      size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No orders found.',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final orderData = order.data() as Map<String, dynamic>;
              final String orderId = order.id;
              final String status = orderData['status'] ?? 'Pending';
              final double total = (orderData['totalPrice'] ?? 0).toDouble();
              final Timestamp? timestamp = orderData['createdAt'];
              final String formattedDate = timestamp != null
                  ? DateFormat('MM/dd/yyyy - hh:mm a')
                  .format(timestamp.toDate())
                  : 'Unknown date';

              final List<dynamic>? items = orderData['items'];

              return Card(
                margin:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  childrenPadding: const EdgeInsets.all(16),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Order #${orderId.substring(0, min(8, orderId.length))}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Chip(
                        label: Text(
                          status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: _statusColor(status),
                        padding:
                        const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total: ₱${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formattedDate,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  children: [
                    if (items != null && items.isNotEmpty) ...[
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Order Items:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...items.map((item) {
                        final itemData = item as Map<String, dynamic>;
                        final name = itemData['name'] ?? 'Unnamed';
                        final price = (itemData['price'] ?? 0).toDouble();
                        final qty = itemData['quantity'] ?? 1;

                        return Padding(
                          padding:
                          const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            children: [
                              const Icon(Icons.circle,
                                  size: 6, color: Colors.grey),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  name,
                                  style:
                                  const TextStyle(fontSize: 13),
                                ),
                              ),
                              Text(
                                '₱${price.toStringAsFixed(2)} × $qty',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: 16),
                    ],
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      crossAxisAlignment:
                      CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Actions:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child:
                            _buildStatusButtons(orderId, status),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
