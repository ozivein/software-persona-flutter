import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/cart_scope.dart';
import '../utils/formatters.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/favorite_button.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import 'cart_screen.dart';

/// Ürün detay ekranı. Ürün, named route argümanı olarak gelir:
/// `Navigator.pushNamed(context, ProductDetailScreen.routeName, arguments: product)`
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  static const String routeName = '/product';

  final Product product;

  void _addToCart(BuildContext context) {
    CartScope.read(context).add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.title} sepete eklendi'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final quantity = cart.quantityOf(product);
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Büyük ürün görseli; aşağı kaydırıldıkça normal AppBar'a dönüşür.
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            stretch: true,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton.filledTonal(
                tooltip: 'Geri',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            actions: [
              FavoriteButton(product: product, size: 22),
              const SizedBox(width: 4),
              const CartBadgeButton(),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Hero(
                tag: 'product-image-${product.id}',
                child: ProductImage(url: product.imageUrl, iconSize: 64),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.category,
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product.title,
                    style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatPrice(product.price),
                    style: textTheme.headlineMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'KDV dahil',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Ürün Açıklaması',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: textTheme.bodyLarge?.copyWith(height: 1.5, color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  const _InfoTile(
                    icon: Icons.local_shipping_outlined,
                    title: 'Ücretsiz kargo',
                    subtitle: '1.000 ₺ ve üzeri siparişlerde',
                  ),
                  const _InfoTile(
                    icon: Icons.assignment_return_outlined,
                    title: '14 gün içinde ücretsiz iade',
                    subtitle: 'Kolay ve hızlı iade süreci',
                  ),
                  const _InfoTile(
                    icon: Icons.verified_user_outlined,
                    title: 'Güvenli ödeme',
                    subtitle: 'Ödeme bilgileriniz şifrelenerek korunur',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // Alt sabit çubuk: sepette yoksa "Sepete Ekle", varsa adet kontrolü + "Sepete Git"
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6))),
          ),
          child: quantity == 0
              ? SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: () => _addToCart(context),
                    icon: const Icon(Icons.add_shopping_cart_rounded),
                    label: const Text('Sepete Ekle'),
                  ),
                )
              : Row(
                  children: [
                    QuantityStepper(
                      quantity: quantity,
                      onIncrement: () => cart.add(product),
                      onDecrement: () => cart.decrement(product),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: FilledButton.icon(
                          onPressed: () => Navigator.pushNamed(context, CartScreen.routeName),
                          icon: const Icon(Icons.shopping_bag_outlined),
                          label: Text('Sepete Git (${cart.totalQuantity})'),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.title, required this.subtitle});

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 22, color: colors.onPrimaryContainer),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
