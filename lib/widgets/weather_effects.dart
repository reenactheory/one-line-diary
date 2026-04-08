import 'dart:math';
import 'package:flutter/material.dart';

/// Animated weather particle effects overlay
class WeatherEffects extends StatefulWidget {
  final String weatherId;
  final Size size;

  const WeatherEffects({
    super.key,
    required this.weatherId,
    this.size = Size.infinite,
  });

  @override
  State<WeatherEffects> createState() => _WeatherEffectsState();
}

class _WeatherEffectsState extends State<WeatherEffects>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
    _particles = _generateParticles();
  }

  @override
  void didUpdateWidget(WeatherEffects oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.weatherId != widget.weatherId) {
      _particles = _generateParticles();
    }
  }

  List<_Particle> _generateParticles() {
    final type = _effectType(widget.weatherId);
    final count = _particleCount(type);
    return List.generate(count, (_) => _Particle.random(_random, type));
  }

  _EffectType _effectType(String id) {
    final lower = id.toLowerCase();
    switch (lower) {
      // Theme IDs
      case 'sunny':
      case 'w_clear':
      case 'clear': // API
        return _EffectType.sunRays;
      case 'partly_clear':
        return _EffectType.softLight;
      case 'rain':
      case 'w_rain':
      case 'heavy_rain':
        return _EffectType.rain;
      case 'drizzle':
      case 'w_drizzle':
      case 'shower':
        return _EffectType.drizzle;
      case 'snow':
      case 'w_snow':
      case 'heavy_snow':
      case 'blizzard':
        return _EffectType.snow;
      case 'wind':
      case 'strong_wind':
        return _EffectType.wind;
      case 'fog':
      case 'mist':
      case 'haze':
      case 'w_fog':
        return _EffectType.fog;
      case 'thunder':
      case 'w_storm':
      case 'thunderstorm': // API
        return _EffectType.lightning;
      case 'typhoon':
      case 'tornado': // API
        return _EffectType.wind;
      case 'yellow_dust':
      case 'dust': // API
      case 'sand': // API
        return _EffectType.dust;
      case 'hot':
        return _EffectType.heat;
      case 'cold':
        return _EffectType.snow;
      case 'cool':
        return _EffectType.leaves;
      case 'clouds': // API
      case 'mostly_cloudy':
      case 'cloudy':
      case 'very_cloudy':
        return _EffectType.fog;
      default:
        return _EffectType.none;
    }
  }

  int _particleCount(_EffectType type) {
    switch (type) {
      case _EffectType.rain:
        return 60;
      case _EffectType.drizzle:
        return 30;
      case _EffectType.snow:
        return 40;
      case _EffectType.sunRays:
        return 8;
      case _EffectType.softLight:
        return 5;
      case _EffectType.wind:
        return 20;
      case _EffectType.fog:
        return 6;
      case _EffectType.lightning:
        return 50;
      case _EffectType.dust:
        return 30;
      case _EffectType.heat:
        return 12;
      case _EffectType.leaves:
        return 10;
      case _EffectType.none:
        return 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_particles.isEmpty) return const SizedBox.shrink();

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          size: Size.infinite,
          painter: _WeatherPainter(
            particles: _particles,
            progress: _controller.value,
            type: _effectType(widget.weatherId),
          ),
        );
      },
    );
  }
}

enum _EffectType {
  rain, drizzle, snow, sunRays, softLight,
  wind, fog, lightning, dust, heat, leaves, none,
}

class _Particle {
  double x, y, speed, size, opacity, angle;

  _Particle({
    required this.x,
    required this.y,
    required this.speed,
    required this.size,
    required this.opacity,
    required this.angle,
  });

