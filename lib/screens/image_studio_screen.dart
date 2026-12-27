import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/local_image_studio.dart';
import '../services/platform_bridge.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';

class ImageStudioScreen extends StatefulWidget {
  const ImageStudioScreen({
    super.key,
    required this.palette,
    required this.settings,
    required this.gallery,
    required this.onGenerateImage,
    required this.onSaveToPhoneGallery,
    required this.onDeleteImage,
  });

  final NeonPalette palette;
  final AppSettings settings;
  final List<GeneratedImageItem> gallery;
  final Future<GeneratedImageItem?> Function({
    required String prompt,
    required String style,
    required String aspectRatio,
    int? seed,
  }) onGenerateImage;
  final Future<void> Function(String filePath, String prompt) onSaveToPhoneGallery;
  final Future<void> Function(GeneratedImageItem item) onDeleteImage;

  @override
  State<ImageStudioScreen> createState() => _ImageStudioScreenState();
}

class _ImageStudioScreenState extends State<ImageStudioScreen> {
  final TextEditingController _promptController = TextEditingController(
    text: 'مدينة مستقبلية مضاءة بالنيون السماوي والبنفسجي ليلاً',
  );
  String _selectedStyle = LocalImageStudio.styles.first;
  String _selectedRatio = '1:1';
  bool _isGenerating = false;

  static const List<String> _inspirations = [
    'فضاء ومجرات متوهجة وكوكب بحلقات نيون',
    'جبال مغطاة بالشفق القطبي المضيء ليلاً',
    'عالم كريستالي هندسي متلألئ بالضوء',
    'محيط ليلي يعكس غروب نيون ساحر',
    'كرة ذكاء اصطناعي زجاجية بألوان كهربائية',
  ];

  Future<void> _generate({int? seed}) async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty || _isGenerating) return;
    setState(() => _isGenerating = true);
    final created = await widget.onGenerateImage(
      prompt: prompt,
      style: _selectedStyle,
      aspectRatio: _selectedRatio,
      seed: seed,
    );
    if (!mounted) return;
    setState(() => _isGenerating = false);
    if (created != null) {
      _openPreview(created);
    }
  }

  void _openPreview(GeneratedImageItem item) {
    final p = widget.palette;
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            backgroundColor: p.surface,
            insetPadding: const EdgeInsets.all(18),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'تحفة إيشا الفنية ✨',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 360),
                      child: File(item.filePath).existsSync()
                          ? Image.file(File(item.filePath), fit: BoxFit.contain)
                          : Container(
                              height: 220,
                              color: p.surfaceElevated,
                              child: const Center(child: Icon(Icons.broken_image_rounded, size: 42)),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.prompt,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 13.5, color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(
                        backgroundColor: p.surfaceElevated,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        label: Text(item.style, style: const TextStyle(fontSize: 11.5)),
                      ),
                      Chip(
                        backgroundColor: p.surfaceElevated,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        label: Text(item.aspectRatio, style: const TextStyle(fontSize: 11.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: NeonPillButton(
                          palette: p,
                          compact: true,
                          icon: Icons.download_rounded,
                          label: 'حفظ بالمعرض',
                          onPressed: () => widget.onSaveToPhoneGallery(item.filePath, item.prompt),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'مشاركة',
                        onPressed: () => PlatformBridge.shareImage(
                          item.filePath,
                          text: item.prompt,
                        ),
                        icon: const Icon(Icons.share_rounded),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'حذف',
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await widget.onDeleteImage(item);
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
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
                    'استوديو إيشا للصور',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    'حوّل خيالك إلى فن نيون فوري بدقة عالية',
                    style: TextStyle(fontSize: 12.5, color: Colors.white60),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        NeonCard(
          palette: p,
          glowIntensity: widget.settings.glowIntensity,
          radius: 28,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'صِف الصورة التي تتخيلها',
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _promptController,
                maxLines: 3,
                style: const TextStyle(fontSize: 14.5),
                decoration: const InputDecoration(
                  hintText: 'مثال: مدينة مستقبلية مضاءة بالنيون تحت سماء مجرية...',
                  hintStyle: TextStyle(color: Colors.white38, fontSize: 13.5),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _inspirations.map((idea) {
                    return Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ActionChip(
                        backgroundColor: p.surfaceElevated,
                        side: BorderSide(color: p.accent.withValues(alpha: 0.35)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        label: Text(idea, style: const TextStyle(fontSize: 11.5)),
                        onPressed: () {
                          _promptController.text = idea;
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'الأسلوب الفني',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: LocalImageStudio.styles.map((style) {
                  final selected = _selectedStyle == style;
                  return ChoiceChip(
                    label: Text(style, style: const TextStyle(fontSize: 12.5)),
                    selected: selected,
                    selectedColor: p.primary.withValues(alpha: 0.25),
                    backgroundColor: p.surfaceElevated,
                    side: BorderSide(
                      color: selected ? p.primary : Colors.white12,
                      width: selected ? 1.4 : 1,
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                    onSelected: (_) => setState(() => _selectedStyle = style),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text(
                'أبعاد الصورة',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: LocalImageStudio.aspectRatios.map((ratio) {
                  final selected = _selectedRatio == ratio;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Center(child: Text(ratio)),
                        selected: selected,
                        selectedColor: p.secondary.withValues(alpha: 0.42),
                        backgroundColor: p.surfaceElevated,
                        side: BorderSide(
                          color: selected ? p.primary : Colors.white12,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        onSelected: (_) => setState(() => _selectedRatio = ratio),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              NeonPillButton(
                palette: p,
                glowIntensity: widget.settings.glowIntensity,
                isLoading: _isGenerating,
                icon: Icons.auto_awesome_rounded,
                label: _isGenerating ? 'جاري صناعة الصورة...' : 'اصنع الصورة الآن',
                onPressed: () => _generate(seed: DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF),
              ),
              const SizedBox(height: 10),
              const Text(
                'ملاحظة: يعمل حالياً بمحرك الرسم النيوني المحلي داخل التطبيق دون الحاجة للإنترنت أو مفتاح API.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, color: Colors.white54),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        Row(
          children: [
            const Text(
              'معرض إبداعاتك',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              '${widget.gallery.length} صورة',
              style: TextStyle(color: p.primary, fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 12),

        if (widget.gallery.isEmpty)
          NeonCard(
            palette: p,
            glowIntensity: 0.25,
            radius: 26,
            padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
            child: const Column(
              children: [
                Icon(Icons.photo_library_outlined, size: 42, color: Colors.white38),
                SizedBox(height: 10),
                Text(
                  'لم تنشئ صوراً بعد',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'اضغط "اصنع الصورة الآن" لتظهر تحفك الفنية هنا!',
                  style: TextStyle(fontSize: 13, color: Colors.white54),
                ),
              ],
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.88,
            ),
            itemCount: widget.gallery.length,
            itemBuilder: (ctx, i) {
              final item = widget.gallery[i];
              return NeonCard(
                palette: p,
                glowIntensity: widget.settings.glowIntensity * 0.5,
                radius: 24,
                padding: EdgeInsets.zero,
                onTap: () => _openPreview(item),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
                        child: File(item.filePath).existsSync()
                            ? Image.file(File(item.filePath), fit: BoxFit.cover)
                            : const Center(child: Icon(Icons.image_outlined)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        item.prompt,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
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
