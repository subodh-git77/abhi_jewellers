import 'package:flutter/material.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Contact Us")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔥 HEADER
            const Icon(
              Icons.storefront,
              size: 70,
              color: Colors.amber,
            ),

            const SizedBox(height: 10),

            const Text(
              "Abhi Jewellers",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              "We are here to help you 💎",
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 24),

            // 📍 ADDRESS
            _contactCard(
              icon: Icons.location_on_outlined,
              title: "Store Address",
              subtitle: "Tirhut Bazaar, Sultanpur",
            ),

            // 📞 PHONE
            _contactCard(
              icon: Icons.phone_outlined,
              title: "Phone Number",
              subtitle: "+91 7905921512",
            ),

            // 📧 EMAIL
            _contactCard(
              icon: Icons.email_outlined,
              title: "Email",
              subtitle: "abhijewellers790@gmail.com",
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _contactCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: Colors.amber.withOpacity(0.15),
          child: Icon(
            icon,
            color: Colors.amber,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
      ),
    );
  }
}
