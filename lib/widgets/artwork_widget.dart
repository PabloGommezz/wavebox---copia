import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';

class ArtworkWidget extends StatelessWidget {
  final String? artworkPath;
  final double size;
  final double borderRadius;
  final String? title;
  final String? artist;
  final bool animate;

  const ArtworkWidget({
    super.key,
    this.artworkPath,
    required this.size,
    this.borderRadius = 12,
    this.title,
    this.artist,
    this.animate = false,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: artworkPath != null
          ? Image.file(
              File(artworkPath!),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _GenerativeArtwork(
                size: size,
                seed: title ?? '',
                animate: animate,
              ),
            )
          : _GenerativeArtwork(
              size: size,
              seed: title ?? '',
              animate: animate,
            ),
    );
  }
}

class _GenerativeArtwork extends StatefulWidget {
  final double size;
  final String seed;
  final bool animate;

  const _GenerativeArtwork({
    required this.size,
    required this.seed,
    this.animate = false,
  });

  @override
  State<_GenerativeArtwork> createState() => _GenerativeArtworkState();
}

class _GenerativeArtworkState extends State<_GenerativeArtwork>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(_GenerativeArtwork old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _WavePainter(seed: widget.seed, progress: _controller.value),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final String seed;
  final double progress;

  _WavePainter({required this.seed, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed.isEmpty ? 0 : seed.codeUnits.reduce((a, b) => a + b));
    final colors = _colorsFromSeed(rng);

    final bgPaint = Paint()
      ..shader = LinearGradient(
        colors: [colors[0], colors[1]],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    for (int i = 0; i < 3; i++) {
      _drawWave(canvas, size, colors[i + 2], i, progress);
    }

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [colors[2].withOpacity(0.25), Colors.transparent],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width / 2, size.height / 2),
        radius: size.width * 0.5,
      ));
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), size.width * 0.5, glowPaint);
  }

  void _drawWave(Canvas canvas, Size size, Color color, int layer, double progress) {
    final paint = Paint()
      ..color = color.withOpacity(0.15 + layer * 0.08)
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = size.height * (0.12 + layer * 0.06);
    final speed = (layer + 1) * 0.3;
    final yBase = size.height * (0.35 + layer * 0.15);

    for (double x = 0; x <= size.width; x += 2) {
      final y = yBase +
          sin((x / size.width * 2 * pi) + progress * 2 * pi * speed) * waveHeight +
          sin((x / size.width * 4 * pi) + progress * 2 * pi * speed * 0.7) *
              (waveHeight * 0.5);
      if (x == 0) path.moveTo(x, y); else path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  List<Color> _colorsFromSeed(Random rng) {
    final palettes = [
      [const Color(0xFF1A0533), const Color(0xFF0D1B4B), const Color(0xFF7B6EF6), const Color(0xFF00C9E8), const Color(0xFFE879F9)],
      [const Color(0xFF001A1A), const Color(0xFF0D2B1A), const Color(0xFF00C9E8), const Color(0xFF4ADE80), const Color(0xFF7B6EF6)],
      [const Color(0xFF1A0A00), const Color(0xFF2B1A00), const Color(0xFFFF6B35), const Color(0xFFFFB347), const Color(0xFFE879F9)],
      [const Color(0xFF00051A), const Color(0xFF0A0033), const Color(0xFF3B82F6), const Color(0xFF7B6EF6), const Color(0xFF00C9E8)],
      [const Color(0xFF1A001A), const Color(0xFF0D001A), const Color(0xFFE879F9), const Color(0xFF7B6EF6), const Color(0xFFFF6B6B)],
      [const Color(0xFF001A0D), const Color(0xFF00331A), const Color(0xFF4ADE80), const Color(0xFF00C9E8), const Color(0xFF7B6EF6)],
    ];
    return palettes[rng.nextInt(palettes.length)];
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.progress != progress || old.seed != seed;
}