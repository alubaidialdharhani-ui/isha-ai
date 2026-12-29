import 'package:material_ui/material_ui.dart';
import '../models/models.dart';

class ScheduledScreen extends StatefulWidget {
  const ScheduledScreen({
    super.key,
    required this.onRunTask,
  });

  final ValueChanged<String> onRunTask;

  @override
  State<ScheduledScreen> createState() => _ScheduledScreenState();
}

class _ScheduledScreenState extends State<ScheduledScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final List<ScheduledTaskItem> _tasks = [
    ScheduledTaskItem(
      id: 'subs',
      title: 'تنظيم اشتراكاتي',
      description: 'أريد فحص البريد أسبوعياً ومعرفة الاشتراكات التي يمكنني الاستغناء عنها.',
    ),
    ScheduledTaskItem(
      id: 'health',
      title: 'اقتراح نصائح حول الصحة',
      description: 'أريد الحصول على ملخّص أسبوعي عن الصحة استناداً إلى أحدث الأبحاث الصحية.',
    ),
    ScheduledTaskItem(
      id: 'events',
      title: 'اقتراح فعاليات محلية',
      description: 'أريد البحث عن فعاليات محلية تناسب اهتماماتي وإضافتها إلى تقويمي.',
    ),
    ScheduledTaskItem(
      id: 'replies',
      title: 'صياغة ردود إلكترونية',
      description: 'أريد العثور على الرسائل الجديدة في بريدي الوارد وتلخيصها وصياغة ردود عليها.',
    ),
    ScheduledTaskItem(
      id: 'progress',
      title: 'إنشاء تقرير عن تقدّم العمل',
      description: 'أريد ملخّصاً يومياً مكتوباً استناداً إلى نشاطي في "تقويم Google" والبريد.',
    ),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _addCustomTask() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _tasks.insert(
        0,
        ScheduledTaskItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'مهمة مجدولة جديدة',
          description: text,
          enabled: true,
        ),
      );
      _ctrl.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إضافة المهمة المجدولة إلى ISHA')),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                      'الطلبات المُجدوَلة',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.filter_alt_outlined, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                children: [
                  const Text(
                    'يستطيع ISHA إدارة الروتينات وتتبع آخر الأخبار وتنفيذ المهام نيابةً عنك.',
                    style: TextStyle(
                      color: Color(0xFFE8EAED),
                      fontSize: 14.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'مقترَحة',
                    style: TextStyle(
                      color: Color(0xFF9AA0A6),
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._tasks.map((task) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141518),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: task.enabled
                                ? const Color(0xFF4DA6FF).withValues(alpha: 0.6)
                                : Colors.white10,
                          ),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(22),
                          onTap: () {
                            Navigator.pop(context);
                            widget.onRunTask(task.description);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        task.title,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    if (task.enabled)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1A73E8)
                                              .withValues(alpha: 0.25),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Text(
                                          'مفعّلة',
                                          style: TextStyle(
                                            color: Color(0xFF4DA6FF),
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  task.description,
                                  style: const TextStyle(
                                    color: Color(0xFF9AA0A6),
                                    fontSize: 13.5,
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )),
                  const SizedBox(height: 80),
                ],
              ),
            ),

            // Bottom floating task input
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B1C1E),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: const InputDecoration(
                          hintText: 'يُرجى وصف المهمّة',
                          hintStyle: TextStyle(color: Color(0xFF9AA0A6)),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onSubmitted: (_) => _addCustomTask(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.mic_none_rounded, color: Colors.white70),
                      onPressed: () {},
                    ),
                    GestureDetector(
                      onTap: _addCustomTask,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: Color(0xFF2B5CE7),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.graphic_eq_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
