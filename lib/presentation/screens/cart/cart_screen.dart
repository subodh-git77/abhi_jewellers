import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final orderProvider =
        Provider.of<OrderProvider>(context, listen: false);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(title: const Text("My Cart")),

      body: Stack(
        children: [
          cart.items.isEmpty
              ? const Center(
                  child: Text(
                    "Your cart is empty 🛒",
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : Column(
                  children: [
                    // 🛒 CART LIST
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(10),
                        itemCount: cart.items.length,
                        itemBuilder: (context, index) {
                          final item =
                              cart.items.values.toList()[index];

                          return Card(
                            child: ListTile(
                              leading: Image.network(
                                item.image,
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image),
                              ),
                              title: Text(item.name),
                              subtitle: Text("₹${item.price}"),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove),
                                    onPressed: () {
                                      cart.decreaseQuantity(item.id);
                                    },
                                  ),
                                  Text('${item.quantity}'),
                                  IconButton(
                                    icon: const Icon(Icons.add),
                                    onPressed: () {
                                      cart.increaseQuantity(item.id);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () {
                                      cart.removeItem(item.id);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // 💰 TOTAL + CHECKOUT
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.black,
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Total",
                                style: TextStyle(color: Colors.white),
                              ),
                              Text(
                                "₹${cart.totalAmount.toStringAsFixed(2)}",
                                style: const TextStyle(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      _openCheckoutSheet(
                                          context, cart, orderProvider, auth);
                                    },
                              child: const Text("Checkout"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

          // 🔥 LOADING OVERLAY
          if (isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  // 🧾 CHECKOUT SHEET
  void _openCheckoutSheet(BuildContext context, cart,
      OrderProvider orderProvider, AuthProvider auth) {
    final addressController = TextEditingController();
    final phoneController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    if (auth.user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 20,
            bottom:
                MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Delivery Details",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 15),

                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(
                    labelText: "Address",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val!.isEmpty ? "Enter address" : null,
                ),

                const SizedBox(height: 10),

                TextFormField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "Phone",
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) =>
                      val!.isEmpty ? "Enter phone" : null,
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    child: const Text("Confirm Order"),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;

                      Navigator.pop(context);

                      setState(() => isLoading = true);

                      try {
                        final items = cart.items.values.map((e) {
                          return {
                            'id': e.id,
                            'name': e.name,
                            'price': e.price,
                            'qty': e.quantity, // ✅ FIXED
                            'image': e.image,
                          };
                        }).toList();

                        await orderProvider.placeOrder(
                          total: cart.totalAmount,
                          items: items,
                          userId: auth.user!.uid,
                          email: auth.user!.email ?? "",
                          address: addressController.text,
                          phone: phoneController.text,
                        );

                        cart.clearCart();

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                "Order placed successfully 🎉"),
                          ),
                        );
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Error: $e")),
                        );
                      } finally {
                        if (mounted) {
                          setState(() => isLoading = false);
                        }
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
  }
}
