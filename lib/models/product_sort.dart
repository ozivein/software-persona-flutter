import 'package:flutter/material.dart';

import '../utils/formatters.dart';
import 'product.dart';

/// Katalogdaki sıralama seçenekleri.
enum ProductSort {
  recommended('Önerilen', Icons.auto_awesome_outlined),
  priceAsc('Fiyat: Artan', Icons.arrow_upward_rounded),
  priceDesc('Fiyat: Azalan', Icons.arrow_downward_rounded),
  nameAsc('İsim: A-Z', Icons.sort_by_alpha_rounded);

  const ProductSort(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Listeyi değiştirmeden sıralanmış yeni bir liste döndürür.
  /// "Önerilen" seçeneği JSON'daki orijinal sırayı korur.
  List<Product> apply(List<Product> products) {
    final sorted = List<Product>.of(products);
    switch (this) {
      case ProductSort.recommended:
        break;
      case ProductSort.priceAsc:
        sorted.sort((a, b) => a.price.compareTo(b.price));
      case ProductSort.priceDesc:
        sorted.sort((a, b) => b.price.compareTo(a.price));
      case ProductSort.nameAsc:
        sorted.sort((a, b) => compareTurkish(a.title, b.title));
    }
    return sorted;
  }
}
