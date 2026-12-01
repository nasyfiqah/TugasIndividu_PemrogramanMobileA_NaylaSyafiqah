import 'package:material_ui/material_ui.dart';

/// Semua aturan TAMPILAN yang bergantung pada nilai AQI ada di file ini:
/// warna resmi skala AQI, warna langit (background), ikon wajah,
/// dan rekomendasi kesehatan.

/// Tingkat AQI (standar US EPA, dipakai WAQI).
/// 0 = Baik, 1 = Sedang, 2 = Tidak Sehat bagi Kelompok Sensitif,
/// 3 = Tidak Sehat, 4 = Sangat Tidak Sehat, 5 = Berbahaya, -1 = tidak ada data.
int aqiLevel(int aqi) {
  if (aqi < 0) return -1;
  if (aqi <= 50) return 0;
  if (aqi <= 100) return 1;
  if (aqi <= 150) return 2;
  if (aqi <= 200) return 3;
  if (aqi <= 300) return 4;
  return 5;
}

/// Warna resmi skala AQI, urut dari Baik sampai Berbahaya.
const List<Color> aqiScaleColors = [
  Color(0xFF009966),
  Color(0xFFFFDE33),
  Color(0xFFFF9933),
  Color(0xFFCC0033),
  Color(0xFF660099),
  Color(0xFF7E0023),
];

/// Batas angka tiap tingkat, dipakai meteran AQI.
const List<int> aqiScaleBounds = [0, 50, 100, 150, 200, 300, 500];

Color aqiColor(int aqi) {
  final level = aqiLevel(aqi);
  return level < 0 ? Colors.grey : aqiScaleColors[level];
}

/// Teks gelap untuk background kuning/oranye, teks putih untuk lainnya.
Color textColorFor(int aqi) {
  return (aqi > 50 && aqi <= 150) ? Colors.black87 : Colors.white;
}

/// Warna langit (gradasi background) versi pastel, mengikuti AQI:
/// mint saat udara bersih, lalu kuning mentega, peach, merah muda,
/// lavender, dan mauve saat udara makin buruk.
List<Color> skyGradient(int aqi) {
  return switch (aqiLevel(aqi)) {
    0 => const [Color(0xFFD8F5E8), Color(0xFFCDE7FA)],
    1 => const [Color(0xFFFFF3C4), Color(0xFFD6EAF8)],
    2 => const [Color(0xFFFFE0C2), Color(0xFFE3D9F5)],
    3 => const [Color(0xFFFFD3D3), Color(0xFFE6D3EE)],
    4 => const [Color(0xFFE3D7F7), Color(0xFFCDBFE6)],
    5 => const [Color(0xFFEBCFCF), Color(0xFFCBB8C6)],
    _ => const [Color(0xFFE6EEF5), Color(0xFFD3DEEA)],
  };
}

/// Teks di atas langit. Semua warna langit pastel (terang),
/// jadi teks selalu biru tua agar mudah dibaca.
Color onSkyColor(int aqi) => const Color(0xFF14243B);

IconData aqiFaceIcon(int aqi) {
  return switch (aqiLevel(aqi)) {
    0 => Icons.sentiment_very_satisfied_rounded,
    1 => Icons.sentiment_satisfied_rounded,
    2 => Icons.sentiment_neutral_rounded,
    3 => Icons.sentiment_dissatisfied_rounded,
    4 => Icons.sentiment_very_dissatisfied_rounded,
    5 => Icons.masks_rounded,
    _ => Icons.help_outline_rounded,
  };
}

/// Satu rekomendasi kesehatan, contoh: ikon masker + "Pakai masker".
class HealthTip {
  final IconData icon;
  final String text;

  /// true = kabar baik (hijau), false = perlu waspada (merah).
  final bool safe;

  const HealthTip(this.icon, this.text, {required this.safe});
}

List<HealthTip> healthTipsFor(int aqi) {
  final level = aqiLevel(aqi);
  if (level < 0) return const [];

  return [
    HealthTip(
      Icons.directions_run_rounded,
      switch (level) {
        0 => 'Bebas olahraga di luar',
        1 => 'Olahraga di luar masih aman',
        2 => 'Kurangi olahraga berat',
        _ => 'Olahraga di dalam saja',
      },
      safe: level <= 1,
    ),
    HealthTip(
      Icons.masks_rounded,
      switch (level) {
        0 || 1 => 'Masker tidak diperlukan',
        2 => 'Masker untuk yang sensitif',
        _ => 'Pakai masker saat keluar',
      },
      safe: level <= 1,
    ),
    HealthTip(
      Icons.window_rounded,
      switch (level) {
        0 => 'Buka jendela, hirup udara segar',
        1 || 2 => 'Buka jendela secukupnya',
        _ => 'Tutup jendela rumah',
      },
      safe: level <= 2,
    ),
  ];
}

/// Nama polutan yang mudah dibaca, contoh: "pm25" → "PM2.5".
String pollutantLabel(String code) {
  return switch (code.toLowerCase()) {
    'pm25' => 'PM2.5',
    'pm10' => 'PM10',
    'o3' => 'Ozon (O₃)',
    'no2' => 'NO₂',
    'so2' => 'SO₂',
    'co' => 'CO',
    '-' || '' => '-',
    _ => code.toUpperCase(),
  };
}
