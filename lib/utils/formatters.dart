/// Fiyatı Türkçe biçimde yazar: 1299.9 -> "1.299,90 ₺".
///
/// `intl` paketi kullanılmadığı için binlik ayıracı elle eklenir.
String formatPrice(double value) {
  final fixed = value.abs().toStringAsFixed(2); // "1299.90"
  final parts = fixed.split('.');
  final integerPart = parts[0];

  final buffer = StringBuffer();
  for (var i = 0; i < integerPart.length; i++) {
    final remaining = integerPart.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write('.');
    buffer.write(integerPart[i]);
  }

  final sign = value < 0 ? '-' : '';
  return '$sign$buffer,${parts[1]} ₺';
}

/// Türkçe büyük/küçük harf kurallarına uygun küçük harfe çevirme.
///
/// Dart'ın [String.toLowerCase] metodu "I" harfini "i"ye, "İ" harfini ise
/// "i̇" (noktalı i + birleşik nokta) şekline çevirir. Bu yüzden aramada
/// "IŞIK" ile "ışık" eşleşmez. Bu fonksiyon önce Türkçe'ye özgü harfleri
/// dönüştürür.
String toTurkishLower(String text) {
  return text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
}

const String _turkishAlphabet = 'abcçdefgğhıijklmnoöprsştuüvwxyz';

/// İki metni Türk alfabesi sırasına göre karşılaştırır (büyük/küçük harf duyarsız).
///
/// [String.compareTo] karakter kodlarına bakar; bu yüzden "Çanta" kelimesini
/// "Zil"den sonraya, "Işık"ı ise "Hız"dan önceye koyar. Bu fonksiyon harfleri
/// Türk alfabesindeki sıralarına göre karşılaştırır.
int compareTurkish(String a, String b) {
  final x = toTurkishLower(a);
  final y = toTurkishLower(b);
  final length = x.length < y.length ? x.length : y.length;
  for (var i = 0; i < length; i++) {
    if (x[i] == y[i]) continue;
    final ix = _turkishAlphabet.indexOf(x[i]);
    final iy = _turkishAlphabet.indexOf(y[i]);
    // Alfabede olmayan karakterler (rakam, boşluk...) harflerden önce gelir.
    if (ix == -1 || iy == -1) return x[i].compareTo(y[i]);
    return ix.compareTo(iy);
  }
  return x.length.compareTo(y.length);
}
