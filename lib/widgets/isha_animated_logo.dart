import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Animated I+B glowing crystal monogram logo for ISHA.
/// Gently floats, breathes, and pulses with a cyan-blue aura.
class IshaAnimatedLogo extends StatefulWidget {
  const IshaAnimatedLogo({
    super.key,
    this.size = 92,
    this.animate = true,
  });

  final double size;
  final bool animate;

  @override
  State<IshaAnimatedLogo> createState() => _IshaAnimatedLogoState();
}

class _IshaAnimatedLogoState extends State<IshaAnimatedLogo>
    with TickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  late final AnimationController _entryCtrl;

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    if (widget.animate) {
      _floatCtrl.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_floatCtrl, _entryCtrl]),
      builder: (context, child) {
        final t = _floatCtrl.value;
        final entry = Curves.easeOutBack.transform(_entryCtrl.value);
        final dy = widget.animate ? math.sin(t * math.pi) * -6.0 : 0.0;
        final scale = widget.animate ? (0.97 + 0.05 * t) * entry : entry;
        final glowAlpha = widget.animate ? (0.24 + 0.18 * t) : 0.28;

        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF38BDF8).withValues(alpha: glowAlpha),
                    blurRadius: widget.size * 0.45,
                    spreadRadius: widget.size * 0.04,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/isha_logo.png',
                  width: widget.size,
                  height: widget.size,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
