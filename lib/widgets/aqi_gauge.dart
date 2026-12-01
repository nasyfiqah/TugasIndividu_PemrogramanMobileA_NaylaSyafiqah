import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/aqi_style.dart';

/// Meteran setengah lingkaran berisi 6 warna skala AQI.
/// Penanda bergerak dari 0 ke nilai AQI, angka di tengah ikut naik.
class AqiGauge extends StatelessWidget {
  final int aqi;

  const AqiGauge({super.key, required this.aqi});

  @override
  Widget build(BuildContext context) {
    final hasData = aqi >= 0;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: hasData ? aqi.toDouble() : 0),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return AspectRatio(
          aspectRatio: 1.25,
          child: CustomPaint(
            painter: _GaugePainter(
              fraction: gaugeFraction(value),
              showMarker: hasData,
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 34),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(aqiFaceIcon(aqi), size: 34, color: aqiColor(aqi)),
                  Text(
                    hasData ? value.round().toString() : '-',
                    style: const TextStyle(
                      fontSize: 64,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF14243B),
                    ),
                  ),
                  const Text(
                    'US AQI',
                    style: TextStyle(
                      fontSize: 13,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7A90),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Mengubah nilai AQI menjadi posisi 0..1 di meteran.
/// Setiap tingkat mendapat ruang yang sama besar (1/6 lingkaran),
/// jadi AQI 75 berada di tengah warna kuning.
double gaugeFraction(double aqi) {
  for (var i = 0; i < aqiScaleColors.length; i++) {
    final low = aqiScaleBounds[i];
    final high = aqiScaleBounds[i + 1];
    if (aqi <= high) {
      final inside = ((aqi - low) / (high - low)).clamp(0.0, 1.0);
      return (i + inside) / aqiScaleColors.length;
    }
  }
  return 1;
}

class _GaugePainter extends CustomPainter {
  final double fraction;
  final bool showMarker;

  _GaugePainter({required this.fraction, required this.showMarker});

  // Busur 240°, dimulai dari kiri bawah (150°) searah jarum jam.
  static const double _start = 150 * math.pi / 180;
  static const double _sweep = 240 * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 16.0;
    final radius = math.min(size.width / 2, size.height / 1.7) - stroke;
    final center = Offset(size.width / 2, radius + stroke + 6);
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Enam potong warna dengan celah kecil di antaranya.
    const gap = 0.035;
    final segment = _sweep / aqiScaleColors.length;
    for (var i = 0; i < aqiScaleColors.length; i++) {
      final paint = Paint()
        ..color = aqiScaleColors[i]
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        rect,
        _start + segment * i + gap / 2,
        segment - gap,
        false,
        paint,
      );
    }

    if (!showMarker) return;

    // Penanda bulat di posisi AQI saat ini.
    final angle = _start + _sweep * fraction;
    final pos = center + Offset(math.cos(angle), math.sin(angle)) * radius;
    canvas.drawCircle(
      pos,
      stroke * 0.95,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(pos, stroke * 0.85, Paint()..color = Colors.white);
    canvas.drawCircle(
      pos,
      stroke * 0.45,
      Paint()..color = const Color(0xFF14243B),
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) =>
      old.fraction != fraction || old.showMarker != showMarker;
}
