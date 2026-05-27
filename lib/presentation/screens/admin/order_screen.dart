import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers/order_provider.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      Provider.of<OrderProvider>(context, listen: false).listenToOrders();
    });
  }

  Future<void> openWhatsApp({
    required String phone,
    required String message,
  }) async {
    final cleanPhone = phone.replaceAll("+", "").trim();
    final url = "https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}";
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open WhatsApp")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<OrderProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Orders 👑")),
      body: provider.orders.isEmpty
          ? const Center(
              child: Text(
                "No orders found",
                style: TextStyle(fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.orders.length,
              itemBuilder: (context, index) {
                final order = provider.orders[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.all(14),

                    // 🔥 TOP ROW
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "₹${order.total.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        _statusChip(order.status),
                      ],
                    ),

                    // 🔥 USER INFO
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),
                        Text("👤 ${order.email}"),
                        Text("📞 ${order.phone ?? "N/A"}"),
                        Text(
                          order.createdAt.toString(),
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),

                    children: [
                      const Divider(),

                      // 📦 ITEMS
                      ...order.items.map<Widget>((item) {
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              item['image'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.image_not_supported),
                            ),
                          ),
                          title: Text(item['name']),
                          subtitle: Text(
                              "₹${item['price']} x ${item['quantity']}"),
                        );
                      }).toList(),

                      const Divider(),

                      // 🔄 STATUS UPDATE
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Update Status:",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            DropdownButton<String>(
                              value: order.status,
                              underline: const SizedBox(),
                              items: const [
                                DropdownMenuItem(
                                    value: "pending", child: Text("Pending")),
                                DropdownMenuItem(
                                    value: "shipped", child: Text("Shipped")),
                                DropdownMenuItem(
                                    value: "delivered",
                                    child: Text("Delivered")),
                              ],
                              onChanged: (value) async {
                                if (value == null) return;

                                await FirebaseFirestore.instance
                                    .collection('orders')
                                    .doc(order.id)
                                    .update({'status': value});

                                Provider.of<OrderProvider>(context,
                                        listen: false)
                                    .listenToOrders();
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 📞 WHATSAPP BUTTON
                      if (order.phone != null &&
                          order.phone.toString().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              onPressed: () {
                                final message = """
Hello 👋

Your order is *${order.status.toUpperCase()}*

🆔 Order ID: ${order.id}

📦 Items:
${order.items.map((e) => "- ${e['name']} x${e['quantity']}").join("\n")}

💰 Total: ₹${order.total}

Thank you for shopping with us 💎
""";

                                openWhatsApp(
                                  phone: order.phone!,
                                  message: message,
                                );
                              },
                              icon: const Icon(Icons.chat),
                              label: const Text("Contact via WhatsApp"),
                            ),
                          ),
                        ),

                      const SizedBox(height: 10),
                    ],
                  ),
                );
              },
            ),
    );
  }

  // 🔥 STATUS CHIP UI
  Widget _statusChip(String status) {
    Color color;

    switch (status.toLowerCase()) {
      case 'shipped':
        color = Colors.blue;
        break;
      case 'delivered':
        color = Colors.green;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
