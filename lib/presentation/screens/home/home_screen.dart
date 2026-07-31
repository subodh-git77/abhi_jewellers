import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';

import '../auth/login_screen.dart';
import '../cart/cart_screen.dart';
import '../profile/profile_screen.dart';
import '../product/product_detail_screen.dart';

import '../../widgets/banner_slider.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Abhi Jewellers"),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              final products = context.read<ProductProvider>().products;

              showSearch(
                context: context,
                delegate: ProductSearchDelegate(products),
              );
            },
          ),

          auth.isLoggedIn
              ? IconButton(
                  icon: const Icon(Icons.person),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                )
              : IconButton(
                  icon: const Icon(Icons.login),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const LoginScreen(),
                      ),
                    );
                  },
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
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "${cart.itemCount}",
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(width: 10),
        ],
      ),

      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 15),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.isLoggedIn
                            ? "Welcome Back 👋"
                            : "Welcome To Abhi Jewellers 💎",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (auth.isLoggedIn)
                        Text(
                          auth.user?.email ?? "",
                          style: const TextStyle(color: Colors.grey),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                const BannerSlider(),

                const SizedBox(height: 25),

                _sectionTitle(context, "Categories"),

                const SizedBox(height: 10),

                SizedBox(
                  height: 45,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    scrollDirection: Axis.horizontal,
                    children: const [
                      CategoryChip(title: "Gold"),
                      CategoryChip(title: "Silver"),
                      CategoryChip(title: "Rings"),
                      CategoryChip(title: "Necklaces"),
                      CategoryChip(title: "Bridal"),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                _sectionTitle(context, "Featured Products"),
              ],
            ),
          ),

          Consumer<ProductProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (provider.products.isEmpty) {
                return const SliverFillRemaining(
                  child: Center(
                    child: Text("No products found"),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = provider.products[index];

                      return ProductCard(
                        image: product.image,
                        name: product.name,
                        price: product.price,
                        isAvailable: product.isAvailable,

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailScreen(
                                product: product,
                              ),
                            ),
                          );
                        },

                        onAddToCart: () {
                          if (!product.isAvailable) {
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "${product.name} is currently out of stock",
                                  ),
                                ),
                              );
                            return;
                          }

                          context.read<CartProvider>().addToCart(
                                id: product.id,
                                name: product.name,
                                image: product.image,
                                price: product.price,
                              );

                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                content: Text(
                                  "${product.name} added to cart 🛒",
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                        },
                      );
                    },
                    childCount: provider.products.length,
                  ),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: .68,
                  ),
                ),
              );
            },
          ),
        ],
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

class ProductSearchDelegate extends SearchDelegate {
  final List<Product> products;

  ProductSearchDelegate(this.products);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () {
          query = "";
        },
        icon: const Icon(Icons.clear),
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () {
        close(context, null);
      },
      icon: const Icon(Icons.arrow_back),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = products.where((product) {
      final keyword = query.toLowerCase();

      return product.name.toLowerCase().contains(keyword) ||
          product.category.toLowerCase().contains(keyword) ||
          product.purity.toLowerCase().contains(keyword);
    }).toList();

    if (results.isEmpty) {
      return const Center(
        child: Text("No matching products found"),
      );
    }

    return ListView.separated(
      itemCount: results.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final product = results[index];

        return ListTile(
          leading: const Icon(Icons.diamond_outlined, color: Colors.amber),
          title: Text(product.name),
          subtitle: Text("₹${product.price.toStringAsFixed(0)}"),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            close(context, null);

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: product),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return buildResults(context);
  }
}
