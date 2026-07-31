import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/rates_provider.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _productFormKey = GlobalKey<FormState>();
  final _ratesFormKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();
  final categoryController = TextEditingController();
  final purityController = TextEditingController();
  final descriptionController = TextEditingController();
  final weightController = TextEditingController();
  final makingChargesController = TextEditingController();

  final goldRateController = TextEditingController();
  final silverRateController = TextEditingController();

  bool isProductAvailable = true;
  bool isSavingProduct = false;
  bool isUpdatingRates = false;

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
    categoryController.dispose();
    purityController.dispose();
    descriptionController.dispose();
    weightController.dispose();
    makingChargesController.dispose();
    goldRateController.dispose();
    silverRateController.dispose();
    super.dispose();
  }

  Future<void> _addProduct() async {
    if (!_productFormKey.currentState!.validate()) return;

    setState(() => isSavingProduct = true);

    final productProvider = context.read<ProductProvider>();

    final error = await productProvider.addProduct(
      name: nameController.text.trim(),
      image: imageController.text.trim(),
      price: double.tryParse(priceController.text.trim()) ?? 0,
      isAvailable: isProductAvailable,
      category: categoryController.text.trim().isEmpty
          ? 'General'
          : categoryController.text.trim(),
      purity: purityController.text.trim(),
      description: descriptionController.text.trim(),
      weight: double.tryParse(weightController.text.trim()) ?? 0,
      makingCharges: double.tryParse(makingChargesController.text.trim()) ?? 0,
    );

    if (!mounted) return;

    setState(() => isSavingProduct = false);

    if (error != null) {
      _showMessage(error);
      return;
    }

    _clearProductForm();
    _showMessage('Product added successfully ✅');
  }

  Future<void> _updateRates() async {
    if (!_ratesFormKey.currentState!.validate()) return;

    setState(() => isUpdatingRates = true);

    try {
      await FirebaseFirestore.instance.collection('settings').doc('rates').set({
        'gold': double.tryParse(goldRateController.text.trim()) ?? 0,
        'silver': double.tryParse(silverRateController.text.trim()) ?? 0,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;

      await context.read<RatesProvider>().refreshRates();

      goldRateController.clear();
      silverRateController.clear();

      _showMessage('Live rates updated ✅');
    } catch (_) {
      _showMessage('Unable to update rates.');
    } finally {
      if (mounted) {
        setState(() => isUpdatingRates = false);
      }
    }
  }

  void _clearProductForm() {
    nameController.clear();
    priceController.clear();
    imageController.clear();
    categoryController.clear();
    purityController.clear();
    descriptionController.clear();
    weightController.clear();
    makingChargesController.clear();

    setState(() {
      isProductAvailable = true;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const Center(
          child: Text('You are not authorized 🚫'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _addProductSection(),
          const SizedBox(height: 18),
          _manageProductsSection(),
          const SizedBox(height: 18),
          _ratesSection(),
          const SizedBox(height: 18),
          _ordersSection(),
        ],
      ),
    );
  }

  Widget _addProductSection() {
    return _sectionCard(
      title: 'Add Product',
      icon: Icons.add_box_rounded,
      child: Form(
        key: _productFormKey,
        child: Column(
          children: [
            _field(
              controller: nameController,
              label: 'Product Name',
              icon: Icons.diamond_outlined,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Name required' : null,
            ),
            const SizedBox(height: 12),
            _field(
              controller: priceController,
              label: 'Price',
              icon: Icons.currency_rupee,
              keyboardType: TextInputType.number,
              validator: (value) {
                final price = double.tryParse(value?.trim() ?? '');
                if (price == null || price <= 0) return 'Enter valid price';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _field(
              controller: imageController,
              label: 'Image URL',
              icon: Icons.image_outlined,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Image URL required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _field(
                    controller: categoryController,
                    label: 'Category',
                    icon: Icons.category_outlined,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field(
                    controller: purityController,
                    label: 'Purity',
                    icon: Icons.verified_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _field(
                    controller: weightController,
                    label: 'Weight (g)',
                    icon: Icons.scale_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _field(
                    controller: makingChargesController,
                    label: 'Making Charges',
                    icon: Icons.price_change_outlined,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description',
                prefixIcon: Icon(Icons.description_outlined),
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Product Available'),
              subtitle: Text(isProductAvailable ? 'In Stock' : 'Out of Stock'),
              value: isProductAvailable,
              activeColor: Colors.amber,
              onChanged: (value) {
                setState(() => isProductAvailable = value);
              },
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isSavingProduct ? null : _addProduct,
                icon: isSavingProduct
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: Text(isSavingProduct ? 'Adding...' : 'Add Product'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _manageProductsSection() {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        return _sectionCard(
          title: 'Manage Products',
          icon: Icons.inventory_2_rounded,
          child: provider.products.isEmpty
              ? const Text('No products available')
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: provider.products.length,
                  itemBuilder: (context, index) {
                    final product = provider.products[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: product.image,
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) =>
                                const Icon(Icons.image_not_supported_outlined),
                          ),
                        ),
                        title: Text(product.name),
                        subtitle: Text(
                          '₹${product.price.toStringAsFixed(0)} • ${product.category}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Switch(
                          value: product.isAvailable,
                          activeColor: Colors.amber,
                          onChanged: (value) async {
                            final error =
                                await provider.updateProductAvailability(product.id, value);

                            if (!mounted) return;

                            _showMessage(
                              error ??
                                  (value
                                      ? '${product.name} marked In Stock'
                                      : '${product.name} marked Out of Stock'),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _ratesSection() {
    final rates = context.watch<RatesProvider>();

    return _sectionCard(
      title: 'Update Live Rates',
      icon: Icons.bar_chart_rounded,
      child: Form(
        key: _ratesFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current Gold: ₹${rates.gold.toStringAsFixed(0)}/g',
              style: const TextStyle(color: Colors.amber),
            ),
            Text(
              'Current Silver: ₹${rates.silver.toStringAsFixed(0)}/g',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 14),
            _field(
              controller: goldRateController,
              label: 'Gold Rate',
              icon: Icons.workspace_premium_outlined,
              keyboardType: TextInputType.number,
              validator: (value) {
                final rate = double.tryParse(value?.trim() ?? '');
                if (rate == null || rate <= 0) return 'Enter valid gold rate';
                return null;
              },
            ),
            const SizedBox(height: 12),
            _field(
              controller: silverRateController,
              label: 'Silver Rate',
              icon: Icons.diamond_outlined,
              keyboardType: TextInputType.number,
              validator: (value) {
                final rate = double.tryParse(value?.trim() ?? '');
                if (rate == null || rate <= 0) return 'Enter valid silver rate';
                return null;
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isUpdatingRates ? null : _updateRates,
                icon: isUpdatingRates
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.update),
                label: Text(isUpdatingRates ? 'Updating...' : 'Update Rates'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ordersSection() {
    return _sectionCard(
      title: 'User Orders',
      icon: Icons.receipt_long_rounded,
      child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            return const Text('Unable to load orders.');
          }

          final orders = snapshot.data?.docs ?? [];

          if (orders.isEmpty) {
            return const Text('No orders yet');
          }

          return ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final doc = orders[index];
              final data = doc.data();
              final status = data['status']?.toString() ?? 'pending';

              return _orderCard(doc.id, data, status);
            },
          );
        },
      ),
    );
  }

  Widget _orderCard(
    String orderId,
    Map<String, dynamic> data,
    String status,
  ) {
    final total = _parseDouble(data['total']);
    final items = data['items'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order ID: $orderId',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _statusChip(status),
              ],
            ),
            const SizedBox(height: 10),
            Text('User: ${data['userEmail'] ?? 'N/A'}'),
            Text('Name: ${data['userName'] ?? 'N/A'}'),
            Text('Phone: ${data['phone'] ?? 'N/A'}'),
            Text('Address: ${data['address'] ?? 'N/A'}'),
            const SizedBox(height: 10),
            Text(
              'Total: ₹${total.toStringAsFixed(0)}',
              style: const TextStyle(
                color: Colors.amber,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            if (items is List && items.isNotEmpty) ...[
              const SizedBox(height: 10),
              const Text(
                'Items',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              ...items.map((item) {
                final map = Map<String, dynamic>.from(item as Map);
                return Text(
                  '• ${map['name'] ?? 'Product'} x ${map['quantity'] ?? map['qty'] ?? 1}',
                  style: const TextStyle(color: Colors.grey),
                );
              }),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
              ),
              child: DropdownButton<String>(
                value: _validStatus(status),
                isExpanded: true,
                underline: const SizedBox(),
                dropdownColor: const Color(0xFF1A1A1A),
                items: const [
                  'pending',
                  'confirmed',
                  'processing',
                  'delivered',
                  'cancelled',
                ]
                    .map(
                      (value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (value) async {
                  if (value == null) return;

                  final error = await context
                      .read<OrderProvider>()
                      .updateOrderStatus(orderId, value);

                  if (!mounted) return;

                  _showMessage(error ?? 'Order status updated ✅');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.amber.withOpacity(0.15),
                  child: Icon(icon, color: Colors.amber, size: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }

  Widget _statusChip(String status) {
    Color color;

    switch (status.toLowerCase()) {
      case 'confirmed':
        color = Colors.blue;
        break;
      case 'processing':
        color = Colors.deepPurple;
        break;
      case 'delivered':
        color = Colors.green;
        break;
      case 'cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  String _validStatus(String status) {
    const validStatuses = [
      'pending',
      'confirmed',
      'processing',
      'delivered',
      'cancelled',
    ];

    return validStatuses.contains(status) ? status : 'pending';
  }

  double _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }
}
