import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../state/cart_scope.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import 'product_detail_screen.dart';

/// Sepet ekranı: ürün listesi, adet değiştirme, kaydırarak silme (geri alma
/// destekli), tutar özeti ve BottomSheet ile sipariş onayı.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static const String routeName = '/cart';

  Future<void> _confirmClear(BuildContext context, CartScopeState cart) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sepet temizlensin mi?'),
        content: const Text('Sepetteki tüm ürünler çıkarılacak.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Temizle')),
        ],
      ),
    );
    if (confirmed == true) cart.clear();
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartScope.of(context);
    final items = cart.items;

    return Scaffold(
      appBar: AppBar(
        title: Text(cart.isEmpty ? 'Sepetim' : 'Sepetim (${cart.totalQuantity})'),
        actions: [
          if (!cart.isEmpty)
            TextButton.icon(
              onPressed: () => _confirmClear(context, cart),
              icon: const Icon(Icons.delete_sweep_outlined),
              label: const Text('Temizle'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Sepetin boş',
              message: 'Beğendiğin ürünleri sepete ekleyerek alışverişe başlayabilirsin.',
              actionLabel: 'Alışverişe Başla',
              onAction: () => Navigator.popUntil(context, (route) => route.isFirst),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = items[index];
                return Dismissible(
                  key: ValueKey<int>(item.product.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onErrorContainer),
                  ),
                  onDismissed: (_) {
                    cart.remove(item.product);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('${item.product.title} sepetten çıkarıldı'),
                          action: SnackBarAction(
                            label: 'Geri Al',
                            onPressed: () => cart.add(item.product, quantity: item.quantity),
                          ),
                        ),
                      );
                  },
                  child: _CartItemTile(item: item, cart: cart),
                );
              },
            ),
      bottomNavigationBar: cart.isEmpty ? null : _CartSummary(cart: cart),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  const _CartItemTile({required this.item, required this.cart});

  final CartItem item;
  final CartScopeState cart;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, ProductDetailScreen.routeName, arguments: item.product),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 84,
                  height: 84,
                  child: ProductImage(url: item.product.imageUrl, iconSize: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Birim: ${formatPrice(item.product.price)}',
                      style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        QuantityStepper(
                          compact: true,
                          quantity: item.quantity,
                          onIncrement: () => cart.add(item.product),
                          onDecrement: () => cart.decrement(item.product),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            formatPrice(item.lineTotal),
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.cart});

  final CartScopeState cart;

  /// Sipariş özetini alt modal (BottomSheet) olarak gösterir.
  void _showCheckoutSheet(BuildContext context) {
    // Modal kapandıktan sonra kullanılacakları önceden al (context artık geçerli olmayabilir).
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final maxListHeight = MediaQuery.sizeOf(sheetContext).height * 0.4;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Sipariş Özeti', style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxListHeight),
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final item in cart.items)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.quantity} x ${item.product.title}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(formatPrice(item.lineTotal)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 24),
                _SummaryRow(label: 'Kargo', value: cart.shippingCost == 0 ? 'Ücretsiz' : formatPrice(cart.shippingCost)),
                _SummaryRow(label: 'Ödenecek Tutar', value: formatPrice(cart.grandTotal), emphasize: true),
                const SizedBox(height: 16),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Siparişi Onayla'),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      cart.clear();
                      navigator.popUntil((route) => route.isFirst);
                      messenger
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(content: Text('Siparişiniz alındı! Teşekkür ederiz.')),
                        );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final remainingForFreeShipping = CartScopeState.freeShippingThreshold - cart.subtotal;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6))),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (remainingForFreeShipping > 0)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Icon(Icons.local_shipping_outlined, size: 18, color: colors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${formatPrice(remainingForFreeShipping)} daha ekle, kargo bedava!',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.primary),
                      ),
                    ),
                  ],
                ),
              ),
            _SummaryRow(label: 'Ara Toplam', value: formatPrice(cart.subtotal)),
            _SummaryRow(label: 'Kargo', value: cart.shippingCost == 0 ? 'Ücretsiz' : formatPrice(cart.shippingCost)),
            const Divider(height: 20),
            _SummaryRow(label: 'Toplam', value: formatPrice(cart.grandTotal), emphasize: true),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () => _showCheckoutSheet(context),
                child: const Text('Siparişi Tamamla'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value, this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final style = emphasize
        ? textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : textTheme.bodyMedium;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
