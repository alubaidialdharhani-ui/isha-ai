import 'package:material_ui/material_ui.dart';

class CustomizeScreen extends StatefulWidget {
  const CustomizeScreen({
    super.key,
    required this.onActivatePrompt,
  });

  final ValueChanged<String> onActivatePrompt;

  @override
  State<CustomizeScreen> createState() => _CustomizeScreenState();
}

class _CustomizeScreenState extends State<CustomizeScreen> {
  int _tabIndex = 0; // 0: استكشاف, 1: التطبيقات المرتبطة, 2: المهارات
  final Set<String> _enabledIds = {
    'workspace',
    'search',
    'photos',
    'youtube',
    'whatsapp',
    'contacts',
    'play',
    'yt_music',
    'custom_pack',
  };

  void _toggle(String id, String title) {
    setState(() {
      if (_enabledIds.contains(id)) {
        _enabledIds.remove(id);
      } else {
        _enabledIds.add(id);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _enabledIds.contains(id)
              ? 'تم تفعيل "$title" في ISHA'
              : 'تم إيقاف "$title"',
        ),
        duration: const Duration(seconds: 2),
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
            // Top bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.search, color: Colors.white, size: 26),
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // 3 pill tabs: استكشاف | التطبيقات المرتبطة | المهارات
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TabPill(
                    label: 'استكشاف',
                    selected: _tabIndex == 0,
                    onTap: () => setState(() => _tabIndex = 0),
                  ),
                  _TabPill(
                    label: 'التطبيقات المرتبطة',
                    selected: _tabIndex == 1,
                    onTap: () => setState(() => _tabIndex = 1),
                  ),
                  _TabPill(
                    label: 'المهارات',
                    selected: _tabIndex == 2,
                    onTap: () => setState(() => _tabIndex = 2),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                children: [
                  if (_tabIndex == 0) ..._buildExploreTab(),
                  if (_tabIndex == 1) ..._buildConnectedAppsTab(),
                  if (_tabIndex == 2) ..._buildSkillsTab(),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildExploreTab() {
    return [
      const Text(
        'يمكنك تخصيص محادثاتك',
        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 4),
      const Text(
        'ليعمل ISHA بطريقتك',
        style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 14),
      ),
      const SizedBox(height: 22),
      _SectionHeader(title: 'من Google'),
      _AppRow(
        id: 'ghome',
        title: 'Google Home',
        subtitle: 'تحكّم بأجهزتك المنزلية الذكية مثل المصابيح...',
        icon: Icons.home_rounded,
        iconBg: const Color(0xFF1F242D),
        iconColor: const Color(0xFF4DA6FF),
        added: _enabledIds.contains('ghome'),
        onAction: () => _toggle('ghome', 'Google Home'),
      ),
      _AppRow(
        id: 'gbiz',
        title: 'الملف التجاري على Google',
        subtitle: 'يمكنك إدارة ملفك التجاري باستخدام ISHA...',
        icon: Icons.storefront_rounded,
        iconBg: const Color(0xFF142B47),
        iconColor: const Color(0xFF4285F4),
        added: _enabledIds.contains('gbiz'),
        onAction: () => _toggle('gbiz', 'الملف التجاري على Google'),
      ),
      _AppRow(
        id: 'travel',
        title: 'التخطيط للسفر',
        subtitle: 'خطّط لعطلتك القادمة',
        icon: Icons.explore_rounded,
        iconBg: const Color(0xFFFF7043),
        iconColor: Colors.black,
        added: _enabledIds.contains('travel'),
        onAction: () => _toggle('travel', 'التخطيط للسفر'),
      ),
      _AppRow(
        id: 'org',
        title: 'مؤسسة',
        subtitle: 'طوّر مؤسستك الصغيرة',
        icon: Icons.store_mall_directory_rounded,
        iconBg: const Color(0xFFD0BCFF),
        iconColor: Colors.black,
        added: _enabledIds.contains('org'),
        onAction: () => _toggle('org', 'مؤسسة'),
      ),
      const SizedBox(height: 18),
      _SectionHeader(title: 'الأدوات اليومية'),
      _AppRow(
        id: 'ideas',
        title: 'إنشاء أفكار جديدة',
        subtitle: 'تحويل المحتوى الحالي إلى 5 أفكار إبداعية...',
        icon: Icons.lightbulb_outline_rounded,
        iconBg: const Color(0xFF202124),
        iconColor: Colors.white,
        added: _enabledIds.contains('ideas'),
        onAction: () {
          Navigator.pop(context);
          widget.onActivatePrompt('حوّل فكرتي إلى 5 أفكار إبداعية جديدة');
        },
      ),
      _AppRow(
        id: 'meetings',
        title: 'الاستعداد للاجتماعات',
        subtitle: 'التحضير لأي اجتماع من خلال ملخّص يتضمن...',
        icon: Icons.edit_outlined,
        iconBg: const Color(0xFF202124),
        iconColor: Colors.white,
        added: _enabledIds.contains('meetings'),
        onAction: () {
          Navigator.pop(context);
          widget.onActivatePrompt('أعدّ لي ملخصاً للتحضير لاجتماع مهم');
        },
      ),
      _AppRow(
        id: 'perspectives',
        title: 'الحصول على المزيد من وجهات النظر',
        subtitle: 'الحصول على 3 إلى 5 وجهات نظر مختلفة ...',
        icon: Icons.local_florist_outlined,
        iconBg: const Color(0xFF202124),
        iconColor: Colors.white,
        added: _enabledIds.contains('perspectives'),
        onAction: () {
          Navigator.pop(context);
          widget.onActivatePrompt('أعطني 5 وجهات نظر مختلفة حول هذا الموضوع');
        },
      ),
      _AppRow(
        id: 'energy',
        title: 'تركيز طاقتك',
        subtitle: 'تنظيم مهامك حسب مستوى طاقتك بدلاً من...',
        icon: Icons.track_changes_rounded,
        iconBg: const Color(0xFF202124),
        iconColor: Colors.white,
        added: _enabledIds.contains('energy'),
        onAction: () {
          Navigator.pop(context);
          widget.onActivatePrompt('رتّب مهامي اليومية حسب مستوى طاقتي');
        },
      ),
      const SizedBox(height: 18),
      _SectionHeader(title: 'أساسيات المؤسسات'),
      _AppRow(
        id: 'prod_pack',
        title: 'حزمة الإنتاجية',
        subtitle: 'اكتشف ما يستدعي انتباهك',
        icon: Icons.trending_up_rounded,
        iconBg: const Color(0xFFD9F99D),
        iconColor: Colors.black,
        added: _enabledIds.contains('prod_pack'),
        onAction: () => _toggle('prod_pack', 'حزمة الإنتاجية'),
      ),
      const SizedBox(height: 18),
      _SectionHeader(title: 'التعبير الإبداعي'),
      _AppRow(
        id: 'photos',
        title: 'صور جوجل',
        subtitle: 'احصل على رؤى مخصصة بناءً على صورك...',
        icon: Icons.photo_library_rounded,
        iconBg: const Color(0xFF1F242D),
        iconColor: const Color(0xFFFABB05),
        added: _enabledIds.contains('photos'),
        isMoreDots: true,
        onAction: () => _toggle('photos', 'صور جوجل'),
      ),
      const SizedBox(height: 18),
      _SectionHeader(title: 'التواصل والشبكات الاجتماعية'),
      _AppRow(
        id: 'whatsapp',
        title: 'WhatsApp',
        subtitle: 'يمكنك إرسال الرسائل أو إجراء المكالمات عبر...',
        icon: Icons.chat_rounded,
        iconBg: const Color(0xFF143322),
        iconColor: const Color(0xFF25D366),
        added: _enabledIds.contains('whatsapp'),
        isMoreDots: true,
        onAction: () => _toggle('whatsapp', 'WhatsApp'),
      ),
      _AppRow(
        id: 'contacts',
        title: 'جهات الاتصال',
        subtitle: 'احصل على رؤى واستجابات مخصصة بناءً...',
        icon: Icons.person_rounded,
        iconBg: const Color(0xFF142B47),
        iconColor: const Color(0xFF60A5FA),
        added: _enabledIds.contains('contacts'),
        isMoreDots: true,
        onAction: () => _toggle('contacts', 'جهات الاتصال'),
      ),
      const SizedBox(height: 18),
      _SectionHeader(title: 'الوسائط والبث'),
      _AppRow(
        id: 'play',
        title: 'Google Play',
        subtitle: 'Discover and purchase apps, games...',
        icon: Icons.play_arrow_rounded,
        iconBg: const Color(0xFF1F242D),
        iconColor: const Color(0xFF34A853),
        added: _enabledIds.contains('play'),
        isMoreDots: true,
        onAction: () => _toggle('play', 'Google Play'),
      ),
      _AppRow(
        id: 'yt_music',
        title: 'YouTube Music',
        subtitle: 'يمكنك البحث عن الأغاني والفنانين والقوائم...',
        icon: Icons.play_circle_filled_rounded,
        iconBg: const Color(0xFF381214),
        iconColor: const Color(0xFFFF0000),
        added: _enabledIds.contains('yt_music'),
        isMoreDots: true,
        onAction: () => _toggle('yt_music', 'YouTube Music'),
      ),
    ];
  }

  List<Widget> _buildConnectedAppsTab() {
    return [
      const Text(
        'التطبيقات المرتبطة',
        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 4),
      const Text(
        'ربط أدواتك يعني إنجاز المزيد',
        style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 14),
      ),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF141518),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Color(0xFF9AA0A6)),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'للاستفادة من مزايا الربط مع "صور Google"، يُرجى تعديل إعداداتك في "صور Google"',
                style: TextStyle(color: Color(0xFFE8EAED), fontSize: 13.5, height: 1.45),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      _SectionHeader(title: 'التطبيقات المثبّتة (١٣)'),
      _AppRow(
        id: 'workspace',
        title: 'Google Workspace',
        subtitle: 'توفّر لك الأداة إحصاءات مخصّصة من تطبيقاتك...',
        icon: Icons.workspaces_rounded,
        iconBg: const Color(0xFF1F242D),
        iconColor: const Color(0xFF4285F4),
        added: true,
        isMoreDots: true,
        onAction: () => _toggle('workspace', 'Google Workspace'),
      ),
      _AppRow(
        id: 'search',
        title: 'خدمات البحث',
        subtitle: 'احصل على رؤى مخصصة باستخدام بيانات البحث...',
        icon: Icons.search_rounded,
        iconBg: const Color(0xFF1F242D),
        iconColor: const Color(0xFF34A853),
        added: true,
        isMoreDots: true,
        onAction: () => _toggle('search', 'خدمات البحث'),
      ),
      _AppRow(
        id: 'photos',
        title: 'صور جوجل',
        subtitle: 'توفّر لك الأداة إحصاءات مخصّصة استناداً إلى...',
        icon: Icons.photo_library_rounded,
        iconBg: const Color(0xFF1F242D),
        iconColor: const Color(0xFFFABB05),
        added: true,
        isMoreDots: true,
        onAction: () => _toggle('photos', 'صور جوجل'),
      ),
      _AppRow(
        id: 'youtube',
        title: 'YouTube',
        subtitle: 'احصل على رؤى مخصصة بناءً على بياناتك...',
        icon: Icons.smart_display_rounded,
        iconBg: const Color(0xFF381214),
        iconColor: const Color(0xFFFF0000),
        added: true,
        isMoreDots: true,
        onAction: () => _toggle('youtube', 'YouTube'),
      ),
      const SizedBox(height: 18),
      _SectionHeader(title: 'كل التطبيقات (٩)'),
      _AppRow(
        id: 'custom_pack',
        title: 'حزمة ميزات "الذكاء المخصّص"',
        subtitle: 'ردود مخصّصة بانتظارك',
        icon: Icons.person_add_alt_1_rounded,
        iconBg: const Color(0xFFBAE6FD),
        iconColor: Colors.black,
        added: true,
        isMoreDots: true,
        onAction: () => _toggle('custom_pack', 'الذكاء المخصّص'),
      ),
      _AppRow(
        id: 'travel',
        title: 'التخطيط للسفر',
        subtitle: 'خطّط لعطلتك القادمة',
        icon: Icons.explore_rounded,
        iconBg: const Color(0xFFFF7043),
        iconColor: Colors.black,
        added: _enabledIds.contains('travel'),
        onAction: () => _toggle('travel', 'التخطيط للسفر'),
      ),
      _AppRow(
        id: 'org',
        title: 'مؤسسة',
        subtitle: 'طوّر مؤسستك الصغيرة',
        icon: Icons.store_mall_directory_rounded,
        iconBg: const Color(0xFFD0BCFF),
        iconColor: Colors.black,
        added: _enabledIds.contains('org'),
        onAction: () => _toggle('org', 'مؤسسة'),
      ),
      _AppRow(
        id: 'prod_pack',
        title: 'حزمة الإنتاجية',
        subtitle: 'اكتشف ما يستدعي انتباهك',
        icon: Icons.trending_up_rounded,
        iconBg: const Color(0xFFD9F99D),
        iconColor: Colors.black,
        added: _enabledIds.contains('prod_pack'),
        onAction: () => _toggle('prod_pack', 'حزمة الإنتاجية'),
      ),
    ];
  }

  List<Widget> _buildSkillsTab() {
    return [
      const Text(
        'المهارات',
        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500),
      ),
      const SizedBox(height: 4),
      const Text(
        'يمكنك إخبار ISHA بطريقتك المفضّلة لتنفيذ المهام',
        style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 14),
      ),
      const SizedBox(height: 20),
      _SectionHeader(title: 'كل المهارات (٥)'),
      _AppRow(
        id: 'style_match',
        title: 'مطابقة أسلوبك في الكتابة',
        subtitle: 'يتعلّم صوتك من كتاباتك الأصلية في تطبيقاتك...',
        icon: Icons.gesture_rounded,
        iconBg: const Color(0xFF202124),
        iconColor: Colors.white,
        added: _enabledIds.contains('style_match'),
        onAction: () {
          Navigator.pop(context);
          widget.onActivatePrompt('اكتب لي نصاً مطابقاً لأسلوبي الاحترافي');
        },
      ),
      _AppRow(
        id: 'energy',
        title: 'تركيز طاقتك',
        subtitle: 'تنظيم مهامك حسب مستوى طاقتك بدلاً من...',
        icon: Icons.track_changes_rounded,
        iconBg: const Color(0xFF202124),
        iconColor: Colors.white,
        added: _enabledIds.contains('energy'),
        onAction: () {
          Navigator.pop(context);
          widget.onActivatePrompt('نظّم مهامي حسب مستوى طاقتي');
        },
      ),
      _AppRow(
        id: 'perspectives',
        title: 'الحصول على المزيد من وجهات النظر',
        subtitle: 'الحصول على 3 إلى 5 وجهات نظر مختلفة ...',
        icon: Icons.local_florist_outlined,
        iconBg: const Color(0xFF202124),
        iconColor: Colors.white,
        added: _enabledIds.contains('perspectives'),
        onAction: () {
          Navigator.pop(context);
          widget.onActivatePrompt('قدّم لي 5 وجهات نظر مختلفة حول موضوعي');
        },
      ),
      _AppRow(
        id: 'ideas',
        title: 'إنشاء أفكار جديدة',
        subtitle: 'تحويل المحتوى الحالي إلى 5 أفكار إبداعية...',
        icon: Icons.lightbulb_outline_rounded,
        iconBg: const Color(0xFF202124),
        iconColor: Colors.white,
        added: _enabledIds.contains('ideas'),
        onAction: () {
          Navigator.pop(context);
          widget.onActivatePrompt('أعطني 5 أفكار جديدة مبتكرة');
        },
      ),
    ];
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1E1F23) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF9AA0A6),
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF9AA0A6),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right, color: Color(0xFF9AA0A6), size: 18),
        ],
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.added,
    required this.onAction,
    this.isMoreDots = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final bool added;
  final VoidCallback onAction;
  final bool isMoreDots;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onAction,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF9AA0A6),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              icon: Icon(
                isMoreDots
                    ? Icons.more_horiz
                    : (added ? Icons.check : Icons.add),
                color: added && !isMoreDots
                    ? const Color(0xFF4DA6FF)
                    : const Color(0xFFE8EAED),
                size: 22,
              ),
              onPressed: onAction,
            ),
          ],
        ),
      ),
    );
  }
}
