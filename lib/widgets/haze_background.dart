import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/aqi_style.dart';

/// Background "langit" yang warnanya mengikuti AQI, lengkap dengan
/// partikel kabut yang melayang. Makin buruk udaranya, makin banyak
/// dan makin pekat partikelnya.
class HazeBackground extends StatefulWidget {
  final int aqi;
  final Widget child;

  const HazeBackground({super.key, required this.aqi, required this.child});

  @override
  State<HazeBackground> createState() => _HazeBackgroundState();
}

class _HazeBackgroundState extends State<HazeBackground>
    with SingleTickerProviderStateMixin {
  // Satu putaran animasi = 40 detik, diulang terus.
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  )..repeat();

  // Posisi acak partikel dibuat sekali saja.
  static final List<_Particle> _particles = _makeParticles();

  static List<_Particle> _makeParticles() {
    final random = math.Random(42);
    return List.generate(80, (_) => _Particle.random(random));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AnimatedContainer membuat perubahan warna langit terlihat halus.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyGradient(widget.aqi),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _HazePainter(
                    animation: _controller,
                    particles: _particles,
                    level: aqiLevel(widget.aqi),
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _Particle {
  final double x; // posisi awal 0..1
  final double y;
  final double speed; // kecepatan geser ke kanan
  final double size; // 0..1, dikali ukuran sesuai level
  final double phase; // untuk gerak naik-turun

  const _Particle(this.x, this.y, this.speed, this.size, this.phase);

  factory _Particle.random(math.Random r) => _Particle(
        r.nextDouble(),
        r.nextDouble(),
        0.3 + r.nextDouble() * 0.9,
        r.nextDouble(),
        r.nextDouble() * math.pi * 2,
      );
}

class _HazePainter extends CustomPainter {
  final Animation<double> animation;
  final List<_Particle> particles;
  final int level;

  _HazePainter({
    required this.animation,
    required this.particles,
    required this.level,
  }) : super(repaint: animation); // gambar ulang setiap frame animasi

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final clean = level <= 1;

    // Udara bersih: sedikit titik putih berkilau.
    // Udara kotor: banyak gumpalan kabut kecokelatan yang buram.
    final count = level < 0 ? 12 : 14 + level * 13;
    final maxRadius = clean ? 4.0 : 8.0 + level * 5;
    final color = clean
        ? Colors.white.withValues(alpha: 0.6)
        : const Color(0xFF6E5E66).withValues(alpha: 0.05 + level * 0.02);

    final paint = Paint()..color = color;
    if (!clean) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, 4.0 + level * 2);
    }

    for (var i = 0; i < count && i < particles.length; i++) {
      final p = particles[i];
      final dx = ((p.x + t * p.speed) % 1.0) * size.width;
      final dy = (p.y + math.sin(t * math.pi * 2 * 3 + p.phase) * 0.015) *
          size.height;
      canvas.drawCircle(Offset(dx, dy), 1.5 + p.size * maxRadius, paint);
    }
  }

  @override
  bool shouldRepaint(_HazePainter old) => old.level != level;
}
