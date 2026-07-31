import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../admin/admin_screen.dart';
import '../admin/order_screen.dart';
import '../auth/login_screen.dart';
import '../orders/user_orders_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();

      if (auth.user != null) {
        fetchUserData(auth.user!.uid);
      }
    });
  }

  Future<void> fetchUserData(String uid) async {
    try {
      setState(() {
        isLoading = true;
      });

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!mounted) return;

      userData = doc.data();
    } catch (e) {
      debugPrint("Profile fetch error: $e");
    } finally {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Profile"),
        ),
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
              );
            },
            child: const Text("Login"),
          ),
        ),
      );
    }

    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await fetchUserData(auth.user!.uid);
        },
        child: ListView(
          children: [

            Container(
              padding: const EdgeInsets.fromLTRB(
                20,
                60,
                20,
                30,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF1A1A1A),
                    Color(0xFF0D0D0D),
                  ],
                ),
              ),
              child: Column(
                children: [

                  CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.amber,
                    child: Text(
                      (userData?['name'] ?? 'A')
                          .substring(0, 1)
                          .toUpperCase(),
                      style: const TextStyle(
                        fontSize: 32,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  Text(
                    userData?['name'] ?? "Guest User",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    auth.user?.email ?? "",
                    style: TextStyle(
                      color: Colors.grey.shade400,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Chip(
                    backgroundColor: auth.isAdmin
                        ? Colors.amber.withOpacity(.15)
                        : Colors.grey.withOpacity(.15),
                    label: Text(
                      auth.isAdmin
                          ? "Admin 👑"
                          : "User",
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _tile(
              Icons.shopping_bag_outlined,
              "My Orders",
              () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const UserOrdersScreen(),
                  ),
                );
              },
            ),

            if (auth.isAdmin)
              _tile(
                Icons.dashboard,
                "Admin Dashboard",
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const AdminScreen(),
                    ),
                  );
                },
              ),

            if (auth.isAdmin)
              _tile(
                Icons.inventory_2_outlined,
                "Manage Orders",
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const OrderScreen(),
                    ),
                  );
                },
              ),

            _tile(
              Icons.support_agent,
              "Support",
              () {},
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () async {

                  final confirm =
                      await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text(
                        'Logout',
                      ),
                      content: const Text(
                        'Do you want to logout?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                              false,
                            );
                          },
                          child: const Text(
                            "No",
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(
                              context,
                              true,
                            );
                          },
                          child: const Text(
                            "Yes",
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    await auth.logout();
                  }
                },
                child: const Text(
                  "Logout",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile(
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: Colors.amber,
        ),
        title: Text(title),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
