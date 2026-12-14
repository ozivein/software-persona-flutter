import 'package:flutter/material.dart';

import '../screens/cart_screen.dart';
import '../state/cart_scope.dart';

/// AppBar'daki sepet ikonu. Sepetteki toplam ürün adedini rozet (badge)
/// olarak gösterir; sepet değiştiği anda otomatik güncellenir.
class CartBadgeButton extends StatelessWidget {
  const CartBadgeButton({super.key});

  @override
  Widget build(BuildContext context) {
    // CartScope.of: sepet değişince bu widget yeniden çizilir.
    final count = CartScope.of(context).totalQuantity;

    return IconButton(
      tooltip: 'Sepet',
      onPressed: () {
        // Zaten sepet ekranındaysak tekrar açma.
        if (ModalRoute.of(context)?.settings.name == CartScreen.routeName) return;
        Navigator.pushNamed(context, CartScreen.routeName);
      },
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
