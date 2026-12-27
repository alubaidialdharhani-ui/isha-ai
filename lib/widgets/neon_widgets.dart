import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/neon_theme.dart';

/// Ambient deep dark neon background with soft glowing orbs.
class NeonBackground extends StatelessWidget {
  const NeonBackground({
    super.key,
    required this.palette,
    required this.glowIntensity,
    required this.child,
  });

  final NeonPalette palette;
  final double glowIntensity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final g = glowIntensity.clamp(0.2, 1.0);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            palette.background,
            Color.lerp(palette.background, palette.surface, 0.55)!,
            palette.background,
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.primary.withValues(alpha: 0.22 * g),
                      palette.primary.withValues(alpha: 0.04 * g),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: IgnorePointer(
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      palette.secondary.withValues(alpha: 0.24 * g),
                      palette.accent.withValues(alpha: 0.06 * g),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Soft rounded neon-bordered glass card — zero sharp corners anywhere.
class NeonCard extends StatelessWidget {
  const NeonCard({
    super.key,
    required this.palette,
    required this.child,
    this.glowIntensity = 0.75,
    this.radius = 26,
    this.padding = const EdgeInsets.all(16),
    this.borderColor,
    this.backgroundColor,
    this.onTap,
  });

  final NeonPalette palette;
  final Widget child;
  final double glowIntensity;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final Color? backgroundColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveBorder = borderColor ?? palette.primary;
    final box = Container(
      decoration: BoxDecoration(
        color: (backgroundColor ?? palette.surface).withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: effectiveBorder.withValues(alpha: 0.34),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: effectiveBorder.withValues(alpha: 0.14 * glowIntensity),
            blurRadius: 18,
            spreadRadius: 0.5,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
    return box;
  }
}

/// Pill-shaped glowing gradient button.
class NeonPillButton extends StatelessWidget {
  const NeonPillButton({
    super.key,
    required this.palette,
    required this.label,
    required this.onPressed,
    this.icon,
    this.glowIntensity = 0.85,
    this.compact = false,
    this.isLoading = false,
  });

  final NeonPalette palette;
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double glowIntensity;
  final bool compact;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;
    return Opacity(
      opacity: enabled ? 1.0 : 0.6,
      child: Container(
        decoration: BoxDecoration(
          gradient: palette.buttonGradient,
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: palette.primary.withValues(alpha: 0.38 * glowIntensity),
              blurRadius: 18,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(32),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(32),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 16 : 24,
                vertical: compact ? 10 : 14,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  else if (icon != null)
                    Icon(icon, size: compact ? 17 : 20, color: Colors.white),
                  if (icon != null || isLoading) const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: compact ? 13 : 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animated swirling neon Isha orb centerpiece.
class NeonOrb extends StatefulWidget {
  const NeonOrb({
    super.key,
    required this.palette,
    this.size = 112,
    this.glowIntensity = 0.9,
  });

  final NeonPalette palette;
  final double size;
  final double glowIntensity;

  @override
  State<NeonOrb> createState() => _NeonOrbState();
}

class _NeonOrbState extends State<NeonOrb> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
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
      builder: (context, _) {
        return CustomPaint(
          size: Size.square(widget.size),
          painter: _NeonOrbPainter(
            palette: widget.palette,
            progress: _controller.value,
            glow: widget.glowIntensity,
          ),
        );
      },
    );
  }
}

class _NeonOrbPainter extends CustomPainter {
  _NeonOrbPainter({
    required this.palette,
    required this.progress,
    required this.glow,
  });

  final NeonPalette palette;
  final double progress;
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.34;
    final pulse = 1.0 + math.sin(progress * math.pi * 2) * 0.05;

    // Outer neon bloom
    canvas.drawCircle(
      center,
      r * 1.48 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: [
            palette.primary.withValues(alpha: 0.34 * glow),
            palette.secondary.withValues(alpha: 0.16 * glow),
            Colors.transparent,
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r * 1.48 * pulse)),
    );

    // Orbital ribbons
    for (int i = 0; i < 2; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(progress * math.pi * 2 * (i == 0 ? 1 : -1) + (i * 1.1));
      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: r * 2.25,
        height: r * 0.86,
      );
      canvas.drawOval(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.025
          ..color = (i == 0 ? palette.primary : palette.accent).withValues(alpha: 0.72),
      );
      canvas.restore();
    }

    // Translucent glass sphere
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            Colors.white.withValues(alpha: 0.35),
            palette.primary.withValues(alpha: 0.25),
            palette.secondary.withValues(alpha: 0.45),
            palette.background.withValues(alpha: 0.92),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r)),
    );

    // Glass rim
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white.withValues(alpha: 0.38),
    );

    // Center 4-point spark star
    final sr = r * 0.68 * pulse;
    final inner = r * 0.16;
    final star = Path()
      ..moveTo(center.dx, center.dy - sr)
      ..quadraticBezierTo(center.dx + inner, center.dy - inner, center.dx + sr, center.dy)
      ..quadraticBezierTo(center.dx + inner, center.dy + inner, center.dx, center.dy + sr)
      ..quadraticBezierTo(center.dx - inner, center.dy + inner, center.dx - sr, center.dy)
      ..quadraticBezierTo(center.dx - inner, center.dy - inner, center.dx, center.dy - sr)
      ..close();

    canvas.drawPath(
      star,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Colors.white, palette.primary, palette.accent],
        ).createShader(Rect.fromCircle(center: center, radius: sr)),
    );
  }

  @override
  bool shouldRepaint(covariant _NeonOrbPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.palette.id != palette.id ||
        oldDelegate.glow != glow;
  }
}

