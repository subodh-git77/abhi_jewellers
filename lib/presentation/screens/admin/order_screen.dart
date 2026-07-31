import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().listenToOrders();
    });
  }

  Future<void> openWhatsApp({
    required String phone,
    required String message,
  }) async {
    try {
      final cleanPhone = phone.replaceAll("+", "").replaceAll(" ", "");

      final uri = Uri.parse(
        "https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}",
      );

      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text("Unable to open WhatsApp")),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Orders 👑")),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : provider.orders.isEmpty
              ? const Center(child: Text("No orders found"))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: provider.orders.length,
                  itemBuilder: (context, index) {
                    final order = provider.orders[index];
                    final safeStatus = _validStatus(order.status);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.all(14),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                "₹${order.total.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                            _statusChip(order.status),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 5),
                            Text("👤 ${order.email}"),
                            Text("📞 ${order.phone}"),
                            Text(
                              order.createdAt.toString(),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        children: [
                          const Divider(),

                          ...order.items.map((item) {
                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedNetworkImage(
                                  imageUrl: item['image'] ?? "",
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, __, ___) {
                                    return const Icon(Icons.image_not_supported);
                                  },
                                ),
                              ),
                              title: Text(item['name'] ?? "Product"),
                              subtitle: Text(
                                "₹${item['price']} x ${item['quantity'] ?? item['qty'] ?? 1}",
                              ),
                            );
                          }).toList(),

                          const Divider(),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  "Update Status",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                DropdownButton<String>(
                                  value: safeStatus,
                                  underline: const SizedBox(),
                                  items: const [
                                    DropdownMenuItem(
                                      value: "pending",
                                      child: Text("Pending"),
                                    ),
                                    DropdownMenuItem(
                                      value: "confirmed",
                                      child: Text("Confirmed"),
                                    ),
                                    DropdownMenuItem(
                                      value: "processing",
                                      child: Text("Processing"),
                                    ),
                                    DropdownMenuItem(
                                      value: "delivered",
                                      child: Text("Delivered"),
                                    ),
                                    DropdownMenuItem(
                                      value: "cancelled",
                                      child: Text("Cancelled"),
                                    ),
                                  ],
                                  onChanged: (value) async {
                                    if (value == null) return;

                                    final error = await provider.updateOrderStatus(
                                      order.id,
                                      value,
                                    );

                                    if (!mounted) return;

                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            error ?? "Order updated successfully",
                                          ),
                                        ),
                                      );
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),

                          if (order.phone.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.all(14),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                  onPressed: () {
                                    final message = '''
Hello 👋

Your order status: *${safeStatus.toUpperCase()}*

🆔 Order ID:
${order.id}

💰 Total:
₹${order.total}

Thank you for shopping with Abhi Jewellers 💎
''';

                                    openWhatsApp(
                                      phone: order.phone,
                                      message: message,
                                    );
                                  },
                                  icon: const Icon(Icons.chat),
                                  label: const Text("Contact via WhatsApp"),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  String _validStatus(String status) {
    final normalized = status.toLowerCase().trim();

    const validStatuses = [
      'pending',
      'confirmed',
      'processing',
      'delivered',
      'cancelled',
    ];

    if (validStatuses.contains(normalized)) {
      return normalized;
    }

    if (normalized == 'shipped') {
      return 'processing';
    }

    return 'pending';
  }

  Widget _statusChip(String status) {
    final safeStatus = _validStatus(status);
    Color color;

    switch (safeStatus) {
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
        color: color.withOpacity(.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        safeStatus.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }
}