  factory _Particle.random(Random r, _EffectType type) {
    switch (type) {
      case _EffectType.rain:
      case _EffectType.drizzle:
        return _Particle(
          x: r.nextDouble(),
          y: r.nextDouble(),
          speed: 0.3 + r.nextDouble() * 0.7,
          size: type == _EffectType.rain ? 1.5 + r.nextDouble() * 1.5 : 1.0,
          opacity: 0.15 + r.nextDouble() * 0.2,
          angle: 0.05 + r.nextDouble() * 0.1,
        );
      case _EffectType.snow:
        return _Particle(
          x: r.nextDouble(),
          y: r.nextDouble(),
          speed: 0.05 + r.nextDouble() * 0.15,
          size: 2 + r.nextDouble() * 4,
          opacity: 0.3 + r.nextDouble() * 0.5,
          angle: r.nextDouble() * 2 * pi,
        );
      case _EffectType.sunRays:
        return _Particle(
          x: -0.1 + r.nextDouble() * 0.3,
          y: -0.1 + r.nextDouble() * 0.3,
          speed: 0.01 + r.nextDouble() * 0.02,
          size: 80 + r.nextDouble() * 200,
          opacity: 0.03 + r.nextDouble() * 0.06,
          angle: r.nextDouble() * pi,
        );
      case _EffectType.softLight:
        return _Particle(
          x: r.nextDouble() * 0.5,
          y: r.nextDouble() * 0.5,
          speed: 0.005 + r.nextDouble() * 0.01,
          size: 100 + r.nextDouble() * 150,
          opacity: 0.02 + r.nextDouble() * 0.04,
          angle: r.nextDouble() * pi,
        );
      case _EffectType.wind:
        return _Particle(
          x: r.nextDouble(),
          y: r.nextDouble(),
          speed: 0.2 + r.nextDouble() * 0.5,
          size: 1 + r.nextDouble() * 40,
          opacity: 0.05 + r.nextDouble() * 0.1,
          angle: -0.1 + r.nextDouble() * 0.2,
        );
      case _EffectType.fog:
        return _Particle(
          x: r.nextDouble(),
          y: 0.2 + r.nextDouble() * 0.6,
          speed: 0.01 + r.nextDouble() * 0.03,
          size: 150 + r.nextDouble() * 200,
          opacity: 0.04 + r.nextDouble() * 0.08,
          angle: r.nextDouble() * pi,
        );
      case _EffectType.lightning:
        return _Particle(
          x: r.nextDouble(),
          y: r.nextDouble(),
          speed: 0.3 + r.nextDouble() * 0.7,
          size: 1.0 + r.nextDouble() * 1.5,
          opacity: 0.15 + r.nextDouble() * 0.15,
          angle: 0.05 + r.nextDouble() * 0.1,
        );
      case _EffectType.dust:
        return _Particle(
          x: r.nextDouble(),
          y: r.nextDouble(),
          speed: 0.05 + r.nextDouble() * 0.15,
          size: 1.5 + r.nextDouble() * 3,
          opacity: 0.1 + r.nextDouble() * 0.2,
          angle: r.nextDouble() * pi * 2,
        );
      case _EffectType.heat:
        return _Particle(
          x: r.nextDouble(),
          y: 0.5 + r.nextDouble() * 0.5,
          speed: 0.02 + r.nextDouble() * 0.05,
          size: 2 + r.nextDouble() * 4,
          opacity: 0.06 + r.nextDouble() * 0.1,
          angle: r.nextDouble() * pi * 2,
        );
      case _EffectType.leaves:
        return _Particle(
          x: r.nextDouble(),
          y: r.nextDouble(),
          speed: 0.03 + r.nextDouble() * 0.08,
          size: 4 + r.nextDouble() * 6,
          opacity: 0.15 + r.nextDouble() * 0.25,
          angle: r.nextDouble() * pi * 2,
        );
      case _EffectType.none:
        return _Particle(x: 0, y: 0, speed: 0, size: 0, opacity: 0, angle: 0);
    }
  }
}

