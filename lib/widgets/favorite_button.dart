import 'package:flutter/material.dart';

import '../models/product.dart';
import '../state/preferences_scope.dart';

/// Ürünü favorilere ekleyen/çıkaran kalp düğmesi. Kartta ve detay ekranında kullanılır.
/// Durumu [PreferencesScope]'tan okur; favoriler değişince kendiliğinden yeniden çizilir.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.product, this.size = 20});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isFavorite = PreferencesScope.of(context).isFavorite(product);
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: IconButton(
        tooltip: isFavorite ? 'Favorilerden çıkar' : 'Favorilere ekle',
        visualDensity: VisualDensity.compact,
        isSelected: isFavorite,
        onPressed: () {
          final added = PreferencesScope.read(context).toggleFavorite(product);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(added ? '${product.title} favorilere eklendi' : '${product.title} favorilerden çıkarıldı'),
                duration: const Duration(milliseconds: 1500),
              ),
            );
        },
        // Kalp dolarken küçük bir büyüme animasyonu
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
          child: Icon(
            isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey<bool>(isFavorite),
            size: size,
            color: isFavorite ? Colors.redAccent : colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
