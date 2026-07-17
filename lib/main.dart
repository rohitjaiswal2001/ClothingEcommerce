import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'core/theme/app_theme.dart';
import 'features/cart/providers/cart_provider.dart';
import 'features/products/providers/product_provider.dart';
import 'features/products/screens/product_listing_screen.dart';
import 'features/splash/screens/splash_screen.dart';

void main() => runApp(const LaFetchApp());

class LaFetchApp extends StatelessWidget {
  const LaFetchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider()..loadProducts(),
        ),
        ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'La Fetch',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: kIsWeb ? const ProductListingScreen() : const SplashScreen(),
      ),
    );
  }
}
