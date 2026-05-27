import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'presentation/navigation/main_navigation.dart';
import 'presentation/providers/product_provider.dart';
import 'presentation/providers/cart_provider.dart';
import 'presentation/providers/order_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/rates_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => RatesProvider()),
      ],
      child: Builder(
        builder: (context) {
          Provider.of<AuthProvider>(context, listen: false).initAuth();
          Provider.of<RatesProvider>(context, listen: false).fetchRates();

          return MaterialApp(
            title: 'Abhi Jewellers',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.darkTheme,
            home: const MainNavigation(),
          );
        },
      ),
    );
  }
}
