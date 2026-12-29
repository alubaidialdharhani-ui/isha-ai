import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../models/models.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({
    super.key,
    required this.gallery,
    required this.onOpenImageStudio,
    required this.onOpenDocPrompt,
  });

  final List<GeneratedImageItem> gallery;
  final VoidCallback onOpenImageStudio;
  final ValueChanged<String> onOpenDocPrompt;

  @override
  Widget build(BuildContext context) {
    final docs = [
      ('هشام الثالث المعتد بالله (سيرة مفصلة)', '٢٧ ديسمبر ٢٠٢٦، ٧:٠٦ م'),
      ('تأليف كمال عبد المحسن العبيدي', '٢٧ ديسمبر ٢٠٢٦، ٧:٠٦ م'),
      ('المعز لدين الله الفاطمي (سيرة مفصلة)', '٢٧ ديسمبر ٢٠٢٦، ٧:٠٦ م'),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'المكتبة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'المستندات',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1C1D20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_left, color: Colors.white70, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...docs.map((d) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141518),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF202124),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.picture_as_pdf_outlined, color: Colors.white70),
                          ),
                          title: Text(
                            d.$1,
                            style: const TextStyle(color: Colors.white, fontSize: 15),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              d.$2,
                              style: const TextStyle(color: Color(0xFF9AA0A6), fontSize: 12.5),
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            onOpenDocPrompt('لخّص لي مستند: ${d.$1}');
                          },
                        ),
                      )),

                  const SizedBox(height: 16),
                  const Text(
                    'الأنماط',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(context);
                      onOpenImageStudio();
                    },
                    child: Container(
                      height: 130,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                        ),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_fix_high_rounded, color: Colors.white70),
                              SizedBox(height: 8),
                              Text(
                                'صمّم نمطاً يمكن إعادة استخدامه في رسوماتك التصويرية',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFE2E8F0),
                                  fontSize: 14,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'الوسائط',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          onOpenImageStudio();
                        },
                        child: const Text('استوديو الصور'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (gallery.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF141518),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(
                        child: Text(
                          'لا توجد صور مُنشأة بعد — اضغط على "إنشاء الصور" لتصميم أول صورة!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 13.5),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: gallery.length,
                      itemBuilder: (context, index) {
                        final item = gallery[index];
                        final file = File(item.filePath);
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: file.existsSync()
                              ? Image.file(file, fit: BoxFit.cover)
                              : Container(color: const Color(0xFF1E1F23)),
                        );
                      },
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
