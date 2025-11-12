import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// 🌸💚 Whimsical colors
const Color kPrimaryGreen = Color(0xFF4CAF50);
const Color kPrimaryPink = Color(0xFFFF6B9D);
const Color kCreamyWhite = Color(0xFFFFF8F0);

class AddressManagementScreen extends StatefulWidget {
  final bool isSelectMode; // True if selecting address for checkout

  const AddressManagementScreen({
    super.key,
    this.isSelectMode = false,
  });

  @override
  State<AddressManagementScreen> createState() => _AddressManagementScreenState();
}

class _AddressManagementScreenState extends State<AddressManagementScreen> {
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Addresses')),
        body: const Center(child: Text('Please login first')),
      );
    }

    return Scaffold(
      backgroundColor: kCreamyWhite,
      appBar: AppBar(
        title: Text(widget.isSelectMode ? 'Select Address' : 'My Addresses'),
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('addresses')
            .where('userId', isEqualTo: _currentUser!.uid)
            .orderBy('isDefault', descending: true)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: kPrimaryGreen),
            );
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final addresses = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: addresses.length,
            itemBuilder: (context, index) {
              final addressData = addresses[index].data() as Map<String, dynamic>;
              final addressId = addresses[index].id;

              return _buildAddressCard(addressData, addressId);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAddressDialog(),
        backgroundColor: kPrimaryPink,
        icon: const Icon(Icons.add),
        label: const Text('Add Address'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No addresses yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your delivery address',
            style: TextStyle(fontSize: 16, color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddAddressDialog(),
            icon: const Icon(Icons.add),
            label: const Text('Add Address'),
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryPink,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(Map<String, dynamic> addressData, String addressId) {
    final bool isDefault = addressData['isDefault'] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isDefault
            ? BorderSide(color: kPrimaryGreen, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: widget.isSelectMode
            ? () => Navigator.pop(context, addressData)
            : null,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: isDefault ? kPrimaryGreen : Colors.grey[600],
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      addressData['fullName'] ?? 'No Name',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (isDefault)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: kPrimaryGreen.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kPrimaryGreen),
                      ),
                      child: Text(
                        'DEFAULT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: kPrimaryGreen,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              // Phone Number
              Row(
                children: [
                  Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    addressData['phoneNumber'] ?? '',
                    style: TextStyle(fontSize: 15, color: Colors.grey[700]),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Full Address
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.home, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${addressData['streetAddress']}, ${addressData['barangay']}, ${addressData['city']}, ${addressData['province']} ${addressData['zipCode']}',
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  if (!isDefault)
                    OutlinedButton.icon(
                      onPressed: () => _setAsDefault(addressId),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Set as Default'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kPrimaryGreen,
                        side: BorderSide(color: kPrimaryGreen),
                      ),
                    ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => _showEditAddressDialog(addressData, addressId),
                    icon: const Icon(Icons.edit_outlined),
                    color: Colors.blue,
                  ),
                  IconButton(
                    onPressed: () => _deleteAddress(addressId),
                    icon: const Icon(Icons.delete_outline),
                    color: Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddAddressDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditAddressScreen(),
      ),
    );
  }

  void _showEditAddressDialog(Map<String, dynamic> addressData, String addressId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditAddressScreen(
          addressData: addressData,
          addressId: addressId,
        ),
      ),
    );
  }

  Future<void> _setAsDefault(String addressId) async {
    try {
      // Remove default from all addresses
      final batch = FirebaseFirestore.instance.batch();

      final addresses = await FirebaseFirestore.instance
          .collection('addresses')
          .where('userId', isEqualTo: _currentUser!.uid)
          .get();

      for (var doc in addresses.docs) {
        batch.update(doc.reference, {'isDefault': false});
      }

      // Set new default
      batch.update(
        FirebaseFirestore.instance.collection('addresses').doc(addressId),
        {'isDefault': true},
      );

      await batch.commit();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Default address updated')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _deleteAddress(String addressId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Address'),
        content: const Text('Are you sure you want to delete this address?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await FirebaseFirestore.instance
            .collection('addresses')
            .doc(addressId)
            .delete();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Address deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }
}

// ============================================
// Add/Edit Address Form Screen
// ============================================

class AddEditAddressScreen extends StatefulWidget {
  final Map<String, dynamic>? addressData;
  final String? addressId;

  const AddEditAddressScreen({
    super.key,
    this.addressData,
    this.addressId,
  });

  @override
  State<AddEditAddressScreen> createState() => _AddEditAddressScreenState();
}

class _AddEditAddressScreenState extends State<AddEditAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  late TextEditingController _fullNameController;
  late TextEditingController _phoneController;
  late TextEditingController _streetController;
  late TextEditingController _barangayController;
  late TextEditingController _cityController;
  late TextEditingController _provinceController;
  late TextEditingController _zipController;
  bool _isDefault = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fullNameController = TextEditingController(
      text: widget.addressData?['fullName'] ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.addressData?['phoneNumber'] ?? '',
    );
    _streetController = TextEditingController(
      text: widget.addressData?['streetAddress'] ?? '',
    );
    _barangayController = TextEditingController(
      text: widget.addressData?['barangay'] ?? '',
    );
    _cityController = TextEditingController(
      text: widget.addressData?['city'] ?? '',
    );
    _provinceController = TextEditingController(
      text: widget.addressData?['province'] ?? '',
    );
    _zipController = TextEditingController(
      text: widget.addressData?['zipCode'] ?? '',
    );
    _isDefault = widget.addressData?['isDefault'] ?? false;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _barangayController.dispose();
    _cityController.dispose();
    _provinceController.dispose();
    _zipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isEditing = widget.addressId != null;

    return Scaffold(
      backgroundColor: kCreamyWhite,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Address' : 'Add New Address'),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildTextField(
              controller: _fullNameController,
              label: 'Full Name',
              icon: Icons.person,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _phoneController,
              label: 'Phone Number',
              icon: Icons.phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _streetController,
              label: 'Street Address',
              icon: Icons.home,
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _barangayController,
              label: 'Barangay',
              icon: Icons.location_city,
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _cityController,
                    label: 'City',
                    icon: Icons.location_on,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _zipController,
                    label: 'Zip Code',
                    icon: Icons.pin_drop,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _buildTextField(
              controller: _provinceController,
              label: 'Province',
              icon: Icons.map,
            ),
            const SizedBox(height: 24),

            // Set as Default Checkbox
            CheckboxListTile(
              title: const Text('Set as default address'),
              value: _isDefault,
              onChanged: (value) => setState(() => _isDefault = value ?? false),
              activeColor: kPrimaryGreen,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              tileColor: Colors.white,
            ),

            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveAddress,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryPink,
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  isEditing ? 'Update Address' : 'Save Address',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;
    if (_currentUser == null) return;

    setState(() => _isLoading = true);

    try {
      final addressData = {
        'userId': _currentUser!.uid,
        'fullName': _fullNameController.text.trim(),
        'phoneNumber': _phoneController.text.trim(),
        'streetAddress': _streetController.text.trim(),
        'barangay': _barangayController.text.trim(),
        'city': _cityController.text.trim(),
        'province': _provinceController.text.trim(),
        'zipCode': _zipController.text.trim(),
        'isDefault': _isDefault,
        'createdAt': DateTime.now().toIso8601String(),
      };

      if (widget.addressId != null) {
        // Update existing address
        await FirebaseFirestore.instance
            .collection('addresses')
            .doc(widget.addressId)
            .update(addressData);
      } else {
        // Add new address
        await FirebaseFirestore.instance
            .collection('addresses')
            .add(addressData);
      }

      // If set as default, remove default from others
      if (_isDefault) {
        final addresses = await FirebaseFirestore.instance
            .collection('addresses')
            .where('userId', isEqualTo: _currentUser!.uid)
            .get();

        final batch = FirebaseFirestore.instance.batch();
        for (var doc in addresses.docs) {
          if (doc.id != widget.addressId) {
            batch.update(doc.reference, {'isDefault': false});
          }
        }
        await batch.commit();
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.addressId != null
                ? 'Address updated successfully'
                : 'Address added successfully'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}