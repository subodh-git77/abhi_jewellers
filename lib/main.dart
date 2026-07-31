import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

import 'core/theme/app_theme.dart';

import 'presentation/navigation/main_navigation.dart';

import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/cart_provider.dart';
import 'presentation/providers/order_provider.dart';
import 'presentation/providers/product_provider.dart';
import 'presentation/providers/rates_provider.dart';

final GlobalKey<NavigatorState> navigatorKey =
    GlobalKey<NavigatorState>();

Future<void> main() async {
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

        /// Product Provider
        ChangeNotifierProvider(
          create: (_) => ProductProvider(),
        ),

        /// Cart Provider
        ChangeNotifierProvider(
          create: (_) => CartProvider(),
        ),

        /// Orders Provider
        ChangeNotifierProvider(
          create: (_) => OrderProvider(),
        ),

        /// Auth Provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),

        /// Live Rates Provider
        ChangeNotifierProvider(
          create: (_) => RatesProvider(),
        ),
      ],

      child: MaterialApp(
        navigatorKey: navigatorKey,

        debugShowCheckedModeBanner: false,

        title: 'Abhi Jewellers',

        theme: AppTheme.darkTheme,

        themeMode: ThemeMode.dark,

        home: const MainNavigation(),
      ),
    );
  }
}
