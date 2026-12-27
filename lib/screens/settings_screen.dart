import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.palette,
    required this.settings,
    required this.onSettingsChanged,
    required this.onClearAllChats,
    required this.onClearGallery,
  });

  final NeonPalette palette;
  final AppSettings settings;
  final ValueChanged<AppSettings> onSettingsChanged;
  final Future<void> Function() onClearAllChats;
  final Future<void> Function() onClearGallery;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _apiKeyController;
  bool _obscureKey = true;

  static const List<String> _models = [
    'gemini-2.5-flash',
    'gemini-2.5-pro',
    'gemini-2.0-flash',
  ];

  @override
  void initState() {
    super.initState();
    _apiKeyController = TextEditingController(text: widget.settings.geminiApiKey);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  void _update(VoidCallback mutate) {
    mutate();
    widget.onSettingsChanged(widget.settings);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.settings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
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
                    'إعدادات إيشا',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'تخصيص النيون، المحرك الذكي، والهوية',
                    style: TextStyle(fontSize: 12.5, color: Colors.white60),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // AI Engine Section
        NeonCard(
          palette: p,
          glowIntensity: s.glowIntensity,
          radius: 26,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.memory_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'محرك الذكاء الاصطناعي',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('محلي تجريبي')),
                      selected: s.engineMode == EngineMode.local,
                      selectedColor: p.primary.withValues(alpha: 0.25),
                      backgroundColor: p.surfaceElevated,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      onSelected: (_) => _update(() => s.engineMode = EngineMode.local),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Gemini API مباشر')),
                      selected: s.engineMode == EngineMode.geminiApi,
                      selectedColor: p.primary.withValues(alpha: 0.25),
                      backgroundColor: p.surfaceElevated,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      onSelected: (_) => _update(() => s.engineMode = EngineMode.geminiApi),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'يمكنك استخدام التطبيق الآن بدون أي مفتاح، ومتى ما أردت ربط Gemini API لاحقاً أدخل المفتاح هنا وسيُحفظ على جهازك فقط.',
                style: TextStyle(fontSize: 12.2, color: Colors.white60, height: 1.45),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _apiKeyController,
                obscureText: _obscureKey,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'مفتاح Gemini API (اختياري لاحقاً)',
                  hintText: 'AIza...',
                  suffixIcon: IconButton(
                    icon: Icon(_obscureKey ? Icons.visibility_rounded : Icons.visibility_off_rounded),
                    onPressed: () => setState(() => _obscureKey = !_obscureKey),
                  ),
                ),
                onChanged: (val) => _update(() => s.geminiApiKey = val.trim()),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _models.contains(s.geminiModel) ? s.geminiModel : _models.first,
                dropdownColor: p.surfaceElevated,
                decoration: const InputDecoration(labelText: 'نموذج Gemini'),
                items: _models
                    .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) _update(() => s.geminiModel = val);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Neon Theme Section
        NeonCard(
          palette: p,
          glowIntensity: s.glowIntensity,
          radius: 26,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.palette_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'إضاءة النيون والمظهر',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...NeonPalette.all.map((pal) {
                final selected = s.paletteId == pal.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => _update(() => s.paletteId = pal.id),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: p.surfaceElevated.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: selected ? pal.primary : Colors.white12,
                          width: selected ? 1.6 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: pal.brandGradient,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              pal.nameAr,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (selected)
                            Icon(Icons.check_circle_rounded, color: pal.primary),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('شدة توهّج النيون', style: TextStyle(fontSize: 13.5)),
                  const Spacer(),
                  Text(
                    '${(s.glowIntensity * 100).round()}%',
                    style: TextStyle(color: p.primary, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              Slider(
                value: s.glowIntensity,
                min: 0.25,
                max: 1.0,
                activeColor: p.primary,
                onChanged: (v) => _update(() => s.glowIntensity = v),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('اهتزاز لمسي لطيف'),
                value: s.hapticsEnabled,
                activeTrackColor: p.primary,
                onChanged: (v) => _update(() => s.hapticsEnabled = v),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Storage Management
        NeonCard(
          palette: p,
          glowIntensity: s.glowIntensity * 0.4,
          radius: 26,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.storage_rounded, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'إدارة البيانات المحلية',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        side: BorderSide(color: p.accent.withValues(alpha: 0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () async {
                        await widget.onClearAllChats();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم مسح سجل المحادثات')),
                          );
                        }
                      },
                      icon: const Icon(Icons.delete_sweep_rounded),
                      label: const Text('مسح المحادثات'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                        side: BorderSide(color: p.primary.withValues(alpha: 0.5)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () async {
                        await widget.onClearGallery();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم تنظيف معرض الصور')),
                          );
                        }
                      },
                      icon: const Icon(Icons.auto_delete_rounded),
                      label: const Text('مسح الصور'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // About & Creator Attribution Card
        NeonCard(
          palette: p,
          glowIntensity: s.glowIntensity,
          borderColor: p.accent,
          radius: 28,
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              NeonOrb(palette: p, size: 84, glowIntensity: s.glowIntensity),
              const SizedBox(height: 8),
              ShaderMask(
                shaderCallback: (bounds) => p.brandGradient.createShader(bounds),
                child: const Text(
                  'تطبيق إيشا للذكاء الاصطناعي',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'تصميم وتطوير',
                style: TextStyle(fontSize: 12.5, color: Colors.white54),
              ),
              const SizedBox(height: 4),
              Text(
                kCreatorFullName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: p.primary,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'الإصدار 1.0.0 • تطبيق أندرويد مستقل بواجهة نيون عصرية مدورة الحواف، محرك ذكي محلي، استوديو صور، وجاهزية كاملة للربط بـ Gemini API.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Colors.white60, height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
