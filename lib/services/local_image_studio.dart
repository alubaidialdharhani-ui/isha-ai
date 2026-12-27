import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

class LocalImageStudio {
  static const List<String> styles = [
    'سايبربانك نيون',
    'فضاء ومجرات',
    'خيال مستقبلي',
    'أنمي مضيء',
    'ثلاثي الأبعاد',
    'فن كريستالي',
  ];

  static const List<String> aspectRatios = ['1:1', '16:9', '9:16'];

  static ui.Size dimensionsFor(String aspectRatio) {
    switch (aspectRatio) {
      case '16:9':
        return const ui.Size(1024, 576);
      case '9:16':
        return const ui.Size(576, 1024);
      default:
        return const ui.Size(768, 768);
    }
  }

  static Future<Uint8List> generateArtwork({
    required String prompt,
    required String style,
    required String aspectRatio,
    int? seed,
  }) async {
    final size = dimensionsFor(aspectRatio);
    final effectiveSeed = seed ?? _hashString('$prompt|$style|$aspectRatio');
    final rng = math.Random(effectiveSeed);

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, Offset.zero & size);
    final w = size.width;
    final h = size.height;

    final palette = _pickPalette(prompt, style, rng);
    final scene = _detectScene(prompt, style);

    // Deep atmospheric background
    final bgPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w, h),
        [palette.bgTop, palette.bgMid, palette.bgBottom],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Soft nebula clouds
    for (int i = 0; i < 6; i++) {
      final center = Offset(
        w * (0.1 + rng.nextDouble() * 0.8),
        h * (0.08 + rng.nextDouble() * 0.72),
      );
      final radius = math.min(w, h) * (0.22 + rng.nextDouble() * 0.34);
      final c = i.isEven ? palette.primary : palette.secondary;
      final paint = Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          [
            c.withValues(alpha: 0.28),
            palette.accent.withValues(alpha: 0.10),
            Colors.transparent,
          ],
          const [0.0, 0.45, 1.0],
        );
      canvas.drawCircle(center, radius, paint);
    }

    // Starfield
    final starCount = 140 + rng.nextInt(120);
    for (int i = 0; i < starCount; i++) {
      final sx = rng.nextDouble() * w;
      final sy = rng.nextDouble() * h * (scene == _SceneKind.galaxy ? 1.0 : 0.78);
      final sr = 0.7 + rng.nextDouble() * 2.1;
      final alpha = 0.25 + rng.nextDouble() * 0.72;
      final starColor = i % 5 == 0
          ? palette.primary
          : (i % 7 == 0 ? palette.accent : Colors.white);
      canvas.drawCircle(
        Offset(sx, sy),
        sr,
        Paint()..color = starColor.withValues(alpha: alpha),
      );
    }

    // Scene centerpiece
    switch (scene) {
      case _SceneKind.city:
        _paintCyberCity(canvas, w, h, palette, rng);
      case _SceneKind.galaxy:
        _paintCosmicGalaxy(canvas, w, h, palette, rng);
      case _SceneKind.aurora:
        _paintAuroraMountains(canvas, w, h, palette, rng);
      case _SceneKind.crystal:
        _paintCrystalWorld(canvas, w, h, palette, rng);
      case _SceneKind.ocean:
        _paintNeonOcean(canvas, w, h, palette, rng);
      case _SceneKind.orb:
        _paintFuturisticOrb(canvas, w, h, palette, rng);
    }

    // Subtle filmic light arcs and bokeh particles
    for (int i = 0; i < 24; i++) {
      final bx = rng.nextDouble() * w;
      final by = rng.nextDouble() * h;
      final br = 4.0 + rng.nextDouble() * 14.0;
      final col = i.isEven ? palette.primary : palette.accent;
      canvas.drawCircle(
        Offset(bx, by),
        br,
        Paint()
          ..color = col.withValues(alpha: 0.08 + rng.nextDouble() * 0.12)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }

    // Subtle rounded inner neon vignette frame
    final frameRect = Rect.fromLTWH(10, 10, w - 20, h - 20);
    canvas.drawRRect(
      RRect.fromRectAndRadius(frameRect, const Radius.circular(28)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(w, h),
          [
            palette.primary.withValues(alpha: 0.45),
            palette.secondary.withValues(alpha: 0.20),
            palette.accent.withValues(alpha: 0.45),
          ],
        ),
    );

    // Minimalist glowing "إيشا" corner signature
    final sigPainter = TextPainter(
      text: TextSpan(
        text: 'إيشا AI',
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.72),
          fontSize: math.min(w, h) * 0.032,
          fontWeight: FontWeight.w700,
          shadows: [
            Shadow(color: palette.primary.withValues(alpha: 0.9), blurRadius: 10),
          ],
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    sigPainter.paint(canvas, Offset(28, h - sigPainter.height - 24));

    final picture = recorder.endRecording();
    final image = await picture.toImage(w.toInt(), h.toInt());
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  static void _paintCyberCity(
    Canvas canvas,
    double w,
    double h,
    _ArtPalette p,
    math.Random rng,
  ) {
    // Glowing moon/sun disc
    final sunCenter = Offset(w * (0.35 + rng.nextDouble() * 0.3), h * 0.32);
    final sunR = math.min(w, h) * 0.16;
    canvas.drawCircle(
      sunCenter,
      sunR * 1.4,
      Paint()
        ..shader = ui.Gradient.radial(
          sunCenter,
          sunR * 1.4,
          [p.primary.withValues(alpha: 0.45), Colors.transparent],
        ),
    );
    canvas.drawCircle(
      sunCenter,
      sunR,
      Paint()
        ..shader = ui.Gradient.linear(
          sunCenter - Offset(0, sunR),
          sunCenter + Offset(0, sunR),
          [Colors.white, p.primary, p.secondary],
        ),
    );

    // Perspective neon grid ground
    final horizonY = h * 0.72;
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, w, h - horizonY),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, horizonY),
          Offset(0, h),
          [p.secondary.withValues(alpha: 0.38), p.bgBottom],
        ),
    );

    final gridPaint = Paint()
      ..color = p.primary.withValues(alpha: 0.35)
      ..strokeWidth = 1.4;
    for (int i = -10; i <= 10; i++) {
      final topX = w / 2 + i * (w * 0.04);
      final botX = w / 2 + i * (w * 0.18);
      canvas.drawLine(Offset(topX, horizonY), Offset(botX, h), gridPaint);
    }
    for (int i = 0; i < 8; i++) {
      final t = i / 7.0;
      final gy = horizonY + math.pow(t, 1.9) * (h - horizonY);
      canvas.drawLine(Offset(0, gy), Offset(w, gy), gridPaint);
    }

    // Back skyline
    _drawSkylineLayer(canvas, w, horizonY, p, rng, 18, 0.20, 0.42, const Color(0xFF0A0E24));
    // Front skyline with glowing windows
    _drawSkylineLayer(canvas, w, horizonY + 8, p, rng, 12, 0.12, 0.34, const Color(0xFF050814), glow: true);

    // Glowing horizon laser line
    canvas.drawLine(
      Offset(0, horizonY),
      Offset(w, horizonY),
      Paint()
        ..color = p.primary.withValues(alpha: 0.85)
        ..strokeWidth = 3
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  static void _drawSkylineLayer(
    Canvas canvas,
    double w,
    double baseY,
    _ArtPalette p,
    math.Random rng,
    int count,
    double minH,
    double maxH,
    Color fill, {
    bool glow = false,
  }) {
    final step = w / count;
    for (int i = 0; i < count; i++) {
      final bw = step * (0.72 + rng.nextDouble() * 0.45);
      final bh = baseY * (minH + rng.nextDouble() * (maxH - minH));
      final bx = i * step - rng.nextDouble() * step * 0.12;
      final rect = Rect.fromLTWH(bx, baseY - bh, bw, bh + 12);
      final rr = RRect.fromRectAndCorners(
        rect,
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(rr, Paint()..color = fill);
      if (glow) {
        canvas.drawRRect(
          rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = (i.isEven ? p.primary : p.accent).withValues(alpha: 0.65),
        );
        // Neon windows
        final rows = (bh / 18).floor();
        final cols = math.max(2, (bw / 14).floor());
        for (int r = 1; r < rows - 1; r++) {
          for (int c = 0; c < cols; c++) {
            if (rng.nextDouble() > 0.42) continue;
            final wx = bx + 6 + c * ((bw - 12) / cols);
            final wy = baseY - bh + r * 16;
            final wc = rng.nextDouble() > 0.35 ? p.primary : p.accent;
            canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromLTWH(wx, wy, 5, 8), const Radius.circular(1.5)),
              Paint()..color = wc.withValues(alpha: 0.55 + rng.nextDouble() * 0.4),
            );
          }
        }
      }
    }
  }

  static void _paintCosmicGalaxy(
    Canvas canvas,
    double w,
    double h,
    _ArtPalette p,
    math.Random rng,
  ) {
    final center = Offset(w * 0.5, h * 0.5);
    final maxR = math.min(w, h) * 0.43;

    // Swirling spiral arms
    for (int arm = 0; arm < 4; arm++) {
      final path = Path();
      final baseAngle = arm * (math.pi / 2);
      for (int step = 0; step <= 85; step++) {
        final t = step / 85.0;
        final radius = t * maxR;
        final angle = baseAngle + t * 3.8;
        final x = center.dx + math.cos(angle) * radius;
        final y = center.dy + math.sin(angle) * radius * 0.72;
        if (step == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round
          ..color = (arm.isEven ? p.primary : p.accent).withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..color = Colors.white.withValues(alpha: 0.55),
      );
    }

    // Glowing planet rings
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.32);
    for (int i = 0; i < 3; i++) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: maxR * (1.2 + i * 0.28), height: maxR * (0.28 + i * 0.08)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2 + i
          ..color = (i == 1 ? p.accent : p.primary).withValues(alpha: 0.5 - i * 0.1),
      );
    }
    canvas.restore();

    // Bright galactic core
    canvas.drawCircle(
      center,
      maxR * 0.32,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          maxR * 0.32,
          [Colors.white, p.primary.withValues(alpha: 0.8), p.secondary.withValues(alpha: 0.1), Colors.transparent],
          const [0.0, 0.28, 0.65, 1.0],
        ),
    );
  }

  static void _paintAuroraMountains(
    Canvas canvas,
    double w,
    double h,
    _ArtPalette p,
    math.Random rng,
  ) {
    // Aurora ribbons
    for (int i = 0; i < 4; i++) {
      final path = Path();
      final baseY = h * (0.22 + i * 0.08);
      path.moveTo(0, baseY);
      for (double x = 0; x <= w; x += w / 16) {
        final wave = math.sin((x / w) * math.pi * 2.5 + i * 1.1) * h * 0.07;
        path.lineTo(x, baseY + wave);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 42 - i * 6
          ..color = (i.isEven ? p.primary : p.accent).withValues(alpha: 0.24)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
      );
    }

    // Glowing moon
    final moonPos = Offset(w * 0.72, h * 0.25);
    final moonR = math.min(w, h) * 0.10;
    canvas.drawCircle(
      moonPos,
      moonR * 1.8,
      Paint()
        ..shader = ui.Gradient.radial(
          moonPos,
          moonR * 1.8,
          [p.primary.withValues(alpha: 0.4), Colors.transparent],
        ),
    );
    canvas.drawCircle(
      moonPos,
      moonR,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );

    // Layered mountains
    for (int layer = 0; layer < 3; layer++) {
      final path = Path()..moveTo(0, h);
      final baseY = h * (0.58 + layer * 0.11);
      final segments = 7;
      for (int s = 0; s <= segments; s++) {
        final x = (s / segments) * w;
        final peak = baseY - (rng.nextDouble() * h * (0.18 - layer * 0.03));
        path.lineTo(x, peak);
      }
      path.lineTo(w, h);
      path.close();

      final color = Color.lerp(p.secondary, const Color(0xFF040712), 0.55 + layer * 0.16)!;
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = (layer == 0 ? p.primary : p.accent).withValues(alpha: 0.55 - layer * 0.12),
      );
    }
  }

  static void _paintCrystalWorld(
    Canvas canvas,
    double w,
    double h,
    _ArtPalette p,
    math.Random rng,
  ) {
    final center = Offset(w * 0.5, h * 0.5);
    final r = math.min(w, h) * 0.30;

    // Sacred geometry neon rings
    for (int i = 0; i < 4; i++) {
      final sides = 6;
      final rad = r * (0.65 + i * 0.28);
      final rot = i * 0.25;
      final poly = Path();
      for (int k = 0; k < sides; k++) {
        final a = rot + k * (2 * math.pi / sides);
        final pt = Offset(center.dx + math.cos(a) * rad, center.dy + math.sin(a) * rad);
        if (k == 0) {
          poly.moveTo(pt.dx, pt.dy);
        } else {
          poly.lineTo(pt.dx, pt.dy);
        }
      }
      poly.close();
      canvas.drawPath(
        poly,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = i == 1 ? 4.0 : 2.0
          ..color = (i.isEven ? p.primary : p.accent).withValues(alpha: 0.68)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
    }

    // Floating crystalline prism shards
    for (int i = 0; i < 10; i++) {
      final a = rng.nextDouble() * math.pi * 2;
      final dist = r * (0.2 + rng.nextDouble() * 0.9);
      final px = center.dx + math.cos(a) * dist;
      final py = center.dy + math.sin(a) * dist;
      final sh = 24 + rng.nextDouble() * 44;
      final path = Path()
        ..moveTo(px, py - sh)
        ..lineTo(px + sh * 0.42, py)
        ..lineTo(px, py + sh * 0.85)
        ..lineTo(px - sh * 0.42, py)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(px - sh, py - sh),
            Offset(px + sh, py + sh),
            [p.primary.withValues(alpha: 0.48), p.secondary.withValues(alpha: 0.22)],
          ),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Colors.white.withValues(alpha: 0.62),
      );
    }
  }

  static void _paintNeonOcean(
    Canvas canvas,
    double w,
    double h,
    _ArtPalette p,
    math.Random rng,
  ) {
    final horizonY = h * 0.54;
    final sunCenter = Offset(w * 0.5, horizonY - h * 0.04);
    final sunR = math.min(w, h) * 0.19;

    canvas.drawCircle(
      sunCenter,
      sunR * 1.6,
      Paint()
        ..shader = ui.Gradient.radial(
          sunCenter,
          sunR * 1.6,
          [p.primary.withValues(alpha: 0.45), Colors.transparent],
        ),
    );
    canvas.drawCircle(
      sunCenter,
      sunR,
      Paint()
        ..shader = ui.Gradient.linear(
          sunCenter - Offset(0, sunR),
          sunCenter + Offset(0, sunR),
          [Colors.white, p.primary, p.accent],
        ),
    );

    // Water gradient
    canvas.drawRect(
      Rect.fromLTWH(0, horizonY, w, h - horizonY),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, horizonY),
          Offset(0, h),
          [p.secondary.withValues(alpha: 0.48), p.bgBottom],
        ),
    );

    // Shimmering reflections
    for (int i = 0; i < 28; i++) {
      final t = i / 27.0;
      final ry = horizonY + 8 + t * (h - horizonY - 12);
      final rw = sunR * (1.5 - t * 0.3) * (0.45 + rng.nextDouble() * 0.65);
      final rx = w * 0.5 - rw / 2 + (rng.nextDouble() - 0.5) * 40;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(rx, ry, rw, 3.2 + t * 2.5), const Radius.circular(4)),
        Paint()..color = (i.isEven ? p.primary : p.accent).withValues(alpha: 0.55 - t * 0.25),
      );
    }
  }

  static void _paintFuturisticOrb(
    Canvas canvas,
    double w,
    double h,
    _ArtPalette p,
    math.Random rng,
  ) {
    final center = Offset(w * 0.5, h * 0.5);
    final r = math.min(w, h) * 0.29;

    // Outer ambient bloom
    canvas.drawCircle(
      center,
      r * 1.9,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          r * 1.9,
          [p.primary.withValues(alpha: 0.35), p.secondary.withValues(alpha: 0.16), Colors.transparent],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Orbital energy ribbons
    for (int i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * 1.04 + 0.35);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2.5, height: r * 0.92),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.0
          ..color = (i.isEven ? p.primary : p.accent).withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 2.5, height: r * 0.92),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = Colors.white.withValues(alpha: 0.8),
      );
      canvas.restore();
    }

    // Glass orb body
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = ui.Gradient.radial(
          center - Offset(r * 0.28, r * 0.28),
          r * 1.25,
          [
            Colors.white.withValues(alpha: 0.5),
            p.primary.withValues(alpha: 0.42),
            p.secondary.withValues(alpha: 0.55),
            p.bgBottom.withValues(alpha: 0.85),
          ],
          const [0.0, 0.28, 0.72, 1.0],
        ),
    );

    // Glowing 4-point star spark
    final star = Path();
    final sr = r * 0.78;
    final inner = r * 0.16;
    star.moveTo(center.dx, center.dy - sr);
    star.quadraticBezierTo(center.dx + inner, center.dy - inner, center.dx + sr, center.dy);
    star.quadraticBezierTo(center.dx + inner, center.dy + inner, center.dx, center.dy + sr);
    star.quadraticBezierTo(center.dx - inner, center.dy + inner, center.dx - sr, center.dy);
    star.quadraticBezierTo(center.dx - inner, center.dy - inner, center.dx, center.dy - sr);
    star.close();

    canvas.drawPath(
      star,
      Paint()
        ..color = p.primary.withValues(alpha: 0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawPath(
      star,
      Paint()
        ..shader = ui.Gradient.linear(
          center - Offset(sr, sr),
          center + Offset(sr, sr),
          [Colors.white, p.primary, p.accent],
        ),
    );
  }

  static _SceneKind _detectScene(String prompt, String style) {
    final text = '$prompt $style'.toLowerCase();
    if (text.contains('مدين') || text.contains('سايبر') || text.contains('city') || text.contains('cyber') || text.contains('شارع') || text.contains('مستقبلية')) {
      return _SceneKind.city;
    }
    if (text.contains('فضاء') || text.contains('مجر') || text.contains('كوكب') || text.contains('نجوم') || text.contains('galaxy') || text.contains('space')) {
      return _SceneKind.galaxy;
    }
    if (text.contains('جبل') || text.contains('جبال') || text.contains('شفق') || text.contains('صحراء') || text.contains('طبيع') || text.contains('aurora') || text.contains('mountain')) {
      return _SceneKind.aurora;
    }
    if (text.contains('كريستال') || text.contains('هندس') || text.contains('الماس') || text.contains('crystal')) {
      return _SceneKind.crystal;
    }
    if (text.contains('بحر') || text.contains('محيط') || text.contains('غروب') || text.contains('شاطئ') || text.contains('ocean') || text.contains('sea')) {
      return _SceneKind.ocean;
    }
    return _SceneKind.orb;
  }

  static _ArtPalette _pickPalette(String prompt, String style, math.Random rng) {
    final text = '$prompt $style'.toLowerCase();
    if (text.contains('أخضر') || text.contains('زمرد') || text.contains('غاب') || text.contains('شفق')) {
      return const _ArtPalette(
        bgTop: Color(0xFF030F12),
        bgMid: Color(0xFF07232A),
        bgBottom: Color(0xFF02090B),
        primary: Color(0xFF00FFA3),
        secondary: Color(0xFF00B8FF),
        accent: Color(0xFF70F3FF),
      );
    }
    if (text.contains('وردي') || text.contains('أنمي') || text.contains('غروب') || text.contains('نار') || text.contains('أحمر')) {
      return const _ArtPalette(
        bgTop: Color(0xFF10041C),
        bgMid: Color(0xFF230A35),
        bgBottom: Color(0xFF07020D),
        primary: Color(0xFFFF3CAC),
        secondary: Color(0xFF784BA0),
        accent: Color(0xFF2B86C5),
      );
    }
    if (text.contains('ذهب') || text.contains('صحراء') || text.contains('شمس')) {
      return const _ArtPalette(
        bgTop: Color(0xFF120B1C),
        bgMid: Color(0xFF251538),
        bgBottom: Color(0xFF08040E),
        primary: Color(0xFFFFD166),
        secondary: Color(0xFF7C3AED),
        accent: Color(0xFFFF6B6B),
      );
    }
    return const _ArtPalette(
      bgTop: Color(0xFF050816),
      bgMid: Color(0xFF0D1438),
      bgBottom: Color(0xFF03050F),
      primary: Color(0xFF00E5FF),
      secondary: Color(0xFF7C3AED),
      accent: Color(0xFFA855F7),
    );
  }

  static int _hashString(String value) {
    int hash = 5381;
    for (int i = 0; i < value.length; i++) {
      hash = ((hash << 5) + hash) + value.codeUnitAt(i);
    }
    return hash & 0x7FFFFFFF;
  }
}

enum _SceneKind { city, galaxy, aurora, crystal, ocean, orb }

class _ArtPalette {
  const _ArtPalette({
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.primary,
    required this.secondary,
    required this.accent,
  });

  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color primary;
  final Color secondary;
  final Color accent;
}
