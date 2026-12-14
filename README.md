# Mini Katalog

[![CI](https://github.com/ozivein/software-persona-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/ozivein/software-persona-flutter/actions/workflows/ci.yml)
![Flutter](https://img.shields.io/badge/Flutter-3.27%2B-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.6%2B-0175C2?logo=dart&logoColor=white)
![Harici paket](https://img.shields.io/badge/harici_paket-0-brightgreen)
![Lisans](https://img.shields.io/badge/lisans-MIT-green)

Flutter ve Dart ile geliştirilmiş, **hiçbir harici paket kullanmayan** bir ürün kataloğu ve sepet uygulaması. Yalnızca Flutter SDK'nın yerleşik `package:flutter/material.dart` kütüphanesi ve Dart'ın `dart:convert` / `dart:async` kütüphaneleri kullanılmıştır. `pubspec.yaml` dosyasında pub.dev'den tek bir bağımlılık yoktur.

Uygulama; JSON'dan ürün listesi okuma, ızgara (grid) yerleşimi, sayfalar arası veri aktarımı (named routes + route arguments) ve `StatefulWidget` + `setState` ile durum yönetimi konularını gösteren eğitim amaçlı bir projedir.

> **Hızlı bakış**
> - **Çalıştır:** `flutter create . --project-name mini_katalog` → `flutter pub get` → `flutter run -d chrome`
> - **Ekranlar:** Katalog (banner, arama, kategori, sıralama, favoriler) → Ürün detayı (Hero animasyonu) → Sepet (kaydırarak silme, geri al, BottomSheet sipariş özeti)
> - **Öne çıkanlar:** Sıfır harici paket, `InheritedWidget` tabanlı durum paylaşımı, açık/koyu tema geçişi, Türkçe alfabeye uygun arama ve sıralama, widget testleri ve GitHub Actions CI.

## Kullanılan sürümler

| Araç | Sürüm |
|------|-------|
| Flutter | **3.27 veya üzeri** (güncel stable: 3.50.3) |
| Dart | 3.6 veya üzeri |
| Tasarım | Material 3 (açık ve koyu tema) |
| Harici paket | Yok |

> Flutter 3.27 alt sınırı, renk saydamlığı için kullanılan `Color.withValues()` API'sinden gelir. Kendi sürümünüzü `flutter --version` ile kontrol edebilirsiniz.

## Ekranlar ve özellikler

### 1. Ana Sayfa / Katalog
- **Kampanya banner'ı:** 4 saniyede bir kendiliğinden kayan, gradyan arka planlı slaytlar ve sayfa göstergesi (`PageView` + `Timer`).
- **Arama çubuğu:** Başlık, açıklama ve kategoride anlık arama. Türkçe büyük/küçük harf uyumludur; "IŞIK" araması "ışık" ile eşleşir.
- **Kategori filtresi:** Yatay kaydırılabilir `ChoiceChip`'ler (Tümü, Elektronik, Giyim, Ev & Yaşam, Aksesuar).
- **Ürün ızgarası:** `GridView.builder` ile 2 sütunlu kartlar. Tablet ve web'de ekran genişledikçe 3 ve 4 sütuna çıkar. Her kartta görsel, kategori etiketi, başlık, fiyat ve hızlı "Sepete ekle" butonu bulunur; sepetteki adet butonun üzerinde rozet olarak görünür.
- **Sıralama menüsü:** Önerilen, fiyat (artan/azalan) ve isim (A-Z). İsim sıralaması Türk alfabesine göre yapılır; "Çanta" "Zil"den sonraya düşmez.
- **Favoriler:** Her kartta ve detay ekranında kalp düğmesi. AppBar'daki kalp ikonu yalnızca favori ürünleri listeler.
- **Tema geçişi:** AppBar'daki güneş/ay ikonuyla açık ve koyu tema arasında geçiş. İlk açılışta cihazın teması kullanılır.
- **AppBar sepet ikonu:** Sepetteki toplam ürün adedini gösteren, canlı güncellenen rozet (`Badge`).
- **Yükleniyor / hata / boş sonuç** durumlarının her biri için ayrı görünüm.

### 2. Ürün Detayı
- `Navigator.pushNamed(context, '/product', arguments: product)` ile açılır.
- Aşağı kaydırıldıkça küçülen büyük ürün görseli (`SliverAppBar`) ve kataloğa geçişte `Hero` animasyonu.
- Kategori, başlık, fiyat, açıklama, kargo/iade/güvenli ödeme bilgileri.
- AppBar'da favori düğmesi; katalogdaki kartla aynı durumu paylaşır.
- Alt sabit çubuk: ürün sepette yoksa **"Sepete Ekle"**; varsa **adet artır/azalt** kontrolü ve **"Sepete Git"** butonu.

### 3. Sepet
- Eklenen ürünlerin listesi, adet değiştirme ve satır toplamı.
- **Kaydırarak silme** (`Dismissible`) ve **"Geri Al"** seçeneği.
- Ara toplam, kargo (1.000 ₺ üzeri ücretsiz) ve genel toplam özeti. "X ₺ daha ekle, kargo bedava" ipucu da gösterilir.
- **"Siparişi Tamamla"** butonu sipariş özetini bir **alt modal (BottomSheet)** içinde gösterir. Onaylanınca sepet temizlenir ve ana sayfaya dönülür.

### Görsel hata yönetimi
Tüm görseller `Image.network` ile yüklenir:
- `loadingBuilder`: Yüklenirken ilerleme göstergesi gösterir.
- `errorBuilder`: İnternet yoksa veya adres hatalıysa uygulama çökmez; gradyanlı arka plan üzerinde ikon ve "Görsel yüklenemedi" yazısı gösterilir.

Denemek için `lib/data/product_data.dart` içindeki herhangi bir `imageUrl` değerini bozun veya cihazın internetini kapatın.

## Proje yapısı

```
lib/
├── main.dart                     # Uygulama girişi, tema, named routes
├── models/
│   ├── product.dart              # Product modeli (fromJson / toJson)
│   ├── cart_item.dart            # Sepet satırı (ürün + adet)
│   ├── product_sort.dart         # Sıralama seçenekleri (enum + sıralama mantığı)
│   └── campaign_banner.dart      # Banner slayt modeli
├── data/
│   ├── product_data.dart         # 10 ürünlük yerel JSON + ProductRepository
│   └── banner_data.dart          # Kampanya slaytları
├── state/
│   ├── cart_scope.dart           # Sepet durumu: StatefulWidget + setState + InheritedWidget
│   └── preferences_scope.dart    # Favoriler ve tema modu (aynı desen)
├── screens/
│   ├── catalog_screen.dart       # Ana sayfa / katalog
│   ├── product_detail_screen.dart
│   └── cart_screen.dart          # Sepet + BottomSheet sipariş özeti
├── widgets/
│   ├── product_card.dart         # Izgaradaki ürün kartı
│   ├── product_image.dart        # loadingBuilder + errorBuilder'lı ağ görseli
│   ├── promo_banner.dart         # Otomatik kayan kampanya banner'ı
│   ├── category_filter_bar.dart  # Kategori çipleri
│   ├── cart_badge_button.dart    # AppBar'daki rozetli sepet ikonu
│   ├── favorite_button.dart      # Kalp düğmesi (kart + detay)
│   ├── quantity_stepper.dart     # [ − ] 2 [ + ] adet kontrolü
│   └── empty_state.dart          # Boş liste / hata görünümü
└── utils/
    └── formatters.dart           # Fiyat biçimlendirme (1.299,90 ₺), Türkçe küçük harf ve sıralama
test/
└── widget_test.dart              # Model, biçimlendirme, sıralama, sepet, favori ve tema testleri
.github/workflows/ci.yml          # GitHub Actions: flutter analyze + flutter test
```

### Mimari notlar

**Veri akışı:** `ProductRepository.fetchProducts()`, 600 ms'lik yapay bir gecikmeyle API çağrısını taklit eder. Ardından `kProductsJson` metnini `jsonDecode` ile çözer ve her öğeyi `Product.fromJson` ile modele çevirir. Katalog ekranı bu `Future`'ı `FutureBuilder` ile dinler. Gerçek bir API'ye geçmek için yalnızca `fetchProducts` metodunu değiştirmek yeterlidir.

**Durum yönetimi (sepet):**
- Sepet, uygulamanın en üstündeki `CartScope` adlı bir `StatefulWidget`'ın `State`'inde tutulur. Ekleme, azaltma, silme ve temizleme işlemlerinin hepsi `setState` ile yapılır.
- `Navigator` ile açılan her sayfa ayrı bir route'tur ve üstteki `setState` bu sayfaları kendiliğinden yeniden çizmez. Bu yüzden sepet, Flutter'ın yerleşik `InheritedWidget` mekanizmasıyla paylaşılır.
- Böylece `CartScope.of(context)` çağıran her widget, sepet değiştiği anda yeniden çizilir: AppBar rozeti, ürün kartları, detay sayfası ve sepet ekranı.
- Favoriler ve tema modu aynı desenle `PreferencesScope` içinde tutulur. Tema modu `MaterialApp`'e verildiği için bu scope en üstte, `MaterialApp`'in de üzerinde durur.

**Navigasyon:**
- `MaterialApp.routes` tanımları: `/` (katalog) ve `/cart` (sepet).
- `onGenerateRoute` tanımı: `/product`. Bu route, `RouteSettings.arguments` içinde gelen `Product` nesnesini detay ekranına aktarır.

## Kurulum ve çalıştırma

### Gereksinimler
- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.27 veya üzeri
- Bir hedef: Android emülatörü/cihazı, iOS simülatörü (macOS), Chrome veya masaüstü
- Kurulumu doğrulamak için: `flutter doctor`

### Adımlar

```bash
# 1. Repoyu klonlayın
git clone https://github.com/ozivein/software-persona-flutter.git
cd software-persona-flutter

# 2. Platform klasörlerini oluşturun (android/, ios/, web/ ... repoda yoksa)
#    Var olan lib/, test/ ve pubspec.yaml dosyalarının üzerine yazılmaz.
flutter create . --project-name mini_katalog

# 3. Bağımlılıkları indirin (yalnızca Flutter SDK)
flutter pub get

# 4. Çalıştırın
flutter run                 # bağlı cihaz/emülatörde
flutter run -d chrome       # tarayıcıda
```

Uygulama açıkken terminalde `r` tuşu hot reload, `R` tuşu hot restart yapar.

### Diğer komutlar

```bash
flutter analyze     # statik kod analizi
flutter test        # birim ve widget testleri
flutter build apk   # Android APK üretir (build/app/outputs/flutter-apk/)
flutter build web   # Web sürümü üretir (build/web/)
```

## GitHub'a yükleme

```bash
git init
git add .
git commit -m "Mini Katalog: ilk sürüm"
git branch -M main
git remote add origin https://github.com/ozivein/software-persona-flutter.git
git push -u origin main
```

> 2. adımda (`flutter create .`) oluşan platform klasörlerini de commit'leyin. Böylece repoyu klonlayan kişi doğrudan `flutter pub get` ve `flutter run` ile çalıştırabilir.

## Ekran görüntüleri

Uygulamayı çalıştırıp aldığınız görüntüleri `docs/screenshots/` klasörüne ekleyin ve aşağıdaki satırları açın. En kolay yol `flutter run -d chrome` ile açıp tarayıcının geliştirici araçlarında mobil görünümü (ör. 390x844) seçmektir.

```markdown
| Katalog | Ürün Detayı | Sepet | Koyu tema + favoriler |
|---|---|---|---|
| ![](docs/screenshots/katalog.png) | ![](docs/screenshots/detay.png) | ![](docs/screenshots/sepet.png) | ![](docs/screenshots/koyu-favoriler.png) |
```

## Sürekli entegrasyon

Her push ve pull request'te GitHub Actions `flutter analyze` ve `flutter test` adımlarını çalıştırır (`.github/workflows/ci.yml`). README'nin başındaki rozet son çalıştırmanın sonucunu gösterir.

## Web sürümünü yayınlama (isteğe bağlı)

İnceleyenlerin Flutter kurmadan denemesi için web sürümü yayınlanabilir:

```bash
flutter build web --release --base-href /mini_katalog/
# build/web klasörünü GitHub Pages'e (gh-pages dalı) veya Netlify'a sürükleyip bırakın.
# Netlify'da kök adresten yayınlıyorsanız --base-href parametresine gerek yoktur.
```

## Görseller hakkında

Ürün görselleri, demo amaçlı [picsum.photos](https://picsum.photos) servisinden sabit `seed` değerleriyle alınır. Aynı seed her zaman aynı fotoğrafı döndürür, ancak fotoğraflar ürünle birebir ilişkili değildir. Gerçek ürün fotoğraflarına geçmek için `lib/data/product_data.dart` içindeki `imageUrl` alanlarını güncellemeniz yeterlidir.

## Lisans

[MIT](LICENSE)
