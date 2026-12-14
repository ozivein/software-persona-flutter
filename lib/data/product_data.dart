import 'dart:convert';

import '../models/product.dart';

/// Bir REST API'den geliyormuş gibi davranan yerel JSON verisi.
///
/// Görseller picsum.photos üzerinden sabit "seed" değerleriyle gelir; aynı
/// seed her zaman aynı fotoğrafı döndürür. Gerçek ürün görselleriyle
/// değiştirmek için yalnızca `imageUrl` alanlarını güncellemek yeterlidir.
const String kProductsJson = '''
[
  {
    "id": 1,
    "title": "Kablosuz Kulaklık Pro",
    "description": "Aktif gürültü engelleme, 30 saate kadar pil ömrü ve hızlı şarj desteği sunan kulak üstü kablosuz kulaklık. Katlanabilir tasarımı sayesinde çantanızda yer kaplamaz.",
    "price": 1299.90,
    "category": "Elektronik",
    "imageUrl": "https://picsum.photos/seed/katalog-kulaklik/600/600"
  },
  {
    "id": 2,
    "title": "Akıllı Saat S2",
    "description": "Nabız ve uyku takibi, 50 metreye kadar suya dayanıklılık ve 7 günlük pil ömrü. Telefon bildirimlerinizi bileğinizden takip edin.",
    "price": 2499.00,
    "category": "Elektronik",
    "imageUrl": "https://picsum.photos/seed/katalog-saat/600/600"
  },
  {
    "id": 3,
    "title": "Bluetooth Hoparlör Mini",
    "description": "Avuç içi boyutunda, 360 derece ses veren taşınabilir hoparlör. IPX7 su geçirmezlik sayesinde plajda ve havuz başında güvenle kullanılabilir.",
    "price": 749.50,
    "category": "Elektronik",
    "imageUrl": "https://picsum.photos/seed/katalog-hoparlor/600/600"
  },
  {
    "id": 4,
    "title": "Oversize Pamuklu Tişört",
    "description": "%100 organik pamuktan üretilen, rahat kesimli unisex tişört. Yıkamada çekme yapmaz, rengini uzun süre korur.",
    "price": 349.90,
    "category": "Giyim",
    "imageUrl": "https://picsum.photos/seed/katalog-tisort/600/600"
  },
  {
    "id": 5,
    "title": "Su Geçirmez Rüzgarlık",
    "description": "Hafif, nefes alabilen ve su itici kumaştan üretilmiş kapüşonlu rüzgarlık. Kendi cebine katlanarak taşınabilir.",
    "price": 1149.00,
    "category": "Giyim",
    "imageUrl": "https://picsum.photos/seed/katalog-ruzgarlik/600/600"
  },
  {
    "id": 6,
    "title": "Klasik Deri Sneaker",
    "description": "Hakiki deri üst yüzey, ortopedik iç taban ve kaymaz kauçuk dış taban. Gün boyu konfor için tasarlandı.",
    "price": 1899.00,
    "category": "Giyim",
    "imageUrl": "https://picsum.photos/seed/katalog-sneaker/600/600"
  },
  {
    "id": 7,
    "title": "Seramik Kahve Kupası Seti",
    "description": "El yapımı sırlı seramikten 4 adet 350 ml kupa. Bulaşık makinesinde ve mikrodalgada kullanıma uygundur.",
    "price": 429.00,
    "category": "Ev & Yaşam",
    "imageUrl": "https://picsum.photos/seed/katalog-kupa/600/600"
  },
  {
    "id": 8,
    "title": "Aromaterapi Mum",
    "description": "Soya mumu ve doğal lavanta yağıyla hazırlanmış, yaklaşık 40 saat yanma süresine sahip dekoratif mum.",
    "price": 189.90,
    "category": "Ev & Yaşam",
    "imageUrl": "https://picsum.photos/seed/katalog-mum/600/600"
  },
  {
    "id": 9,
    "title": "Laptop Sırt Çantası",
    "description": "15.6 inç dizüstü bilgisayar bölmeli, USB şarj çıkışlı ve hırsızlığa karşı gizli fermuarlı su itici sırt çantası.",
    "price": 899.00,
    "category": "Aksesuar",
    "imageUrl": "https://picsum.photos/seed/katalog-canta/600/600"
  },
  {
    "id": 10,
    "title": "Polarize Güneş Gözlüğü",
    "description": "UV400 korumalı polarize camlar ve hafif metal çerçeve. Koruyucu kılıf ve temizleme beziyle birlikte gelir.",
    "price": 659.00,
    "category": "Aksesuar",
    "imageUrl": "https://picsum.photos/seed/katalog-gozluk/600/600"
  }
]
''';

/// Ürün verisine erişim katmanı.
///
/// Ekranlar veriye doğrudan değil bu sınıf üzerinden ulaşır; ileride gerçek
/// bir API'ye geçildiğinde yalnızca [fetchProducts] değiştirilir.
class ProductRepository {
  const ProductRepository();

  /// Ağ gecikmesini simüle ederek ürünleri döndürür.
  Future<List<Product>> fetchProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return parseProducts(kProductsJson);
  }

  /// JSON metnini [Product] listesine çevirir.
  static List<Product> parseProducts(String source) {
    final decoded = jsonDecode(source) as List<dynamic>;
    return decoded
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
