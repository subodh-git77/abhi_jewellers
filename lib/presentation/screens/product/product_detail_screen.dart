import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
      ),
      body: ListView(
        children: [
          CachedNetworkImage(
            imageUrl: product.image,
            height: 320,
            width: double.infinity,
            fit: BoxFit.cover,
            errorWidget: (_, __, ___) => Container(
              height: 320,
              color: const Color(0xFF1A1A1A),
              child: const Icon(Icons.diamond_outlined, size: 70),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  "₹${product.price.toStringAsFixed(0)}",
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                _info("Category", product.category),
                _info("Purity", product.purity.isEmpty ? "N/A" : product.purity),
                _info("Weight", product.weight > 0 ? "${product.weight} g" : "N/A"),
                _info("Making Charges",
                    product.makingCharges > 0 ? "₹${product.makingCharges}" : "N/A"),
                const SizedBox(height: 18),
                Text(
                  product.description.isEmpty
                      ? "Premium jewellery crafted with elegance and trust."
                      : product.description,
                  style: const TextStyle(color: Colors.grey, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          onPressed: product.isAvailable
              ? () {
                  cart.addToCart(
                    id: product.id,
                    name: product.name,
                    image: product.image,
                    price: product.price,
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("${product.name} added to cart")),
                  );
                }
              : null,
          icon: const Icon(Icons.shopping_cart_outlined),
          label: Text(product.isAvailable ? "Add to Cart" : "Out of Stock"),
        ),
      ),
    );
  }

  Widget _info(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(color: Colors.grey)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
