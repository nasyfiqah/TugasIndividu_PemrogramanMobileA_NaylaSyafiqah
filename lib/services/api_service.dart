import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/air_quality_model.dart';

/// 3. API METHOD
/// Bertugas mengirim request ke WAQI dan mengubah response menjadi Model.
class ApiService {
  // Token diambil dari --dart-define agar tidak ikut ter-upload ke GitHub.
  // Jika tidak diisi, memakai token 'demo' (hanya bisa untuk kota shanghai).
  static const String _token = String.fromEnvironment(
    'WAQI_TOKEN',
    defaultValue: 'demo',
  );

  static const String _baseUrl = 'https://api.waqi.info/feed';

  Future<AirQuality> fetchAirQuality(String city) async {
    final url = Uri.parse(
      '$_baseUrl/${Uri.encodeComponent(city)}/?token=$_token',
    );

    try {
      // 1. http.get()  2. await
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        // 3. response.body  4. jsonDecode()
        final Map<String, dynamic> body = jsonDecode(response.body);

        // WAQI tetap mengirim kode 200 walaupun kota tidak ditemukan,
        // jadi kita cek juga field "status".
        if (body['status'] == 'ok') {
          // 5. fromJson()  6. Model Object
          return AirQuality.fromJson(body);
        } else {
          throw Exception(_translateError('${body['data']}'));
        }
      } else {
        throw Exception('Gagal memuat data (kode ${response.statusCode})');
      }
    } on http.ClientException {
      throw Exception('Tidak ada koneksi internet');
    } on TimeoutException {
      throw Exception('Server terlalu lama merespons, coba lagi');
    }
  }

  /// Menerjemahkan pesan error dari WAQI agar mudah dipahami.
  String _translateError(String message) {
    if (message.contains('Unknown station')) {
      return 'Kota tidak ditemukan. Coba nama kota lain (contoh: jakarta)';
    } else if (message.contains('Invalid key')) {
      return 'Token API tidak valid';
    } else if (message.contains('Over quota')) {
      return 'Batas request API habis, coba beberapa saat lagi';
    } else {
      return 'Gagal memuat data: $message';
    }
  }
}
