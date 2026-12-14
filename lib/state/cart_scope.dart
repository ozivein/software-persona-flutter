import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// Sepet durumunu tutan ve tüm uygulamaya dağıtan StatefulWidget.
///
/// Neden böyle?
/// - Sepet verisi bir [State] içinde tutulur ve her değişiklik [setState] ile
///   yapılır (harici state management paketi yoktur).
/// - Navigator ile açılan her ekran ayrı bir route'tur; üst widget'taki
///   setState bu route'ları kendiliğinden yeniden çizmez. Bu yüzden durum,
///   Flutter'ın yerleşik [InheritedWidget] mekanizmasıyla paylaşılır:
///   `CartScope.of(context)` çağıran her widget, sepet değiştiğinde otomatik
///   olarak yeniden çizilir (AppBar rozeti, detay ekranı, sepet ekranı).
///
/// Uygulamanın en üstüne, MaterialApp'i saracak şekilde yerleştirilir.
class CartScope extends StatefulWidget {
  const CartScope({super.key, required this.child});

  final Widget child;

  /// Sepete erişir ve sepet değiştiğinde çağıran widget'ın yeniden
  /// çizilmesini sağlar. `build` metodları içinde kullanın.
  static CartScopeState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_CartInherited>();
    assert(scope != null, 'CartScope.of() çağrısı CartScope altında yapılmalıdır.');
    return scope!.state;
  }

  /// Sepete yalnızca işlem yapmak için erişir (yeniden çizim tetiklemez).
  /// `onPressed` gibi olay yöneticileri içinde kullanın.
  static CartScopeState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_CartInherited>();
    assert(scope != null, 'CartScope.read() çağrısı CartScope altında yapılmalıdır.');
    return scope!.state;
  }

  @override
  State<CartScope> createState() => CartScopeState();
}

class CartScopeState extends State<CartScope> {
  /// Ürün id'si -> sepet satırı. Dart'ın varsayılan Map'i (LinkedHashMap)
  /// ekleme sırasını korur; sepet ekranı ürünleri eklenme sırasıyla gösterir.
  final Map<int, CartItem> _items = <int, CartItem>{};

  /// Her değişiklikte artan sayaç; InheritedWidget'a "durum değişti" bilgisini verir.
  int _version = 0;

  List<CartItem> get items => List<CartItem>.unmodifiable(_items.values);

  bool get isEmpty => _items.isEmpty;

  /// Sepetteki toplam ürün adedi (AppBar rozetinde gösterilir).
  int get totalQuantity =>
      _items.values.fold<int>(0, (sum, item) => sum + item.quantity);

  /// Kargo hariç ara toplam.
  double get subtotal =>
      _items.values.fold<double>(0, (sum, item) => sum + item.lineTotal);

  static const double freeShippingThreshold = 1000;
  static const double shippingFee = 49.90;

  double get shippingCost =>
      isEmpty || subtotal >= freeShippingThreshold ? 0 : shippingFee;

  double get grandTotal => subtotal + shippingCost;

  int quantityOf(Product product) => _items[product.id]?.quantity ?? 0;

  /// Ürünü sepete ekler; zaten varsa adedini artırır.
  void add(Product product, {int quantity = 1}) {
    setState(() {
      final current = _items[product.id];
      _items[product.id] = current == null
          ? CartItem(product: product, quantity: quantity)
          : current.copyWith(quantity: current.quantity + quantity);
      _version++;
    });
  }

  /// Ürünün adedini bir azaltır; adet 0'a düşerse ürünü sepetten çıkarır.
  void decrement(Product product) {
    final current = _items[product.id];
    if (current == null) return;
    setState(() {
      if (current.quantity <= 1) {
        _items.remove(product.id);
      } else {
        _items[product.id] = current.copyWith(quantity: current.quantity - 1);
      }
      _version++;
    });
  }

  /// Ürünü adedinden bağımsız olarak sepetten tamamen çıkarır.
  void remove(Product product) {
    if (!_items.containsKey(product.id)) return;
    setState(() {
      _items.remove(product.id);
      _version++;
    });
  }

  void clear() {
    if (_items.isEmpty) return;
    setState(() {
      _items.clear();
      _version++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _CartInherited(state: this, version: _version, child: widget.child);
  }
}

class _CartInherited extends InheritedWidget {
  const _CartInherited({
    required this.state,
    required this.version,
    required super.child,
  });

  final CartScopeState state;
  final int version;

  @override
  bool updateShouldNotify(_CartInherited oldWidget) =>
      oldWidget.version != version;
}
