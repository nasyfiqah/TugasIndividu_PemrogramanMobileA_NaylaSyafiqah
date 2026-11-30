import 'package:material_ui/material_ui.dart';

import '../models/air_quality_model.dart';

/// Warna resmi skala AQI.
Color aqiColor(int aqi) {
  if (aqi < 0) {
    return Colors.grey;
  } else if (aqi <= 50) {
    return const Color(0xFF009966);
  } else if (aqi <= 100) {
    return const Color(0xFFFFDE33);
  } else if (aqi <= 150) {
    return const Color(0xFFFF9933);
  } else if (aqi <= 200) {
    return const Color(0xFFCC0033);
  } else if (aqi <= 300) {
    return const Color(0xFF660099);
  } else {
    return const Color(0xFF7E0023);
  }
}

/// Teks gelap untuk background kuning/oranye, teks putih untuk lainnya.
Color textColorFor(int aqi) {
  return (aqi > 50 && aqi <= 150) ? Colors.black87 : Colors.white;
}

/// Tampilan saat data berhasil diambil (state SUCCESS).
class AqiCard extends StatelessWidget {
  final AirQuality data;

  const AqiCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final bg = aqiColor(data.aqi);
    final fg = textColorFor(data.aqi);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Kartu utama AQI
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  data.cityName,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: fg, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  data.aqi < 0 ? '-' : '${data.aqi}',
                  style: TextStyle(
                    color: fg,
                    fontSize: 72,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('AQI', style: TextStyle(color: fg)),
                const SizedBox(height: 8),
                Text(
                  data.category,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: fg,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  data.advice,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: fg),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Detail polutan & cuaca
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              _InfoTile(label: 'PM2.5', value: _format(data.pm25, '')),
              _InfoTile(label: 'PM10', value: _format(data.pm10, '')),
              _InfoTile(label: 'Suhu', value: _format(data.temperature, '°C')),
              _InfoTile(
                label: 'Kelembapan',
                value: _format(data.humidity, '%'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Polutan dominan: ${data.dominantPollutant.toUpperCase()}',
            textAlign: TextAlign.center,
          ),
          Text(
            'Diperbarui: ${data.updatedAt}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Sumber data: World Air Quality Index Project (waqi.info)',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _format(double? value, String unit) {
    if (value == null) return '-';
    return '${value.toStringAsFixed(0)}$unit';
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
