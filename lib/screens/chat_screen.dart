import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/models.dart';
import '../services/isha_brain.dart';
import '../services/local_image_studio.dart';
import '../services/storage_service.dart';
import '../theme/neon_theme.dart';
import '../widgets/isha_animated_logo.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.conversation,
    required this.settings,
    required this.palette,
    required this.onOpenDrawer,
    required this.onNewChat,
    required this.onConversationUpdated,
    required this.onImageGenerated,
    required this.onOpenImageStudio,
    required this.onOpenNotebooks,
    required this.onSettingsChanged,
    this.activeTool,
  });

  final Conversation conversation;
  final AppSettings settings;
  final NeonPalette palette;
  final VoidCallback onOpenDrawer;
  final VoidCallback onNewChat;
  final ValueChanged<Conversation> onConversationUpdated;
  final ValueChanged<GeneratedImageItem> onImageGenerated;
  final VoidCallback onOpenImageStudio;
  final VoidCallback onOpenNotebooks;
  final ValueChanged<AppSettings> onSettingsChanged;
  final SmartTool? activeTool;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  bool _isSending = false;
  bool _isTaskMode = false; // محادثة vs مهمة
  String? _activePlusTool; // Canvas, Deep Research, التعلّم الموجّه

  @override
  void initState() {
    super.initState();
    _inputCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage([String? overrideText]) async {
    final text = (overrideText ?? _inputCtrl.text).trim();
    if (text.isEmpty || _isSending) return;
    if (widget.settings.hapticsEnabled) HapticFeedback.lightImpact();

    if (overrideText == null) _inputCtrl.clear();

    final conv = widget.conversation;
    final userMsg = ChatMessage(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      isUser: true,
      text: text,
      timestamp: DateTime.now(),
    );

    setState(() {
      conv.messages.add(userMsg);
      if (conv.title == 'محادثة جديدة' || conv.messages.length == 1) {
        conv.title = text.length > 32 ? '${text.substring(0, 32)}...' : text;
      }
      conv.updatedAt = DateTime.now();
      _isSending = true;
    });
    widget.onConversationUpdated(conv);
    _scrollToBottom();

    try {
      final hint = _activePlusTool ?? widget.activeTool?.systemHint;
      final reply = await IshaBrain.respond(
        userText: text,
        history: conv.messages,
        mode: conv.mode,
        settings: widget.settings,
        toolHint: hint,
      );

      String? imgPath;
      if (reply.suggestedImagePrompt != null) {
        final seed = DateTime.now().millisecondsSinceEpoch;
        final id = 'img_$seed';
        final style = reply.suggestedImageStyle ?? 'سايبربانك نيون';
        final bytes = await LocalImageStudio.generateArtwork(
          prompt: reply.suggestedImagePrompt!,
          style: style,
          aspectRatio: '1:1',
          seed: seed,
        );
        imgPath = await StorageService.instance.saveGeneratedImageBytes(id, bytes);
        widget.onImageGenerated(
          GeneratedImageItem(
            id: id,
            prompt: reply.suggestedImagePrompt!,
            style: style,
            aspectRatio: '1:1',
            filePath: imgPath,
            createdAt: DateTime.now(),
            seed: seed,
          ),
        );
      }

      if (!mounted) return;
      final aiMsg = ChatMessage(
        id: (DateTime.now().microsecondsSinceEpoch + 1).toString(),
        isUser: false,
        text: reply.text,
        timestamp: DateTime.now(),
        imagePath: imgPath,
        imagePrompt: reply.suggestedImagePrompt,
        imageStyle: reply.suggestedImageStyle,
        isLiveAi: reply.isLiveAi,
      );

      setState(() {
        conv.messages.add(aiMsg);
        conv.updatedAt = DateTime.now();
        _isSending = false;
      });
      widget.onConversationUpdated(conv);
      _scrollToBottom();
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSending = false);
    }
  }

  void _showModelSelector() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 76, left: 32, right: 32),
          child: Material(
            color: const Color(0xFF1B1C1E),
            borderRadius: BorderRadius.circular(24),
            elevation: 16,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: AiMode.values.map((mode) {
                  final selected = widget.conversation.mode == mode;
                  return InkWell(
                    onTap: () {
                      setState(() => widget.conversation.mode = mode);
                      widget.onConversationUpdated(widget.conversation);
                      Navigator.pop(ctx);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mode.nameAr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  mode.subtitleAr,
                                  style: const TextStyle(
                                    color: Color(0xFF9AA0A6),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            selected ? Icons.check_rounded : Icons.lock_open_rounded,
                            color: selected ? Colors.white : const Color(0xFF9AA0A6),
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showUpgradeSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF18191C),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const IshaAnimatedLogo(size: 64, animate: false),
              const SizedBox(height: 14),
              const Text(
                'ترقية ISHA المتقدم',
                style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text(
                'استمتع بأقوى نماذج ISHA، تحليل أعمق (Neon)، وبرمجة متقدمة (Carbon) عبر ربط مفتاح API من الإعدادات، أو استمر بالوضع المحلي المجاني.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 13.5, height: 1.5),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1A73E8),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('متابعة باستخدام ISHA', style: TextStyle(fontSize: 15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPlusSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF18191C),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                // Horizontal scrollable quick tiles (الصور، الكاميرا، الملفات، Google Drive، دفاتر الملاحظات، خريطة)
                SizedBox(
                  height: 92,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _PlusQuickTile(
                        icon: Icons.add_photo_alternate_outlined,
                        label: 'الصور',
                        onTap: () {
                          Navigator.pop(ctx);
                          widget.onOpenImageStudio();
                        },
                      ),
                      _PlusQuickTile(
                        icon: Icons.camera_alt_outlined,
                        label: 'الكاميرا',
                        onTap: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('الكاميرا جاهزة لالتقاط الصور')),
                          );
                        },
                      ),
                      _PlusQuickTile(
                        icon: Icons.attach_file_rounded,
                        label: 'الملفات',
                        onTap: () {
                          Navigator.pop(ctx);
                          _inputCtrl.text = 'لخّص لي هذا المستند: ';
                        },
                      ),
                      _PlusQuickTile(
                        icon: Icons.add_to_drive_outlined,
                        label: 'Google Drive',
                        onTap: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم التحقق من Google Drive')),
                          );
                        },
                      ),
                      _PlusQuickTile(
                        icon: Icons.book_outlined,
                        label: 'دفاتر\nالملاحظات',
                        onTap: () {
                          Navigator.pop(ctx);
                          widget.onOpenNotebooks();
                        },
                      ),
                      _PlusQuickTile(
                        icon: Icons.map_outlined,
                        label: 'خريطة',
                        onTap: () {
                          Navigator.pop(ctx);
                          _inputCtrl.text = 'اقترح لي خطة سفر وأماكن قريبة من ';
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                _PlusMenuItem(
                  icon: Icons.palette_outlined,
                  title: 'إنشاء الصور',
                  subtitle: 'إنشاء الصور وتعديلها',
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onOpenImageStudio();
                  },
                ),
                _PlusMenuItem(
                  icon: Icons.movie_creation_outlined,
                  title: 'فيديو',
                  subtitle: 'إنشاء الفيديوهات مع Veo',
                  badge: 'ترقية',
                  onTap: () {
                    Navigator.pop(ctx);
                    _showUpgradeSheet();
                  },
                ),
                _PlusMenuItem(
                  icon: Icons.music_note_outlined,
                  title: 'إنشاء الموسيقى',
                  subtitle: 'إنشاء مقاطع صوتية',
                  onTap: () {
                    Navigator.pop(ctx);
                    _sendMessage('اقترح لي لحناً موسيقياً هادئاً للتركيز');
                  },
                ),
                _PlusMenuItem(
                  icon: Icons.note_add_outlined,
                  title: 'Canvas',
                  subtitle: 'الترميز أو الكتابة أو إنشاء الشرائح',
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _activePlusTool = 'وضع Canvas للكتابة والبرمجة');
                    _inputCtrl.text = 'اكتب لي كود Flutter لبطاقة أنيقة';
                  },
                ),
                _PlusMenuItem(
                  icon: Icons.science_outlined,
                  title: 'Deep Research',
                  subtitle: 'احصل على تقارير مفصلة',
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() {
                      _activePlusTool = 'وضع البحث العميق Deep Research';
                      widget.conversation.mode = AiMode.neon;
                    });
                  },
                ),
                _PlusMenuItem(
                  icon: Icons.menu_book_outlined,
                  title: 'التعلّم الموجّه',
                  subtitle: 'يمكنك الحصول على مساعدة تفصيلية',
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _activePlusTool = 'وضع التعلّم الموجّه خطوة بخطوة');
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Icon(Icons.person_add_alt_outlined, color: Colors.white70),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'الذكاء المخصّص',
                                  style: TextStyle(color: Colors.white, fontSize: 15),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2B2D31),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'Labs',
                                    style: TextStyle(color: Colors.white70, fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                            const Text(
                              'تخصيص المحادثة إذا كان ذلك مفيداً',
                              style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: widget.settings.customIntelligenceLabs,
                        activeTrackColor: const Color(0xFF2B5CE7),
                        onChanged: (v) {
                          widget.settings.customIntelligenceLabs = v;
                          widget.onSettingsChanged(widget.settings);
                          setModal(() {});
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openLiveOverlay() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.black,
      isScrollControlled: true,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.55,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF000000), Color(0xFF071636)],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const IshaAnimatedLogo(size: 110),
            const SizedBox(height: 20),
            const Text(
              'ISHA Live',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'جاهز للاستماع والتحدث معك...',
              style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 14),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  heroTag: 'live_close',
                  backgroundColor: const Color(0xFF2B2D31),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Icon(Icons.close, color: Colors.white),
                ),
                const SizedBox(width: 24),
                FloatingActionButton(
                  heroTag: 'live_ask',
                  backgroundColor: const Color(0xFF2B5CE7),
                  onPressed: () {
                    Navigator.pop(ctx);
                    _sendMessage('مرحباً إيشا، من الذي صممك؟');
                  },
                  child: const Icon(Icons.mic, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final conv = widget.conversation;
    final hasMessages = conv.messages.isNotEmpty;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0.0, 0.72, 1.0],
          colors: [Color(0xFF000000), Color(0xFF01040D), Color(0xFF040D24)],
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Top bar matching screenshot plft99.png
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.drag_handle_rounded, color: Colors.white, size: 28),
                    onPressed: widget.onOpenDrawer,
                  ),
                  GestureDetector(
                    onTap: _showModelSelector,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ISHA ${conv.mode.shortAr}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_note_rounded, color: Colors.white70, size: 24),
                    tooltip: 'محادثة جديدة',
                    onPressed: widget.onNewChat,
                  ),
                  GestureDetector(
                    onTap: _showUpgradeSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F3B82),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'ترقية',
                        style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: const Color(0xFF182238),
                    backgroundImage: const AssetImage('assets/images/isha_logo.png'),
                  ),
                  const SizedBox(width: 4),
                ],
              ),
            ),

            // Active tool chip if selected
            if (_activePlusTool != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Chip(
                  backgroundColor: const Color(0xFF1B1C1E),
                  label: Text(_activePlusTool!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  deleteIcon: const Icon(Icons.close, size: 16, color: Colors.white54),
                  onDeleted: () => setState(() => _activePlusTool = null),
                ),
              ),

            // Main Content: Welcome State OR Chat List
            Expanded(
              child: !hasMessages
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const IshaAnimatedLogo(size: 104),
                            const SizedBox(height: 20),
                            Text(
                              _isTaskMode
                                  ? 'مرحباً ${widget.settings.userName}، ما هي الخطوة التالية؟'
                                  : 'من أين نبدأ؟',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 27,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: conv.messages.length + (_isSending ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (_isSending && index == conv.messages.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                IshaAnimatedLogo(size: 28),
                                SizedBox(width: 12),
                                Text('يفكّر ISHA...', style: TextStyle(color: Color(0xFF9AA0A6))),
                              ],
                            ),
                          );
                        }
                        final msg = conv.messages[index];
                        return _MessageTile(
                          message: msg,
                          onCopy: () {
                            Clipboard.setData(ClipboardData(text: msg.text));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم نسخ النص')),
                            );
                          },
                        );
                      },
                    ),
            ),

            // Disclaimer when in chat (matching bpgzhy.png)
            if (hasMessages)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'ISHA هو نموذج ذكاء اصطناعي وقد ينتج عنه أخطاء.',
                  style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 11.5),
                ),
              ),

            // Mode toggle pills: محادثة | مهمة (matching plft99.png)
            if (!hasMessages)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _BottomModePill(
                      label: 'محادثة',
                      selected: !_isTaskMode,
                      onTap: () => setState(() => _isTaskMode = false),
                    ),
                    const SizedBox(width: 16),
                    _BottomModePill(
                      label: 'مهمة',
                      selected: _isTaskMode,
                      onTap: () => setState(() => _isTaskMode = true),
                    ),
                  ],
                ),
              ),

            // Bottom Input Bar: [+ | اسأل ISHA | mic | Live]
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1B1E),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.add, color: Colors.white, size: 26),
                      onPressed: _showPlusSheet,
                    ),
                    Expanded(
                      child: TextField(
                        controller: _inputCtrl,
                        minLines: 1,
                        maxLines: 4,
                        style: const TextStyle(color: Colors.white, fontSize: 15.5),
                        decoration: InputDecoration(
                          hintText: _isTaskMode ? 'صف المهمة لـ ISHA' : 'اسأل ISHA',
                          hintStyle: const TextStyle(color: Color(0xFF9AA0A6), fontSize: 15.5),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                        ),
                        onSubmitted: (_) => _sendMessage(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.mic_none_rounded, color: Colors.white70, size: 24),
                      onPressed: _openLiveOverlay,
                    ),
                    const SizedBox(width: 2),
                    GestureDetector(
                      onTap: _inputCtrl.text.trim().isNotEmpty ? () => _sendMessage() : _openLiveOverlay,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Color(0xFF23429C),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _inputCtrl.text.trim().isNotEmpty
                              ? Icons.arrow_upward_rounded
                              : Icons.graphic_eq_rounded,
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

class _BottomModePill extends StatelessWidget {
  const _BottomModePill({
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1E2025) : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? Colors.white12 : Colors.transparent,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : const Color(0xFF9AA0A6),
            fontSize: 14,
            fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _PlusQuickTile extends StatelessWidget {
  const _PlusQuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 102,
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF232428),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 26),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 12.5, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlusMenuItem extends StatelessWidget {
  const _PlusMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.white70, size: 24),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF9AA0A6), fontSize: 12)),
                ],
              ),
            ),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF2B2D31),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(badge!, style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ),
          ],
        ),
      ),
    );
  }
}

class _MessageTile extends StatelessWidget {
  const _MessageTile({
    required this.message,
    required this.onCopy,
  });

  final ChatMessage message;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14, left: 42),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1F2126),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            message.text,
            style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IshaAnimatedLogo(size: 28, animate: false),
              const SizedBox(width: 8),
              const Text(
                'ISHA',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (message.imagePath != null && File(message.imagePath!).existsSync())
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.file(
                  File(message.imagePath!),
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          SelectableText(
            message.text,
            style: const TextStyle(color: Color(0xFFE8EAED), fontSize: 15, height: 1.6),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.thumb_up_outlined, color: Color(0xFF9AA0A6), size: 18),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.thumb_down_outlined, color: Color(0xFF9AA0A6), size: 18),
                onPressed: () {},
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded, color: Color(0xFF9AA0A6), size: 18),
                onPressed: onCopy,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
