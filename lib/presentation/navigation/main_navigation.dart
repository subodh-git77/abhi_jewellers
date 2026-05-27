import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 🔹 User Screens
import '../screens/home/home_screen.dart';
import '../screens/shop/shop_screen.dart';
import '../screens/cart/cart_screen.dart';
import '../screens/rates/live_rates_screen.dart';
import '../screens/contact/contact_screen.dart';
import '../screens/profile/profile_screen.dart';

// 🔹 Admin Screens
import '../screens/admin/admin_screen.dart';
import '../screens/admin/order_screen.dart';

// 🔹 Auth
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;

  final List<Widget> screens = const [
    HomeScreen(),
    LiveRatesScreen(),
    ShopScreen(),
    CartScreen(),
    ContactScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    // 🔥 AUTO REDIRECT
    if (auth.user == null) {
      return const LoginScreen();
    }

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),

      // 🔐 ADMIN CONTROLS
      floatingActionButton: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (!auth.isAdmin) return const SizedBox.shrink();

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FloatingActionButton(
                heroTag: "add_product",
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.black,
                elevation: 4,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminScreen(),
                    ),
                  );
                },
                child: const Icon(Icons.add),
              ),

              const SizedBox(height: 12),

              FloatingActionButton(
                heroTag: "orders",
                backgroundColor: Colors.orange,
                foregroundColor: Colors.black,
                elevation: 4,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrderScreen(),
                    ),
                  );
                },
                child: const Icon(Icons.list),
              ),
            ],
          );
        },
      ),

      // 🔻 BOTTOM NAV
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          backgroundColor: Colors.black,
          selectedItemColor: Colors.amber,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          type: BottomNavigationBarType.fixed,
          elevation: 0,

          onTap: (index) {
            setState(() {
              currentIndex = index;
            });
          },

          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded),
              label: "Home",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart_rounded),
              label: "Rates",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.storefront_rounded),
              label: "Shop",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart_rounded),
              label: "Cart",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.call_rounded),
              label: "Contact",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_rounded),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}
