import 'package:flutter/material.dart';

import '../models/product.dart';

/// Kullanıcı tercihlerini (favori ürünler ve tema) tutan StatefulWidget.
///
/// [CartScope] ile aynı desen kullanılır: durum bir [State] içinde tutulur,
/// her değişiklik [setState] ile yapılır ve yerleşik [InheritedWidget]
/// mekanizmasıyla tüm ekranlara dağıtılır. Harici paket yoktur.
///
/// MaterialApp'in de üstünde durur; çünkü tema modu MaterialApp'e verilir.
class PreferencesScope extends StatefulWidget {
  const PreferencesScope({super.key, required this.child, this.initialThemeMode = ThemeMode.system});

  final Widget child;
  final ThemeMode initialThemeMode;

  /// Tercihlere erişir; tercihler değiştiğinde çağıran widget yeniden çizilir.
  static PreferencesScopeState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_PreferencesInherited>();
    assert(scope != null, 'PreferencesScope.of() çağrısı PreferencesScope altında yapılmalıdır.');
    return scope!.state;
  }

  /// Yalnızca işlem yapmak için erişir (yeniden çizim tetiklemez).
  static PreferencesScopeState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_PreferencesInherited>();
    assert(scope != null, 'PreferencesScope.read() çağrısı PreferencesScope altında yapılmalıdır.');
    return scope!.state;
  }

  @override
  State<PreferencesScope> createState() => PreferencesScopeState();
}

class PreferencesScopeState extends State<PreferencesScope> {
  final Set<int> _favoriteIds = <int>{};
  late ThemeMode _themeMode = widget.initialThemeMode;
  int _version = 0;

  // ---------------------------------------------------------------- Favoriler

  Set<int> get favoriteIds => Set<int>.unmodifiable(_favoriteIds);

  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(Product product) => _favoriteIds.contains(product.id);

  /// Ürünü favorilere ekler veya çıkarır. Yeni durumu döndürür (true = favoride).
  bool toggleFavorite(Product product) {
    final nowFavorite = !_favoriteIds.contains(product.id);
    setState(() {
      if (nowFavorite) {
        _favoriteIds.add(product.id);
      } else {
        _favoriteIds.remove(product.id);
      }
      _version++;
    });
    return nowFavorite;
  }

  // ---------------------------------------------------------------- Tema

  ThemeMode get themeMode => _themeMode;

  /// Açık ve koyu tema arasında geçiş yapar. Mod "sistem" ise, o an ekranda
  /// görünen temanın tersine geçilir.
  void toggleTheme(Brightness currentBrightness) {
    setState(() {
      _themeMode = currentBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
      _version++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _PreferencesInherited(state: this, version: _version, child: widget.child);
  }
}

class _PreferencesInherited extends InheritedWidget {
  const _PreferencesInherited({
    required this.state,
    required this.version,
    required super.child,
  });

  final PreferencesScopeState state;
  final int version;

  @override
  bool updateShouldNotify(_PreferencesInherited oldWidget) => oldWidget.version != version;
}
