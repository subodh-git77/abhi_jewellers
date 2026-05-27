import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';

import '../cart/cart_screen.dart';
import '../auth/login_screen.dart';
import '../profile/profile_screen.dart';
import '../admin/admin_dashboard.dart';

import '../../widgets/banner_slider.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      Provider.of<ProductProvider>(context, listen: false)
          .listenToProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final cart = Provider.of<CartProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Abhi Jewellers"),
        actions: [
          const Icon(Icons.search),
          const SizedBox(width: 10),

          auth.user == null
              ? IconButton(
                  icon: const Icon(Icons.person),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoginScreen(),
                      ),
                    );
                  },
                )
              : PopupMenuButton<String>(
                  icon: const Icon(Icons.account_circle),
                  onSelected: (value) async {
                    if (value == "profile") {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                    } else if (value == "admin") {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminDashboard(),
                        ),
                      );
                    } else if (value == "logout") {
                      await auth.logout();
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: "email",
                      child: Text("👤 ${auth.user?.email ?? ""}"),
                    ),
                    const PopupMenuItem(
                      value: "profile",
                      child: Text("Profile"),
                    ),
                    if (auth.isAdmin)
                      const PopupMenuItem(
                        value: "admin",
                        child: Text("👑 Admin"),
                      ),
                    const PopupMenuItem(
                      value: "logout",
                      child: Text("Logout"),
                    ),
                  ],
                ),

          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CartScreen(),
                    ),
                  );
                },
              ),
              if (cart.itemCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${cart.itemCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 10),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    auth.user != null
                        ? "Welcome back 👋"
                        : "Welcome to Abhi Jewellers 💎",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (auth.user != null)
                    Text(
                      auth.user?.email ?? "",
                      style: const TextStyle(color: Colors.grey),
                    ),
                  const SizedBox(height: 12),
                  if (auth.isAdmin)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.admin_panel_settings),
                        label: const Text("Admin Dashboard"),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AdminDashboard(),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            const BannerSlider(),

            const SizedBox(height: 24),

            _sectionTitle(context, "Categories"),

            const SizedBox(height: 10),

            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: const [
                  CategoryChip(title: "Gold"),
                  CategoryChip(title: "Silver"),
                  CategoryChip(title: "Rings"),
                  CategoryChip(title: "Necklace"),
                  CategoryChip(title: "Bracelet"),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _sectionTitle(context, "Featured"),

            const SizedBox(height: 10),

            Consumer<ProductProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                if (provider.products.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("No products found"),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.68,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: provider.products.length,
                  itemBuilder: (_, index) {
                    final product = provider.products[index];

                    return ProductCard(
                      image: product.image,
                      name: product.name,
                      price: "₹${product.price}",
                      isAvailable: product.isAvailable,
                      onAddToCart: () {
                        if (!product.isAvailable) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "${product.name} is currently out of stock",
                              ),
                            ),
                          );
                          return;
                        }

                        Provider.of<CartProvider>(context, listen: false)
                            .addToCart(
                          id: product.id,
                          name: product.name,
                          image: product.image,
                          price: product.price,
                        );

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${product.name} added to cart"),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
