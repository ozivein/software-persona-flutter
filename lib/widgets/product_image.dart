import 'package:flutter/material.dart';

/// Ağdan ürün görseli yükler.
///
/// - Yüklenirken: ilerleme göstergesi
/// - Hata olursa (internet yok, adres hatalı, 404 vb.): uygulama çökmez,
///   errorBuilder ile şık bir ikon/placeholder gösterilir.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.iconSize = 40,
  });

  final String url;
  final BoxFit fit;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final expected = progress.expectedTotalBytes;
        return Container(
          color: colors.surfaceContainerHighest,
          alignment: Alignment.center,
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              value: expected == null ? null : progress.cumulativeBytesLoaded / expected,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => _ImagePlaceholder(iconSize: iconSize),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.iconSize});

  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.secondaryContainer],
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_not_supported_outlined, size: iconSize, color: colors.onPrimaryContainer),
          if (iconSize >= 40) ...[
            const SizedBox(height: 8),
            Text(
              'Görsel yüklenemedi',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.onPrimaryContainer),
            ),
          ],
        ],
      ),
    );
  }
}
