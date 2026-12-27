import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({
    super.key,
    required this.palette,
    required this.settings,
    required this.onSelectTool,
  });

  final NeonPalette palette;
  final AppSettings settings;
  final ValueChanged<SmartTool> onSelectTool;

  IconData _toolIcon(String code) {
    switch (code) {
      case 'school':
        return Icons.school_rounded;
      case 'code':
        return Icons.code_rounded;
      case 'translate':
        return Icons.translate_rounded;
      case 'edit':
        return Icons.edit_note_rounded;
      case 'summarize':
        return Icons.summarize_rounded;
      case 'calendar':
        return Icons.calendar_month_rounded;
      case 'sparkles':
        return Icons.auto_awesome_rounded;
      case 'bulb':
        return Icons.lightbulb_rounded;
      default:
        return Icons.stars_rounded;
    }
  }

  Color _accentFor(int index) {
    switch (index % 3) {
      case 0:
        return palette.primary;
      case 1:
        return palette.accent;
      default:
        return palette.secondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
      children: [
        Row(
          children: [
            NeonMiniSpark(palette: p, size: 38),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أدوات إيشا الذكية',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'مساعدون متخصصون لكل مهمة على طريقة Gems',
                    style: TextStyle(fontSize: 12.5, color: Colors.white60),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.94,
          ),
          itemCount: kSmartTools.length,
          itemBuilder: (ctx, i) {
            final tool = kSmartTools[i];
            final accent = _accentFor(tool.colorIndex);
            return NeonCard(
              palette: p,
              borderColor: accent,
              glowIntensity: settings.glowIntensity * 0.72,
              radius: 26,
              padding: const EdgeInsets.all(16),
              onTap: () => onSelectTool(tool),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.18),
                      border: Border.all(color: accent.withValues(alpha: 0.55)),
                    ),
                    child: Icon(_toolIcon(tool.iconCode), color: accent, size: 24),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tool.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Text(
                      tool.subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                        height: 1.4,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'ابدأ الآن',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_back_rounded, size: 15, color: accent),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
