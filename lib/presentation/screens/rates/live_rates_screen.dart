import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/rates_provider.dart';

class LiveRatesScreen extends StatelessWidget {
  const LiveRatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Rates"),
      ),
      body: Consumer<RatesProvider>(
        builder: (context, rates, _) {

          if (rates.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (rates.errorMessage != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [

                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),

                    const SizedBox(height: 15),

                    Text(
                      rates.errorMessage!,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: () {
                        context
                            .read<RatesProvider>()
                            .refreshRates();
                      },
                      child: const Text(
                        "Retry",
                      ),
                    )
                  ],
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () {
              return context
                  .read<RatesProvider>()
                  .refreshRates();
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [

                const Text(
                  "Today's Metal Rates",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  "Stay updated with the latest precious metal prices.",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 20),

                RateCard(
                  title: "Gold",
                  price:
                      "₹${rates.gold.toStringAsFixed(0)}/g",
                  icon:
                      Icons.workspace_premium,
                  gradient: const [
                    Color(0xFFFFD54F),
                    Color(0xFFFFA000),
                  ],
                ),

                RateCard(
                  title: "Silver",
                  price:
                      "₹${rates.silver.toStringAsFixed(0)}/g",
                  icon:
                      Icons.diamond_outlined,
                  gradient: const [
                    Color(0xFFE0E0E0),
                    Color(0xFF9E9E9E),
                  ],
                ),

                const SizedBox(height: 25),

                if (rates.lastUpdated != null)
                  Center(
                    child: Text(
                      "Last Updated : ${DateFormat('dd MMM yyyy, hh:mm a').format(rates.lastUpdated!)}",
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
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
}

class RateCard extends StatelessWidget {
  final String title;
  final String price;
  final IconData icon;
  final List<Color> gradient;

  const RateCard({
    super.key,
    required this.title,
    required this.price,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 16,
      ),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(20),
        gradient:
            LinearGradient(
          colors: gradient,
        ),
      ),

      child: Row(
        children: [

          CircleAvatar(
            radius: 28,
            backgroundColor:
                Colors.white24,
            child: Icon(
              icon,
              color: Colors.black,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style:
                      const TextStyle(
                    color:
                        Colors.black,
                    fontSize: 18,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "Live Market Rate",
                  style:
                      TextStyle(
                    color:
                        Colors.black
                            .withOpacity(
                                .7),
                  ),
                ),
              ],
            ),
          ),

          Text(
            price,
            style:
                const TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight:
                  FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }
}
