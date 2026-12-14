import 'product.dart';

/// Sepetteki bir satır: hangi üründen kaç adet olduğu.
class CartItem {
  const CartItem({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  /// Satır toplamı (birim fiyat x adet).
  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(product: product, quantity: quantity ?? this.quantity);
  }
}
