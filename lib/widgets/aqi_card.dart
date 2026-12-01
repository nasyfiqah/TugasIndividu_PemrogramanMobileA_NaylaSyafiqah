import 'package:material_ui/material_ui.dart';

import '../core/aqi_style.dart';
import '../models/air_quality_model.dart';
import 'aqi_gauge.dart';
import 'glass_card.dart';

const _ink = Color(0xFF14243B);
const _muted = Color(0xFF6B7A90);

/// Tampilan saat data berhasil diambil (state SUCCESS).
class AqiCard extends StatelessWidget {
  final AirQuality data;

  const AqiCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final tips = healthTipsFor(data.aqi);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Kartu utama: kota, meteran AQI, kategori, saran
        GlassCard(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: _ink, size: 20),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      data.cityName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              AqiGauge(aqi: data.aqi),
              _CategoryPill(aqi: data.aqi, label: data.category),
              const SizedBox(height: 12),
              Text(
                data.advice,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14.5, height: 1.45, color: _ink),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.schedule_rounded, size: 15, color: _muted),
                  const SizedBox(width: 4),
                  Text(
                    'Diperbarui ${data.updatedAt}',
                    style: const TextStyle(fontSize: 12.5, color: _muted),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 2. Rekomendasi kesehatan
        if (tips.isNotEmpty) ...[
          const SizedBox(height: 14),
          GlassCard(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SectionTitle('Rekomendasi untukmu'),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final tip in tips) Expanded(child: _TipTile(tip: tip)),
                  ],
                ),
              ],
            ),
          ),
        ],

        // 3. Detail polutan & cuaca
        const SizedBox(height: 14),
        GlassCard(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _SectionTitle('Detail udara'),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.4,
                children: [
                  _InfoTile(
                    icon: Icons.grain_rounded,
                    label: 'PM2.5',
                    value: _format(data.pm25),
                    // Nilai PM dari WAQI memakai skala AQI,
                    // jadi warnanya bisa memakai skala yang sama.
                    color: data.pm25 == null
                        ? null
                        : aqiColor(data.pm25!.round()),
                    dominant: data.dominantPollutant == 'pm25',
                  ),
                  _InfoTile(
                    icon: Icons.blur_on_rounded,
                    label: 'PM10',
                    value: _format(data.pm10),
                    color: data.pm10 == null
                        ? null
                        : aqiColor(data.pm10!.round()),
                    dominant: data.dominantPollutant == 'pm10',
                  ),
                  _InfoTile(
                    icon: Icons.thermostat_rounded,
                    label: 'Suhu',
                    value: _format(data.temperature, unit: '°C'),
                  ),
                  _InfoTile(
                    icon: Icons.water_drop_rounded,
                    label: 'Kelembapan',
                    value: _format(data.humidity, unit: '%'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.air_rounded, size: 18, color: _muted),
                  const SizedBox(width: 6),
                  const Text(
                    'Polutan dominan: ',
                    style: TextStyle(fontSize: 13.5, color: _muted),
                  ),
                  Text(
                    pollutantLabel(data.dominantPollutant),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: _ink,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),
        Text(
          'Sumber data: World Air Quality Index Project (waqi.info)',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: onSkyColor(data.aqi).withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }

  String _format(double? value, {String unit = ''}) {
    if (value == null) return '-';
    return '${value.toStringAsFixed(0)}$unit';
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: _ink,
      ),
    );
  }
}

/// Label kategori berwarna, contoh: [ Sedang ] dengan latar kuning.
class _CategoryPill extends StatelessWidget {
  final int aqi;
  final String label;

  const _CategoryPill({required this.aqi, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: aqiColor(aqi),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: textColorFor(aqi),
        ),
      ),
    );
  }
}

class _TipTile extends StatelessWidget {
  final HealthTip tip;

  const _TipTile({required this.tip});

  @override
  Widget build(BuildContext context) {
    final color = tip.safe ? const Color(0xFF009966) : const Color(0xFFD9364E);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(tip.icon, color: color, size: 24),
          ),
          const SizedBox(height: 8),
          Text(
            tip.text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, height: 1.3, color: _ink),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  /// Warna garis bawah sesuai skala AQI (null = tidak dipakai).
  final Color? color;
  final bool dominant;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
    this.dominant = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F5FA),
        borderRadius: BorderRadius.circular(18),
        border: dominant
            ? Border.all(color: _ink.withValues(alpha: 0.35), width: 1.5)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: _muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: _muted),
                ),
              ),
              if (dominant)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _ink,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'Dominan',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: _ink,
            ),
          ),
          if (color != null)
            Container(
              height: 5,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(99),
              ),
            )
          else
            const SizedBox(height: 5),
        ],
      ),
    );
  }
}
