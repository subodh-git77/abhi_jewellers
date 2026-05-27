import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/rates_provider.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final imageController = TextEditingController();

  final goldRateController = TextEditingController();
  final silverRateController = TextEditingController();

  final firestore = FirebaseFirestore.instance;

  bool isProductAvailable = true;

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    imageController.dispose();
    goldRateController.dispose();
    silverRateController.dispose();
    super.dispose();
  }

  Future<void> updateRates() async {
    final gold = double.tryParse(goldRateController.text);
    final silver = double.tryParse(silverRateController.text);

    if (gold == null || silver == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid numbers")),
      );
      return;
    }

    await firestore.collection('settings').doc('rates').set({
      'gold': gold,
      'silver': silver,
    });

    Provider.of<RatesProvider>(context, listen: false).fetchRates();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Rates Updated ✅")),
    );
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await firestore.collection('orders').doc(orderId).update({
      'status': status,
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text("Access Denied")),
        body: const Center(
          child: Text("You are not authorized 🚫"),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Admin Panel")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionCard(
              title: "Add Product",
              icon: Icons.add_box_rounded,
              child: Column(
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: "Product Name",
                      prefixIcon: Icon(Icons.diamond_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Price",
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: imageController,
                    decoration: const InputDecoration(
                      labelText: "Image URL",
                      prefixIcon: Icon(Icons.image_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),

                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Product Available"),
                    subtitle: Text(
                      isProductAvailable ? "In Stock" : "Out of Stock",
                    ),
                    value: isProductAvailable,
                    activeColor: Colors.amber,
                    onChanged: (value) {
                      setState(() {
                        isProductAvailable = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final price = double.tryParse(priceController.text);

                        if (nameController.text.isEmpty ||
                            price == null ||
                            imageController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Fill valid fields"),
                            ),
                          );
                          return;
                        }

                        await provider.addProduct(
                          name: nameController.text.trim(),
                          image: imageController.text.trim(),
                          price: price,
                          isAvailable: isProductAvailable,
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Product Added ✅"),
                          ),
                        );

                        nameController.clear();
                        priceController.clear();
                        imageController.clear();

                        setState(() {
                          isProductAvailable = true;
                        });
                      },
                      child: const Text("Add Product"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            _sectionCard(
              title: "Manage Product Stock",
              icon: Icons.inventory_2_rounded,
              child: provider.products.isEmpty
                  ? const Text("No products available")
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: provider.products.length,
                      itemBuilder: (context, index) {
                        final product = provider.products[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    product.image,
                                    width: 52,
                                    height: 52,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        Container(
                                      width: 52,
                                      height: 52,
                                      color: const Color(0xFF1A1A1A),
                                      child: const Icon(
                                        Icons.image_not_supported_outlined,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        product.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "₹${product.price}",
                                        style: const TextStyle(
                                          color: Colors.amber,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      product.isAvailable
                                          ? "In Stock"
                                          : "Out of Stock",
                                      style: TextStyle(
                                        color: product.isAvailable
                                            ? Colors.green
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Switch(
                                      value: product.isAvailable,
                                      activeColor: Colors.amber,
                                      onChanged: (value) {
                                        provider.updateProductAvailability(
                                          product.id,
                                          value,
                                        );

                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              value
                                                  ? "${product.name} marked In Stock"
                                                  : "${product.name} marked Out of Stock",
                                            ),
                                          ),
                                        );
                                      },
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

            const SizedBox(height: 18),

            _sectionCard(
              title: "Update Live Rates",
              icon: Icons.bar_chart_rounded,
              child: Column(
                children: [
                  TextField(
                    controller: goldRateController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Gold Rate",
                      prefixIcon: Icon(Icons.workspace_premium_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: silverRateController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Silver Rate",
                      prefixIcon: Icon(Icons.star_border_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: updateRates,
                      child: const Text("Update Rates"),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            _sectionCard(
              title: "User Orders",
              icon: Icons.receipt_long_rounded,
              child: StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection('orders')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text("Something went wrong"),
                    );
                  }

                  final orders = snapshot.data?.docs ?? [];

                  if (orders.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text("No orders yet"),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      final data = order.data() as Map<String, dynamic>;
                      final status = (data['status'] ?? 'pending').toString();

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "Order ID: ${order.id}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  _statusChip(status),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text("User: ${data['email'] ?? 'N/A'}"),
                              const SizedBox(height: 4),
                              Text("Phone: ${data['phone'] ?? 'N/A'}"),
                              const SizedBox(height: 4),
                              Text("Address: ${data['address'] ?? 'N/A'}"),
                              const SizedBox(height: 10),
                              Text(
                                "Total: ₹${data['total']}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1A1A1A),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.06),
                                  ),
                                ),
                                child: DropdownButton<String>(
                                  value: status,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  dropdownColor: const Color(0xFF1A1A1A),
                                  items: [
                                    'pending',
                                    'confirmed',
                                    'shipped',
                                    'delivered',
                                    'cancelled'
                                  ]
                                      .map(
                                        (status) => DropdownMenuItem(
                                          value: status,
                                          child: Text(status.toUpperCase()),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      updateOrderStatus(order.id, value);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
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
                  child: Icon(
                    icon,
                    color: Colors.amber,
                    size: 20,
                  ),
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

  Widget _statusChip(String status) {
    Color color;

    switch (status.toLowerCase()) {
      case 'confirmed':
        color = Colors.blue;
        break;
      case 'shipped':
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
}
