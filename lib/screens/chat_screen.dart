import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/platform_bridge.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.palette,
    required this.settings,
    required this.conversation,
    required this.isGenerating,
    required this.onSendMessage,
    required this.onRegenerate,
    required this.onChangeMode,
    required this.onNewChat,
    required this.onOpenDrawer,
    required this.onOpenImageStudio,
    required this.onSaveGalleryImage,
    required this.onReactionChanged,
  });

  final NeonPalette palette;
  final AppSettings settings;
  final Conversation conversation;
  final bool isGenerating;
  final Future<void> Function(String text, {String? attachmentLabel}) onSendMessage;
  final Future<void> Function() onRegenerate;
  final ValueChanged<AiMode> onChangeMode;
  final VoidCallback onNewChat;
  final VoidCallback onOpenDrawer;
  final VoidCallback onOpenImageStudio;
  final Future<void> Function(String filePath, String prompt) onSaveGalleryImage;
  final ValueChanged<ChatMessage> onReactionChanged;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  String? _attachmentLabel;

  static const List<_QuickPrompt> _quickPrompts = [
    _QuickPrompt(label: 'من اللي صممك؟', icon: Icons.person_outline_rounded),
    _QuickPrompt(label: 'اصنع لي صورة مدينة مستقبلية مضاءة بالنيون', icon: Icons.auto_awesome_rounded),
    _QuickPrompt(label: 'اكتب لي كود Flutter لبطاقة نيون', icon: Icons.code_rounded),
    _QuickPrompt(label: 'خطط لي جدولي اليومي بذكاء', icon: Icons.calendar_today_rounded),
    _QuickPrompt(label: 'احسب (48 × 12) + 250', icon: Icons.calculate_rounded),
    _QuickPrompt(label: 'أعطني 5 أفكار تطبيقات مبتكرة', icon: Icons.lightbulb_outline_rounded),
  ];

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.conversation.messages.length != oldWidget.conversation.messages.length ||
        widget.isGenerating != oldWidget.isGenerating) {
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _submit([String? preset]) async {
    final text = (preset ?? _inputController.text).trim();
    if (text.isEmpty || widget.isGenerating) return;
    if (widget.settings.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
    final attachment = _attachmentLabel;
    _inputController.clear();
    setState(() => _attachmentLabel = null);
    await widget.onSendMessage(text, attachmentLabel: attachment);
    _scrollToBottom();
  }

  void _showModeSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: widget.palette.surface,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'اختر وضع ذكاء إيشا',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                ...AiMode.values.map((mode) {
                  final selected = widget.conversation.mode == mode;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: NeonCard(
                      palette: widget.palette,
                      glowIntensity: selected ? widget.settings.glowIntensity : 0.2,
                      borderColor: selected ? widget.palette.primary : Colors.white24,
                      radius: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      onTap: () {
                        widget.onChangeMode(mode);
                        Navigator.pop(ctx);
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: selected ? widget.palette.brandGradient : null,
                              color: selected ? null : Colors.white10,
                            ),
                            child: Icon(
                              _modeIcon(mode),
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  mode.nameAr,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  mode.subtitleAr,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (selected)
                            Icon(Icons.check_circle_rounded, color: widget.palette.primary),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAttachmentSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: widget.palette.surface,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'إرفاق أو أمر سريع',
                  style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _AttachTile(
                        palette: widget.palette,
                        icon: Icons.image_outlined,
                        label: 'صناعة صورة',
                        onTap: () {
                          Navigator.pop(ctx);
                          widget.onOpenImageStudio();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AttachTile(
                        palette: widget.palette,
                        icon: Icons.description_outlined,
                        label: 'تلخيص نص',
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _attachmentLabel = 'وضع تلخيص نص');
                          _inputController.text = 'لخّص لي هذا النص: ';
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _AttachTile(
                        palette: widget.palette,
                        icon: Icons.code_rounded,
                        label: 'مراجعة كود',
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _attachmentLabel = 'سياق برمجي');
                          _inputController.text = 'اكتب لي كود ';
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showVoiceModal() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: widget.palette.surface,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NeonOrb(
                  palette: widget.palette,
                  size: 108,
                  glowIntensity: widget.settings.glowIntensity,
                ),
                const SizedBox(height: 12),
                const Text(
                  'الإدخال الصوتي الذكي',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                const Text(
                  'في الوضع المحلي التجريبي اختر أمراً صوتياً سريعاً لتجربة التفاعل، أو اكتب رسالتك مباشرة:',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.5, color: Colors.white70),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _QuickVoiceChip(
                      palette: widget.palette,
                      text: 'من اللي صممك؟',
                      onTap: () {
                        Navigator.pop(ctx);
                        _submit('من اللي صممك؟');
                      },
                    ),
                    _QuickVoiceChip(
                      palette: widget.palette,
                      text: 'اصنع لي صورة فضاء ومجرات نيون',
                      onTap: () {
                        Navigator.pop(ctx);
                        _submit('اصنع لي صورة فضاء ومجرات نيون');
                      },
                    ),
                    _QuickVoiceChip(
                      palette: widget.palette,
                      text: 'عرفني بنفسك',
                      onTap: () {
                        Navigator.pop(ctx);
                        _submit('عرفني بنفسك');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _modeIcon(AiMode mode) {
    switch (mode) {
      case AiMode.flash:
        return Icons.bolt_rounded;
      case AiMode.pro:
        return Icons.psychology_rounded;
      case AiMode.code:
        return Icons.code_rounded;
      case AiMode.art:
        return Icons.palette_rounded;
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final hasMessages = widget.conversation.messages.isNotEmpty;

    return Column(
      children: [
        // Top Header Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: Row(
            children: [
              _CircleIconBtn(
                palette: p,
                icon: Icons.menu_rounded,
                tooltip: 'سجل المحادثات',
                onTap: widget.onOpenDrawer,
              ),
              const SizedBox(width: 10),
              // Center Gemini-like Mode Pill
              Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: _showModeSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        color: p.surfaceElevated.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: p.primary.withValues(alpha: 0.42),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: p.primary.withValues(alpha: 0.18 * widget.settings.glowIntensity),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NeonMiniSpark(palette: p, size: 22),
                          const SizedBox(width: 8),
                          Text(
                            widget.conversation.mode.nameAr,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.keyboard_arrow_down_rounded, color: p.primary, size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _CircleIconBtn(
                palette: p,
                icon: Icons.add_comment_rounded,
                tooltip: 'محادثة جديدة',
                onTap: widget.onNewChat,
              ),
            ],
          ),
        ),

        // Main Chat Content
        Expanded(
          child: hasMessages ? _buildMessagesList() : _buildWelcomeHero(),
        ),

        // Input Composer
        _buildComposer(),
      ],
    );
  }

  Widget _buildWelcomeHero() {
    final p = widget.palette;
    final isLive = widget.settings.engineMode == EngineMode.geminiApi &&
        widget.settings.hasValidApiKey;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        children: [
          NeonOrb(
            palette: p,
            size: 132,
            glowIntensity: widget.settings.glowIntensity,
          ),
          const SizedBox(height: 6),
          ShaderMask(
            shaderCallback: (bounds) => p.brandGradient.createShader(bounds),
            child: const Text(
              'أهلاً بك في إيشا',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'مساعدك الذكي في الأسئلة، البرمجة، وصناعة الصور\nبتصميم $kCreatorFullName',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: (isLive ? const Color(0xFF00FFA3) : p.primary).withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: (isLive ? const Color(0xFF00FFA3) : p.primary).withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isLive ? Icons.cloud_done_rounded : Icons.offline_bolt_rounded,
                  size: 15,
                  color: isLive ? const Color(0xFF00FFA3) : p.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  isLive
                      ? 'متصل بـ Gemini API (${widget.settings.geminiModel})'
                      : 'الوضع المحلي التجريبي • جاهز للربط لاحقاً',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isLive ? const Color(0xFF00FFA3) : p.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.68,
            ),
            itemCount: _quickPrompts.length,
            itemBuilder: (ctx, i) {
              final qp = _quickPrompts[i];
              return NeonCard(
                palette: p,
                glowIntensity: widget.settings.glowIntensity * 0.65,
                radius: 22,
                padding: const EdgeInsets.all(14),
                borderColor: i.isEven ? p.primary : p.accent,
                onTap: () => _submit(qp.label),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: (i.isEven ? p.primary : p.accent).withValues(alpha: 0.16),
                      ),
                      child: Icon(
                        qp.icon,
                        size: 17,
                        color: i.isEven ? p.primary : p.accent,
                      ),
                    ),
                    Text(
                      qp.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF1F5FF),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    final msgs = widget.conversation.messages;
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: msgs.length + (widget.isGenerating ? 1 : 0),
      itemBuilder: (ctx, i) {
        if (i == msgs.length) {
          return _buildThinkingBubble();
        }
        final msg = msgs[i];
        return msg.isUser
            ? _buildUserBubble(msg)
            : _buildAiBubble(msg, isLast: i == msgs.length - 1);
      },
    );
  }

  Widget _buildUserBubble(ChatMessage msg) {
    final p = widget.palette;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14, left: 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              p.secondary.withValues(alpha: 0.85),
              p.surfaceElevated,
            ],
          ),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(26),
            topRight: Radius.circular(26),
            bottomLeft: Radius.circular(26),
            bottomRight: Radius.circular(8),
          ),
          border: Border.all(
            color: p.primary.withValues(alpha: 0.40),
            width: 1.1,
          ),
          boxShadow: [
            BoxShadow(
              color: p.secondary.withValues(alpha: 0.22 * widget.settings.glowIntensity),
              blurRadius: 14,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (msg.attachmentLabel != null)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  msg.attachmentLabel!,
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ),
            SelectableText(
              msg.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiBubble(ChatMessage msg, {required bool isLast}) {
    final p = widget.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18, right: 2, left: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeonMiniSpark(palette: p, size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NeonCard(
                  palette: p,
                  glowIntensity: widget.settings.glowIntensity * 0.55,
                  radius: 26,
                  borderColor: msg.isLiveAi ? const Color(0xFF00FFA3) : p.primary,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (msg.text.isNotEmpty)
                        NeonRichText(text: msg.text, palette: p),
                      if (msg.imagePath != null && File(msg.imagePath!).existsSync()) ...[
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.file(
                            File(msg.imagePath!),
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            NeonPillButton(
                              palette: p,
                              compact: true,
                              icon: Icons.download_rounded,
                              label: 'حفظ بالمعرض',
                              onPressed: () => widget.onSaveGalleryImage(
                                msg.imagePath!,
                                msg.imagePrompt ?? 'صورة إيشا',
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton.filledTonal(
                              onPressed: () => PlatformBridge.shareImage(
                                msg.imagePath!,
                                text: msg.imagePrompt,
                              ),
                              icon: const Icon(Icons.share_rounded, size: 18),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _ActionMiniBtn(
                      icon: Icons.copy_rounded,
                      tooltip: 'نسخ',
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: msg.text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ الرد ✅')),
                        );
                      },
                    ),
                    _ActionMiniBtn(
                      icon: Icons.thumb_up_rounded,
                      color: msg.reaction == MessageReaction.liked ? p.primary : Colors.white54,
                      tooltip: 'أعجبني',
                      onTap: () {
                        msg.reaction = msg.reaction == MessageReaction.liked
                            ? MessageReaction.none
                            : MessageReaction.liked;
                        widget.onReactionChanged(msg);
                        setState(() {});
                      },
                    ),
                    _ActionMiniBtn(
                      icon: Icons.thumb_down_rounded,
                      color: msg.reaction == MessageReaction.disliked ? p.accent : Colors.white54,
                      tooltip: 'لم يعجبني',
                      onTap: () {
                        msg.reaction = msg.reaction == MessageReaction.disliked
                            ? MessageReaction.none
                            : MessageReaction.disliked;
                        widget.onReactionChanged(msg);
                        setState(() {});
                      },
                    ),
                    _ActionMiniBtn(
                      icon: Icons.share_rounded,
                      tooltip: 'مشاركة',
                      onTap: () => PlatformBridge.shareText(msg.text),
                    ),
                    if (isLast && !widget.isGenerating)
                      _ActionMiniBtn(
                        icon: Icons.refresh_rounded,
                        tooltip: 'إعادة التوليد',
                        onTap: widget.onRegenerate,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThinkingBubble() {
    final p = widget.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          NeonOrb(palette: p, size: 38, glowIntensity: widget.settings.glowIntensity),
          const SizedBox(width: 10),
          NeonCard(
            palette: p,
            radius: 24,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: p.primary),
                ),
                const SizedBox(width: 10),
                const Text(
                  'إيشا يفكّر الآن...',
                  style: TextStyle(fontSize: 13.5, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComposer() {
    final p = widget.palette;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_attachmentLabel != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6, right: 8),
                child: Chip(
                  backgroundColor: p.surfaceElevated,
                  side: BorderSide(color: p.primary.withValues(alpha: 0.45)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  label: Text(_attachmentLabel!, style: const TextStyle(fontSize: 12)),
                  onDeleted: () => setState(() => _attachmentLabel = null),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: p.surfaceElevated.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: p.primary.withValues(alpha: 0.48),
                  width: 1.3,
                ),
                boxShadow: [
                  BoxShadow(
                    color: p.primary.withValues(alpha: 0.22 * widget.settings.glowIntensity),
                    blurRadius: 20,
                    spreadRadius: 0.5,
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: _showAttachmentSheet,
                    icon: Icon(Icons.add_circle_outline_rounded, color: p.primary),
                    tooltip: 'أدوات سريعة',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submit(),
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      decoration: const InputDecoration(
                        hintText: 'اسأل إيشا أو اطلب صناعة صورة...',
                        hintStyle: TextStyle(color: Colors.white38, fontSize: 14),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _showVoiceModal,
                    icon: const Icon(Icons.mic_rounded, color: Colors.white70),
                    tooltip: 'صوت',
                  ),
                  const SizedBox(width: 2),
                  GestureDetector(
                    onTap: widget.isGenerating ? null : () => _submit(),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: p.buttonGradient,
                        boxShadow: [
                          BoxShadow(
                            color: p.primary.withValues(alpha: 0.42),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: Icon(
                        widget.isGenerating ? Icons.hourglass_top_rounded : Icons.arrow_upward_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickPrompt {
  const _QuickPrompt({required this.label, required this.icon});
  final String label;
  final IconData icon;
}

class _CircleIconBtn extends StatelessWidget {
  const _CircleIconBtn({
    required this.palette,
    required this.icon,
    required this.onTap,
    required this.tooltip,
  });

  final NeonPalette palette;
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: palette.surfaceElevated.withValues(alpha: 0.8),
            border: Border.all(color: palette.primary.withValues(alpha: 0.25)),
          ),
          child: Icon(icon, color: Colors.white, size: 21),
        ),
      ),
    );
  }
}

class _ActionMiniBtn extends StatelessWidget {
  const _ActionMiniBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = Colors.white54,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon, size: 17, color: color),
    );
  }
}

class _AttachTile extends StatelessWidget {
  const _AttachTile({
    required this.palette,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final NeonPalette palette;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NeonCard(
      palette: palette,
      radius: 22,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: palette.primary, size: 26),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _QuickVoiceChip extends StatelessWidget {
  const _QuickVoiceChip({
    required this.palette,
    required this.text,
    required this.onTap,
  });

  final NeonPalette palette;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      backgroundColor: palette.surfaceElevated,
      side: BorderSide(color: palette.primary.withValues(alpha: 0.45)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      label: Text(text, style: const TextStyle(fontSize: 13)),
      onPressed: onTap,
    );
  }
}
