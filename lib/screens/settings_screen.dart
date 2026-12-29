import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../theme/neon_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.palette,
    required this.onSettingsChanged,
    required this.onSelectGem,
    required this.onClearAllHistory,
  });

  final AppSettings settings;
  final NeonPalette palette;
  final ValueChanged<AppSettings> onSettingsChanged;
  final ValueChanged<SmartTool> onSelectGem;
  final Future<void> Function() onClearAllHistory;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late AppSettings _draft;

  @override
  void initState() {
    super.initState();
    _draft = AppSettings.fromJson(widget.settings.toJson());
  }

  void _save(AppSettings updated) {
    setState(() => _draft = updated);
    widget.onSettingsChanged(updated);
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  Future<void> _openApiKeyDialog() async {
    final keyCtrl = TextEditingController(text: _draft.geminiApiKey);
    var engine = _draft.engineMode;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => AlertDialog(
          backgroundColor: const Color(0xFF1C1D20),
          title: const Text('ربط ISHA API السحابي', style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'يعمل إيشا افتراضياً بالوضع المحلي الذكي بدون إنترنت. يمكنك إدخال مفتاح API لتفعيل الذكاء السحابي الكامل:',
                style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: keyCtrl,
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'AIza...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: const Color(0xFF131417),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تفعيل الوضع السحابي', style: TextStyle(color: Colors.white, fontSize: 14)),
                value: engine == EngineMode.geminiApi,
                onChanged: (v) => setModal(() => engine = v ? EngineMode.geminiApi : EngineMode.local),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                _draft.geminiApiKey = keyCtrl.text.trim();
                _draft.engineMode = _draft.hasValidApiKey ? engine : EngineMode.local;
                _save(_draft);
                Navigator.pop(ctx);
                _showSnack('تم حفظ إعدادات المحرك بنجاح');
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openGemPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF18191C),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(18),
          children: [
            const Text(
              'أداة إدارة Gem — مساعدو ISHA',
              style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...kSmartTools.map((tool) => ListTile(
                  leading: const Icon(Icons.diamond_outlined, color: Color(0xFF4DA6FF)),
                  title: Text(tool.title, style: const TextStyle(color: Colors.white)),
                  subtitle: Text(tool.subtitle, style: const TextStyle(color: Color(0xFF9AA0A6), fontSize: 12)),
                  onTap: () {
                    Navigator.pop(ctx);
                    Navigator.pop(context);
                    widget.onSelectGem(tool);
                  },
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _openAboutDialog() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1D20),
        title: const Text('لمحة عن ISHA', style: TextStyle(color: Colors.white)),
        content: const Text(
          'تطبيق إيشا (ISHA AI) — مساعد ذكاء اصطناعي متكامل للأندرويد.\n\n'
          '• التصميم والتطوير: كمال عبد المحسن العبيدي\n'
          '• الإصدار: 2.0.0\n'
          '• الواجهة: وضع داكن مخصص متوافق مع اللغة العربية (RTL)',
          style: TextStyle(color: Color(0xFFE8EAED), height: 1.6),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Header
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
                      'الإعدادات',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19,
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  // Group 1
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.person_outline_rounded,
                        title: 'إدارة الحساب',
                        subtitle: _draft.userName,
                        onTap: () => _showSnack('حساب $_draft.userName متصل'),
                      ),
                      _SettingsTile(
                        icon: Icons.av_timer_rounded,
                        title: 'سقف الاستخدام',
                        onTap: () => _showSnack('الاستخدام المحلي غير محدود ⚡'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  const _GroupLabel('الإعدادات المفضّلة'),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.notifications_none_rounded,
                        title: 'الإشعارات',
                        onTap: () => _showSnack('الإشعارات مفعّلة'),
                      ),
                      _SettingsTile(
                        icon: Icons.person_add_alt_outlined,
                        title: 'الذكاء المخصّص',
                        subtitle: _draft.customIntelligenceLabs ? 'مفعّل' : 'متوقف',
                        onTap: () {
                          _draft.customIntelligenceLabs = !_draft.customIntelligenceLabs;
                          _save(_draft);
                        },
                      ),
                      _SettingsTile(
                        icon: Icons.auto_awesome_outlined,
                        title: 'إعدادات المهام',
                        onTap: () => _showSnack('المهام المجدولة جاهزة'),
                      ),
                      _SettingsTile(
                        icon: Icons.diamond_outlined,
                        title: 'أداة إدارة Gem',
                        onTap: _openGemPicker,
                      ),
                      _SettingsTile(
                        icon: Icons.dark_mode_outlined,
                        title: 'المظهر',
                        trailingText: 'النظام',
                        onTap: () {
                          final all = NeonPalette.all;
                          final idx = all.indexWhere((p) => p.id == _draft.paletteId);
                          final next = all[(idx + 1) % all.length];
                          _draft.paletteId = next.id;
                          _save(_draft);
                          _showSnack('تم التبديل إلى: ${next.nameAr}');
                        },
                      ),
                      _SettingsTile(
                        icon: Icons.record_voice_over_outlined,
                        title: 'الصوت',
                        onTap: () => _showSnack('الصوت العربي الذكي جاهز'),
                      ),
                      _SettingsTile(
                        icon: Icons.music_note_outlined,
                        title: 'الوسائط',
                        onTap: () => _showSnack('حفظ الوسائط تلقائياً مفعّل'),
                      ),
                      _SettingsTile(
                        icon: Icons.phonelink_setup_rounded,
                        title: 'أدوات التحكم بالجهاز',
                        onTap: () => _showSnack('أدوات التحكم بالجهاز جاهزة'),
                      ),
                      _SettingsTile(
                        icon: Icons.workspaces_outlined,
                        title: 'ISHA Notebook',
                        onTap: () => _showSnack('دفاتر ملاحظات ISHA نشطة'),
                      ),
                      _SettingsTile(
                        icon: Icons.language_rounded,
                        title: 'المتصفح',
                        onTap: () => _showSnack('الفتح داخل التطبيق'),
                      ),
                      _SettingsTile(
                        icon: Icons.vpn_key_outlined,
                        title: 'ربط ISHA API السحابي',
                        subtitle: _draft.hasValidApiKey ? 'مفتاح API محفوظ' : 'الوضع المحلي الذكي',
                        onTap: _openApiKeyDialog,
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  const _GroupLabel('البيانات والخصوصية'),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.upload_outlined,
                        title: 'استيراد المعلومات المحفوظة',
                        onTap: () => _showSnack('لا توجد ملفات للاستيراد حالياً'),
                      ),
                      _SettingsTile(
                        icon: Icons.contacts_outlined,
                        title: 'معلومات جهات الاتصال من أجهزتك',
                        onTap: () => _showSnack('معلومات جهات الاتصال محمية محلياً'),
                      ),
                      _SettingsTile(
                        icon: Icons.history_rounded,
                        title: 'نشاطك على تطبيقات ISHA',
                        onTap: () async {
                          await widget.onClearAllHistory();
                          if (mounted) _showSnack('تم مسح سجل المحادثات');
                        },
                      ),
                      _SettingsTile(
                        icon: Icons.link_rounded,
                        title: 'روابطك المتاحة للجميع',
                        onTap: () => _showSnack('لا توجد روابط عامة منشورة'),
                      ),
                      _SettingsTile(
                        icon: Icons.shield_outlined,
                        title: 'مركز الخصوصية',
                        onTap: () => _showSnack('كل بياناتك محفوظة بأمان على جهازك'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  const _GroupLabel('الحصول على الدعم'),
                  _SettingsCard(
                    children: [
                      _SettingsTile(
                        icon: Icons.help_outline_rounded,
                        title: 'مساعدة',
                        onTap: () => _showSnack('اسأل ISHA أي سؤال من الشاشة الرئيسية'),
                      ),
                      _SettingsTile(
                        icon: Icons.feedback_outlined,
                        title: 'الإبلاغ عن مشكلة',
                        onTap: () => _showSnack('شكراً لملاحظتك!'),
                      ),
                      _SettingsTile(
                        icon: Icons.info_outline_rounded,
                        title: 'لمحة',
                        onTap: _openAboutDialog,
                      ),
                      _SettingsTile(
                        icon: Icons.event_note_outlined,
                        title: 'التحديثات',
                        subtitle: 'الإصدار 2.0.0 — أحدث نسخة',
                        onTap: () => _showSnack('أنت تستخدم أحدث إصدار من ISHA'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: Color(0xFF9AA0A6), size: 20),
                        SizedBox(height: 8),
                        Text(
                          'يستخدم ISHA الموقع الجغرافي لتقديم ردود أكثر ملاءمة لك. للتحكّم في إمكانية استخدام الموقع الجغرافي لجهازك، يُرجى الانتقال إلى إعدادات الموقع الجغرافي في جهازك.',
                          style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 12.5, height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF9AA0A6),
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141518),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(children: children),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailingText,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFFE8EAED), size: 22),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(color: Color(0xFF9AA0A6), fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingText != null) ...[
              Text(
                trailingText!,
                style: const TextStyle(color: Color(0xFF9AA0A6), fontSize: 13),
              ),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right, color: Color(0xFF9AA0A6), size: 20),
          ],
        ),
      ),
    );
  }
}
