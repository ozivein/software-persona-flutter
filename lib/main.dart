import 'package:flutter/material.dart';

import 'models/product.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/product_detail_screen.dart';
import 'state/cart_scope.dart';
import 'state/preferences_scope.dart';

void main() {
  runApp(const MiniKatalogRoot());
}

/// Uygulama durumlarını MaterialApp'in üstüne yerleştirir:
/// - [PreferencesScope]: favoriler ve tema modu (tema MaterialApp'e verildiği için en üstte)
/// - [CartScope]: sepet
/// Böylece Navigator ile açılan tüm ekranlar aynı duruma erişir.
class MiniKatalogRoot extends StatelessWidget {
  const MiniKatalogRoot({super.key, this.initialThemeMode = ThemeMode.system});

  final ThemeMode initialThemeMode;

  @override
  Widget build(BuildContext context) {
    return PreferencesScope(
      initialThemeMode: initialThemeMode,
      child: const CartScope(child: MiniKatalogApp()),
    );
  }
}

class MiniKatalogApp extends StatelessWidget {
  const MiniKatalogApp({super.key});

  static const Color _seed = Color(0xFF4F46E5);

  @override
  Widget build(BuildContext context) {
    // Tema modu değişince MaterialApp yeniden çizilir.
    final themeMode = PreferencesScope.of(context).themeMode;

    return MaterialApp(
      title: 'Mini Katalog',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        appBarTheme: const AppBarTheme(centerTitle: false),
        snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark),
        appBarTheme: const AppBarTheme(centerTitle: false),
        snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      ),

      // Named routes: argümansız ekranlar burada tanımlanır.
      initialRoute: CatalogScreen.routeName,
      routes: {
        CatalogScreen.routeName: (_) => const CatalogScreen(),
        CartScreen.routeName: (_) => const CartScreen(),
      },

      // Argüman alan ekranlar (ürün detayı) onGenerateRoute ile oluşturulur.
      onGenerateRoute: (settings) {
        if (settings.name == ProductDetailScreen.routeName) {
          final product = settings.arguments as Product;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => ProductDetailScreen(product: product),
          );
        }
        return null;
      },
    );
  }
}
