import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/rates_provider.dart';

class LiveRatesScreen extends StatelessWidget {
  const LiveRatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Rates")),
      body: Consumer<RatesProvider>(
        builder: (context, rates, _) {
          final goldRate = rates.gold;
          final silverRate = rates.silver;

          if (goldRate == 0 && silverRate == 0) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Metal Rates",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Stay updated with the latest gold and silver prices.",
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                RateCard(
                  title: "Gold",
                  price: "₹${goldRate.toStringAsFixed(0)}/g",
                  icon: Icons.workspace_premium,
                ),
                RateCard(
                  title: "Silver",
                  price: "₹${silverRate.toStringAsFixed(0)}/g",
                  icon: Icons.brightness_3_outlined,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class RateCard extends StatelessWidget {
  final String title;
  final String price;
  final IconData icon;

  const RateCard({
    super.key,
    required this.title,
    required this.price,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.amber.withOpacity(0.15),
              child: Icon(
                icon,
                color: Colors.amber,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              price,
              style: const TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
