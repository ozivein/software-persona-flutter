import 'package:flutter/material.dart';

import '../data/banner_data.dart';
import '../data/product_data.dart';
import '../models/product.dart';
import '../models/product_sort.dart';
import '../state/cart_scope.dart';
import '../state/preferences_scope.dart';
import '../utils/formatters.dart';
import '../widgets/cart_badge_button.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';
import '../widgets/promo_banner.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

/// Ana sayfa: kampanya banner'ı, arama, kategori filtresi ve 2 sütunlu ürün ızgarası.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key, this.repository = const ProductRepository()});

  static const String routeName = '/';

  final ProductRepository repository;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const String _allCategories = 'Tümü';

  late Future<List<Product>> _productsFuture;
  final TextEditingController _searchController = TextEditingController();

  String _query = '';
  String _selectedCategory = _allCategories;
  ProductSort _sort = ProductSort.recommended;
  bool _favoritesOnly = false;

  @override
  void initState() {
    super.initState();
    _productsFuture = widget.repository.fetchProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _productsFuture = widget.repository.fetchProducts());
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _selectedCategory = _allCategories;
      _favoritesOnly = false;
    });
  }

  /// Arama metni başlık, açıklama ve kategoride aranır (Türkçe harf uyumlu).
  /// Ardından favori filtresi ve seçili sıralama uygulanır.
  List<Product> _applyFilters(List<Product> products, Set<int> favoriteIds) {
    final query = toTurkishLower(_query.trim());
    final filtered = products.where((product) {
      if (_favoritesOnly && !favoriteIds.contains(product.id)) return false;
      final categoryMatches =
          _selectedCategory == _allCategories || product.category == _selectedCategory;
      final queryMatches = query.isEmpty ||
          toTurkishLower(product.title).contains(query) ||
          toTurkishLower(product.description).contains(query) ||
          toTurkishLower(product.category).contains(query);
      return categoryMatches && queryMatches;
    }).toList();
    return _sort.apply(filtered);
  }

  void _addToCart(Product product) {
    CartScope.read(context).add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.title} sepete eklendi'),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'Sepete Git',
            onPressed: () => Navigator.pushNamed(context, CartScreen.routeName),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    // Kartlardaki "sepette kaç adet var" rozetinin güncel kalması için sepete abone olunur.
    final cart = CartScope.of(context);
    final preferences = PreferencesScope.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mini Katalog',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              'Bugün ne keşfetmek istersin?',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _favoritesOnly ? 'Tüm ürünleri göster' : 'Yalnızca favoriler',
            isSelected: _favoritesOnly,
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
            icon: const Icon(Icons.favorite_border_rounded),
            selectedIcon: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
          ),
          IconButton(
            tooltip: Theme.of(context).brightness == Brightness.dark ? 'Açık temaya geç' : 'Koyu temaya geç',
            onPressed: () => PreferencesScope.read(context).toggleTheme(Theme.of(context).brightness),
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
          const CartBadgeButton(),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || snapshot.data == null) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Ürünler yüklenemedi',
              message: 'Bir sorun oluştu. Lütfen tekrar deneyin.',
              actionLabel: 'Tekrar dene',
              onAction: _reload,
            );
          }

          final products = snapshot.data!;
          final categories = <String>[
            _allCategories,
            ...{for (final product in products) product.category},
          ];
          final visibleProducts = _applyFilters(products, preferences.favoriteIds);

          return LayoutBuilder(
            builder: (context, constraints) {
              // Telefonda 2 sütun; tablet ve web'de ekran genişledikçe 3-4 sütun.
              final crossAxisCount = constraints.maxWidth >= 900
                  ? 4
                  : constraints.maxWidth >= 600
                      ? 3
                      : 2;

              return SingleChildScrollView(
                padding: const EdgeInsets.only(top: 8, bottom: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PromoBanner(banners: kCampaignBanners),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (value) => setState(() => _query = value),
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: 'Ürün, kategori veya açıklama ara',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Aramayı temizle',
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _query = '');
                                  },
                                ),
                          filled: true,
                          fillColor: colors.surface,
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: colors.outlineVariant),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: colors.outlineVariant),
                          ),
                        ),
                      ),
                    ),
                    CategoryFilterBar(
                      categories: categories,
                      selected: _selectedCategory,
                      onSelected: (category) => setState(() => _selectedCategory = category),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              _favoritesOnly
                                  ? 'Favorilerim'
                                  : _selectedCategory == _allCategories
                                      ? 'Tüm Ürünler'
                                      : _selectedCategory,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${visibleProducts.length} ürün',
                            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const Spacer(),
                          _SortMenu(
                            value: _sort,
                            onChanged: (sort) => setState(() => _sort = sort),
                          ),
                        ],
                      ),
                    ),
                    if (visibleProducts.isEmpty && _favoritesOnly && preferences.favoriteCount == 0)
                      EmptyState(
                        icon: Icons.favorite_border_rounded,
                        title: 'Henüz favorin yok',
                        message: 'Beğendiğin ürünlerin kalp simgesine dokun; hepsi burada listelenir.',
                        actionLabel: 'Tüm ürünlere dön',
                        onAction: () => setState(() => _favoritesOnly = false),
                      )
                    else if (visibleProducts.isEmpty)
                      EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'Sonuç bulunamadı',
                        message: 'Arama terimini veya kategori seçimini değiştirmeyi deneyin.',
                        actionLabel: 'Filtreleri temizle',
                        onAction: _clearFilters,
                      )
                    else
                      // Izgara, sayfanın geri kalanıyla birlikte kaysın diye kendi
                      // kaydırmasını kapatır (shrinkWrap + NeverScrollableScrollPhysics).
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: visibleProducts.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.66,
                        ),
                        itemBuilder: (context, index) {
                          final product = visibleProducts[index];
                          return ProductCard(
                            product: product,
                            quantityInCart: cart.quantityOf(product),
                            // Named route + route argument ile detay sayfasına geçiş
                            onTap: () => Navigator.pushNamed(
                              context,
                              ProductDetailScreen.routeName,
                              arguments: product,
                            ),
                            onAddToCart: () => _addToCart(product),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Ürün sayısının yanında duran sıralama menüsü.
class _SortMenu extends StatelessWidget {
  const _SortMenu({required this.value, required this.onChanged});

  final ProductSort value;
  final ValueChanged<ProductSort> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PopupMenuButton<ProductSort>(
      tooltip: 'Sırala',
      initialValue: value,
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      itemBuilder: (context) => [
        for (final sort in ProductSort.values)
          PopupMenuItem<ProductSort>(
            value: sort,
            child: Row(
              children: [
                Icon(sort.icon, size: 18, color: sort == value ? colors.primary : null),
                const SizedBox(width: 12),
                Text(
                  sort.label,
                  style: TextStyle(fontWeight: sort == value ? FontWeight.w700 : FontWeight.w400),
                ),
              ],
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.swap_vert_rounded, size: 18, color: colors.primary),
            const SizedBox(width: 4),
            Text(
              value.label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: colors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
