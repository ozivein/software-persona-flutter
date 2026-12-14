/// Katalogdaki bir ürünü temsil eden veri modeli.
///
/// JSON'dan nesne üretmek için [Product.fromJson], nesneyi tekrar JSON'a
/// çevirmek için [toJson] kullanılır.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.imageUrl,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String imageUrl;

  /// JSON haritasından [Product] üretir.
  ///
  /// `price` alanı JSON'da tam sayı (ör. 450) veya ondalıklı (ör. 449.90)
  /// gelebileceği için önce [num] olarak okunup [double]'a çevrilir.
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      imageUrl: json['imageUrl'] as String,
    );
  }

  /// Nesneyi JSON'a çevrilebilir bir haritaya dönüştürür.
  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
    };
  }

  /// İki ürün, id'leri aynıysa eşit kabul edilir.
  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Product(id: $id, title: $title, price: $price)';
}
