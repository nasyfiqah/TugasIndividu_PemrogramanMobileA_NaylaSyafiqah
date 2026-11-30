/// 1. MODEL
/// Blueprint data kualitas udara yang diambil dari WAQI API.
class AirQuality {
  final int aqi;
  final String cityName;
  final String dominantPollutant;
  final String updatedAt;
  final double? pm25;
  final double? pm10;
  final double? temperature;
  final double? humidity;

  AirQuality({
    required this.aqi,
    required this.cityName,
    required this.dominantPollutant,
    required this.updatedAt,
    this.pm25,
    this.pm10,
    this.temperature,
    this.humidity,
  });

  /// 2. FACTORY METHOD
  /// Mengubah Map hasil jsonDecode menjadi objek AirQuality.
  ///
  /// Contoh JSON dari WAQI:
  /// {
  ///   "status": "ok",
  ///   "data": {
  ///     "aqi": 57,
  ///     "dominentpol": "pm25",
  ///     "city": { "name": "Jakarta" },
  ///     "iaqi": { "pm25": {"v": 57}, "t": {"v": 29}, "h": {"v": 78} },
  ///     "time": { "s": "2026-11-30 21:00:00" }
  ///   }
  /// }
  factory AirQuality.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data = json['data'];
    final Map<String, dynamic> iaqi = data['iaqi'] ?? {};

    // Membaca nilai polutan, misalnya iaqi['pm25']['v'].
    // Mengembalikan null jika stasiun tidak punya data tersebut.
    double? readValue(String key) {
      final item = iaqi[key];
      if (item is Map && item['v'] is num) {
        return (item['v'] as num).toDouble();
      }
      return null;
    }

    // Terkadang WAQI mengirim aqi berupa "-" jika data kosong.
    final aqiRaw = data['aqi'];
    final int aqiValue = aqiRaw is num
        ? aqiRaw.toInt()
        : int.tryParse('$aqiRaw') ?? -1;

    return AirQuality(
      aqi: aqiValue,
      cityName: data['city']?['name'] ?? '-',
      dominantPollutant: data['dominentpol'] ?? '-',
      updatedAt: data['time']?['s'] ?? '-',
      pm25: readValue('pm25'),
      pm10: readValue('pm10'),
      temperature: readValue('t'),
      humidity: readValue('h'),
    );
  }

  /// Kategori AQI (standar US EPA, dipakai oleh WAQI).
  String get category {
    if (aqi < 0) {
      return 'Data tidak tersedia';
    } else if (aqi <= 50) {
      return 'Baik';
    } else if (aqi <= 100) {
      return 'Sedang';
    } else if (aqi <= 150) {
      return 'Tidak Sehat bagi Kelompok Sensitif';
    } else if (aqi <= 200) {
      return 'Tidak Sehat';
    } else if (aqi <= 300) {
      return 'Sangat Tidak Sehat';
    } else {
      return 'Berbahaya';
    }
  }

  /// Saran singkat sesuai kategori.
  String get advice {
    if (aqi < 0) {
      return 'Stasiun belum mengirim data terbaru.';
    } else if (aqi <= 50) {
      return 'Udara bersih. Aman untuk beraktivitas di luar ruangan.';
    } else if (aqi <= 100) {
      return 'Cukup baik. Orang yang sangat sensitif sebaiknya mengurangi aktivitas berat di luar.';
    } else if (aqi <= 150) {
      return 'Anak-anak, lansia, dan penderita asma sebaiknya membatasi aktivitas di luar.';
    } else if (aqi <= 200) {
      return 'Semua orang sebaiknya mengurangi aktivitas di luar dan memakai masker.';
    } else if (aqi <= 300) {
      return 'Hindari aktivitas di luar ruangan. Tutup jendela.';
    } else {
      return 'Darurat kesehatan. Tetap di dalam ruangan.';
    }
  }
}
