import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mini_katalog/data/product_data.dart';
import 'package:mini_katalog/main.dart';
import 'package:mini_katalog/models/product.dart';
import 'package:mini_katalog/models/product_sort.dart';
import 'package:mini_katalog/utils/formatters.dart';

void main() {
  group('Product modeli', () {
    test('fromJson ve toJson birbirinin tersidir', () {
      final json = <String, dynamic>{
        'id': 42,
        'title': 'Deneme Ürünü',
        'description': 'Açıklama',
        'price': 450, // tam sayı fiyat da double'a çevrilmeli
        'category': 'Test',
        'imageUrl': 'https://example.com/a.png',
      };

      final product = Product.fromJson(json);
      expect(product.price, 450.0);
      expect(product.toJson()['title'], 'Deneme Ürünü');
      expect(Product.fromJson(product.toJson()), product);
    });

    test('yerel JSON en az 8 ürün içerir ve hatasız çözülür', () {
      final products = ProductRepository.parseProducts(kProductsJson);
      expect(products.length, greaterThanOrEqualTo(8));
      expect(products.map((p) => p.id).toSet().length, products.length, reason: 'id\'ler benzersiz olmalı');
    });
  });

  group('Biçimlendirme', () {
    test('formatPrice Türkçe binlik ve ondalık ayıracı kullanır', () {
      expect(formatPrice(1299.9), '1.299,90 ₺');
      expect(formatPrice(49.9), '49,90 ₺');
      expect(formatPrice(1000000), '1.000.000,00 ₺');
    });

    test('toTurkishLower I/İ harflerini doğru çevirir', () {
      expect(toTurkishLower('IŞIK'), 'ışık');
      expect(toTurkishLower('İZMİR'), 'izmir');
    });

    test('compareTurkish Türk alfabesi sırasını kullanır', () {
      final words = ['Zil', 'Çanta', 'Ihlamur', 'Hız', 'Cep', 'İğne', 'Şal', 'Saat'];
      words.sort(compareTurkish);
      expect(words, ['Cep', 'Çanta', 'Hız', 'Ihlamur', 'İğne', 'Saat', 'Şal', 'Zil']);
    });
  });

  group('Sıralama', () {
    final products = ProductRepository.parseProducts(kProductsJson);

    test('fiyata göre artan ve azalan sıralar', () {
      final asc = ProductSort.priceAsc.apply(products).map((p) => p.price).toList();
      final desc = ProductSort.priceDesc.apply(products).map((p) => p.price).toList();
      expect(asc, [...asc]..sort());
      expect(desc, asc.reversed.toList());
    });

    test('önerilen sıralama orijinal sırayı korur ve listeyi değiştirmez', () {
      final original = products.map((p) => p.id).toList();
      ProductSort.priceDesc.apply(products);
      expect(ProductSort.recommended.apply(products).map((p) => p.id).toList(), original);
      expect(products.map((p) => p.id).toList(), original);
    });
  });

  testWidgets('katalog yüklenir ve sepete ekleme rozeti günceller', (tester) async {
    // 360x800 mantıksal piksellik telefon ekranı
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MiniKatalogRoot(initialThemeMode: ThemeMode.light));

    // Simüle edilen ağ gecikmesi sırasında yükleniyor göstergesi
    expect(find.byType(CircularProgressIndicator), findsWidgets);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Kablosuz Kulaklık Pro'), findsOneWidget);

    // Başta sepet boş: rozet etiketi görünmez
    final appBarBadge = find.descendant(of: find.byType(AppBar), matching: find.byType(Badge));
    expect(tester.widget<Badge>(appBarBadge).isLabelVisible, isFalse);

    // İlk ürünün "Sepete ekle" butonuna bas
    final addButton = find.byTooltip('Sepete ekle').first;
    await tester.ensureVisible(addButton);
    await tester.pump();
    await tester.tap(addButton);
    await tester.pump();

    expect(tester.widget<Badge>(appBarBadge).isLabelVisible, isTrue);
    expect(find.descendant(of: appBarBadge, matching: find.text('1')), findsOneWidget);
  });

  testWidgets('arama sonuç bulunamazsa boş durum gösterilir', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MiniKatalogRoot(initialThemeMode: ThemeMode.light));
    await tester.pump(const Duration(seconds: 1));

    await tester.enterText(find.byType(TextField), 'olmayan-urun-xyz');
    await tester.pump();

    expect(find.text('Sonuç bulunamadı'), findsOneWidget);
  });

  testWidgets('favoriye eklenen ürün favori filtresinde listelenir', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MiniKatalogRoot(initialThemeMode: ThemeMode.light));
    await tester.pump(const Duration(seconds: 1));

    // Favori yokken filtre boş durum mesajı gösterir
    await tester.tap(find.byTooltip('Yalnızca favoriler'));
    await tester.pump();
    expect(find.text('Henüz favorin yok'), findsOneWidget);

    // Filtreyi kapat, ilk ürünü favorilere ekle, filtreyi tekrar aç
    await tester.tap(find.byTooltip('Tüm ürünleri göster'));
    await tester.pump();
    final heart = find.byTooltip('Favorilere ekle').first;
    await tester.ensureVisible(heart);
    await tester.pump();
    await tester.tap(heart);
    await tester.pump();

    await tester.tap(find.byTooltip('Yalnızca favoriler'));
    await tester.pump();
    expect(find.text('Favorilerim'), findsOneWidget);
    expect(find.text('1 ürün'), findsOneWidget);
    expect(find.text('Kablosuz Kulaklık Pro'), findsOneWidget);
  });

  testWidgets('tema düğmesi açık ve koyu tema arasında geçiş yapar', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MiniKatalogRoot(initialThemeMode: ThemeMode.light));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.light);

    await tester.tap(find.byTooltip('Koyu temaya geç'));
    // Banner'ın otomatik kaydırma zamanlayıcısı yüzünden pumpAndSettle bitmez;
    // tema geçiş animasyonu için sabit süre ilerletilir.
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, ThemeMode.dark);
    expect(find.byTooltip('Açık temaya geç'), findsOneWidget);
  });
}