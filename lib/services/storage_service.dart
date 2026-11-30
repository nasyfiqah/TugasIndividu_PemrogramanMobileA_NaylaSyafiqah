import 'package:shared_preferences/shared_preferences.dart';

/// Local Storage dengan SharedPreferences.
/// Menyimpan "kota terakhir yang dicari" dalam bentuk key-value.
class StorageService {
  static const String _keyLastCity = 'last_city';

  Future<void> saveLastCity(String city) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastCity, city);
  }

  /// Mengembalikan null jika belum pernah mencari kota.
  Future<String?> getLastCity() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastCity);
  }
}
