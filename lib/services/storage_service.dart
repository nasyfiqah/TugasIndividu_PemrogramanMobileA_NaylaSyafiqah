import 'package:shared_preferences/shared_preferences.dart';

/// Local Storage dengan SharedPreferences.
/// Menyimpan "kota terakhir yang dicari" dan beberapa kota yang
/// pernah dicari (untuk tombol pintasan di bawah kolom pencarian).
class StorageService {
  static const String _keyLastCity = 'last_city';
  static const String _keyRecentCities = 'recent_cities';
  static const int _maxRecent = 5;

  Future<void> saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCity, city);
  }

  /// Mengembalikan null jika belum pernah mencari kota.
  Future<String?> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastCity);
  }

  /// Menambahkan [city] ke urutan paling depan riwayat (tanpa dobel),
  /// maksimal 5 kota. Mengembalikan daftar terbaru.
  Future<List<String>> addRecentCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    final list = [...?prefs.getStringList(_keyRecentCities)];
    list
      ..remove(city)
      ..insert(0, city);
    final trimmed = list.take(_maxRecent).toList();
    await prefs.setStringList(_keyRecentCities, trimmed);
    return trimmed;
  }

  Future<List<String>> getRecentCities() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_keyRecentCities) ?? [];
  }
}