/// Compact static spark badge for chat messages and headers.
class NeonMiniSpark extends StatelessWidget {
  const NeonMiniSpark({
    super.key,
    required this.palette,
    this.size = 30,
  });

  final NeonPalette palette;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: palette.brandGradient,
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.45),
            blurRadius: 12,
          ),
        ],
      ),
      child: Icon(
        Icons.auto_awesome_rounded,
        color: Colors.white,
        size: size * 0.56,
      ),
    );
  }
}

/// Renders AI message text with **bold**, bullet points, and copyable rounded code blocks.
class NeonRichText extends StatelessWidget {
  const NeonRichText({
    super.key,
    required this.text,
    required this.palette,
  });

  final String text;
  final NeonPalette palette;

  @override
  Widget build(BuildContext context) {
    final segments = _splitCodeBlocks(text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: segments.map((seg) {
        if (seg.isCode) {
          return _CodeBlockCard(
            language: seg.language ?? 'code',
            code: seg.content,
            palette: palette,
          );
        }
        return _RichParagraphs(content: seg.content, palette: palette);
      }).toList(),
    );
  }

  List<_TextSegment> _splitCodeBlocks(String input) {
    final result = <_TextSegment>[];
    final regex = RegExp(r'```([a-zA-Z0-9_+\-]*)\n?([\s\S]*?)```');
    int lastEnd = 0;
    for (final match in regex.allMatches(input)) {
      if (match.start > lastEnd) {
        final before = input.substring(lastEnd, match.start).trim();
        if (before.isNotEmpty) {
          result.add(_TextSegment(content: before, isCode: false));
        }
      }
      result.add(_TextSegment(
        content: (match.group(2) ?? '').trim(),
        isCode: true,
        language: match.group(1)?.trim(),
      ));
      lastEnd = match.end;
    }
    if (lastEnd < input.length) {
      final tail = input.substring(lastEnd).trim();
      if (tail.isNotEmpty) {
        result.add(_TextSegment(content: tail, isCode: false));
      }
    }
    if (result.isEmpty) {
      result.add(_TextSegment(content: input, isCode: false));
    }
    return result;
  }
}

class _TextSegment {
  const _TextSegment({
    required this.content,
    required this.isCode,
    this.language,
  });

  final String content;
  final bool isCode;
  final String? language;
}

class _RichParagraphs extends StatelessWidget {
  const _RichParagraphs({required this.content, required this.palette});

  final String content;
  final NeonPalette palette;

  @override
  Widget build(BuildContext context) {
    final spans = _parseInline(content);
    return SelectableText.rich(
      TextSpan(
        style: const TextStyle(
          color: Color(0xFFEAF0FF),
          fontSize: 15,
          height: 1.62,
        ),
        children: spans,
      ),
    );
  }

  List<InlineSpan> _parseInline(String text) {
    final spans = <InlineSpan>[];
    final regex = RegExp(r'(\*\*[^*]+\*\*|\*[^*]+\*|`[^`]+`)');
    int index = 0;
    for (final match in regex.allMatches(text)) {
      if (match.start > index) {
        spans.add(TextSpan(text: text.substring(index, match.start)));
      }
      final token = match.group(0)!;
      if (token.startsWith('**') && token.endsWith('**')) {
        spans.add(TextSpan(
          text: token.substring(2, token.length - 2),
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: palette.primary.withValues(alpha: 0.96),
          ),
        ));
      } else if (token.startsWith('`') && token.endsWith('`')) {
        spans.add(TextSpan(
          text: ' ${token.substring(1, token.length - 1)} ',
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13.5,
            color: palette.primary,
            backgroundColor: palette.primary.withValues(alpha: 0.14),
          ),
        ));
      } else if (token.startsWith('*') && token.endsWith('*')) {
        spans.add(TextSpan(
          text: token.substring(1, token.length - 1),
          style: const TextStyle(
            fontStyle: FontStyle.italic,
            color: Color(0xFFD6E0FA),
          ),
        ));
      }
      index = match.end;
    }
    if (index < text.length) {
      spans.add(TextSpan(text: text.substring(index)));
    }
    return spans;
  }
}

class _CodeBlockCard extends StatelessWidget {
  const _CodeBlockCard({
    required this.language,
    required this.code,
    required this.palette,
  });

  final String language;
  final String code;
  final NeonPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF040712),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: palette.surfaceElevated.withValues(alpha: 0.7),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
            ),
            child: Row(
              children: [
                Text(
                  language.isEmpty ? 'CODE' : language.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: palette.primary,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تم نسخ الكود بنجاح ✅')),
                    );
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy_rounded, size: 14, color: Colors.white70),
                        SizedBox(width: 4),
                        Text('نسخ', style: TextStyle(fontSize: 12, color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Directionality(
            textDirection: TextDirection.ltr,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(14),
              child: SelectableText(
                code,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12.8,
                  height: 1.5,
                  color: Color(0xFFD6F7FF),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