class _WeatherPainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final _EffectType type;

  _WeatherPainter({
    required this.particles,
    required this.progress,
    required this.type,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (type) {
      case _EffectType.rain:
      case _EffectType.drizzle:
        _paintRain(canvas, size);
        break;
      case _EffectType.snow:
        _paintSnow(canvas, size);
        break;
      case _EffectType.sunRays:
      case _EffectType.softLight:
        _paintSunRays(canvas, size);
        break;
      case _EffectType.wind:
        _paintWind(canvas, size);
        break;
      case _EffectType.fog:
        _paintFog(canvas, size);
        break;
      case _EffectType.lightning:
        _paintRain(canvas, size);
        _paintLightning(canvas, size);
        break;
      case _EffectType.dust:
        _paintDust(canvas, size);
        break;
      case _EffectType.heat:
        _paintHeat(canvas, size);
        break;
      case _EffectType.leaves:
        _paintLeaves(canvas, size);
        break;
      case _EffectType.none:
        break;
    }
  }

  void _paintRain(Canvas canvas, Size size) {
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final p in particles) {
      final t = (progress * p.speed * 8 + p.y) % 1.2 - 0.1;
      if (t < 0 || t > 1) continue;
      final x = (p.x + p.angle * t) % 1.0 * size.width;
      final y = t * size.height;
      paint.color = Colors.white.withValues(alpha: p.opacity);
      paint.strokeWidth = p.size * 0.5;
      canvas.drawLine(
        Offset(x, y),
        Offset(x - 2, y + 12 + p.size * 4),
        paint,
      );
    }
  }

  void _paintSnow(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final t = (progress * p.speed * 3 + p.y) % 1.2 - 0.1;
      if (t < 0 || t > 1) continue;
      final wobble = sin(progress * pi * 4 + p.angle) * 20;
      final x = p.x * size.width + wobble;
      final y = t * size.height;
      paint.color = Colors.white.withValues(alpha: p.opacity);
      canvas.drawCircle(Offset(x, y), p.size, paint);
    }
  }

  void _paintSunRays(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final pulse = 0.8 + sin(progress * pi * 2 + p.angle) * 0.2;
      final x = p.x * size.width;
      final y = p.y * size.height;
      paint.shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: p.opacity * pulse),
          Colors.yellow.withValues(alpha: p.opacity * pulse * 0.5),
          Colors.transparent,
        ],
        stops: const [0, 0.3, 1],
      ).createShader(Rect.fromCircle(
        center: Offset(x, y),
        radius: p.size * pulse,
      ));
      canvas.drawCircle(Offset(x, y), p.size * pulse, paint);
    }
  }

  void _paintWind(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final p in particles) {
      final t = (progress * p.speed * 4 + p.x) % 1.4 - 0.2;
      if (t < 0 || t > 1) continue;
      final x = t * size.width;
      final y = p.y * size.height + sin(t * pi * 2 + p.angle) * 8;
      paint.color = Colors.white.withValues(alpha: p.opacity * (1 - t));
      paint.strokeWidth = 0.8;
      canvas.drawLine(
        Offset(x, y),
        Offset(x + p.size, y + p.angle * 5),
        paint,
      );
    }
  }

  void _paintFog(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final drift = sin(progress * pi * 2 + p.angle) * 30;
      final x = p.x * size.width + drift;
      final y = p.y * size.height;
      final pulse = 0.8 + sin(progress * pi * 1.5 + p.angle) * 0.2;
      paint.shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: p.opacity * pulse),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(
        center: Offset(x, y),
        radius: p.size,
      ));
      canvas.drawCircle(Offset(x, y), p.size, paint);
    }
  }

  void _paintLightning(Canvas canvas, Size size) {
    // Occasional flash
    final flashPhase = (progress * 7) % 1.0;
    if (flashPhase < 0.03) {
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: 0.08);
      canvas.drawRect(Offset.zero & size, paint);
    }
  }

  void _paintDust(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final t = (progress * p.speed * 2 + p.x) % 1.0;
      final wobble = sin(progress * pi * 3 + p.angle) * 15;
      final x = t * size.width;
      final y = p.y * size.height + wobble;
      paint.color = const Color(0xFFD4B868).withValues(alpha: p.opacity);
      canvas.drawCircle(Offset(x, y), p.size, paint);
    }
  }

  void _paintHeat(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final t = (1 - (progress * p.speed * 2 + p.y) % 1.0);
      final wobble = sin(progress * pi * 6 + p.angle) * 10;
      final x = p.x * size.width + wobble;
      final y = t * size.height;
      paint.color = const Color(0xFFFF8A65).withValues(alpha: p.opacity * t);
      canvas.drawCircle(Offset(x, y), p.size * t, paint);
    }
  }

  void _paintLeaves(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in particles) {
      final t = (progress * p.speed * 2 + p.y) % 1.2 - 0.1;
      if (t < 0 || t > 1) continue;
      final wobble = sin(progress * pi * 3 + p.angle) * 30;
      final x = p.x * size.width + wobble;
      final y = t * size.height;
      final rot = progress * pi * 2 + p.angle;
      paint.color = const Color(0xFFA5D6A7).withValues(alpha: p.opacity);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rot);
      // Leaf shape
      final path = Path()
        ..moveTo(0, -p.size)
        ..quadraticBezierTo(p.size * 0.8, 0, 0, p.size)
        ..quadraticBezierTo(-p.size * 0.8, 0, 0, -p.size);
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _WeatherPainter old) => true;
}
