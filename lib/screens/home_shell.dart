import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/isha_brain.dart';
import '../services/local_image_studio.dart';
import '../services/platform_bridge.dart';
import '../services/storage_service.dart';
import '../theme/neon_theme.dart';
import '../widgets/neon_widgets.dart';
import 'chat_screen.dart';
import 'image_studio_screen.dart';
import 'settings_screen.dart';
import 'tools_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.settings,
    required this.palette,
    required this.onSettingsChanged,
  });

  final AppSettings settings;
  final NeonPalette palette;
  final ValueChanged<AppSettings> onSettingsChanged;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final StorageService _storage = StorageService.instance;

  int _tabIndex = 0;
  bool _isGenerating = false;
  List<Conversation> _conversations = [];
  List<GeneratedImageItem> _gallery = [];
  late Conversation _activeConversation;

  @override
  void initState() {
    super.initState();
    _activeConversation = _createEmptyConversation();
    _loadPersistedData();
  }

  Conversation _createEmptyConversation({
    AiMode mode = AiMode.flash,
    String? toolId,
    String title = 'محادثة جديدة',
  }) {
    return Conversation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      updatedAt: DateTime.now(),
      messages: [],
      mode: mode,
      toolId: toolId,
    );
  }

  Future<void> _loadPersistedData() async {
    final loadedChats = await _storage.loadConversations();
    final loadedGallery = await _storage.loadGallery();
    if (!mounted) return;
    setState(() {
      _conversations = loadedChats;
      _gallery = loadedGallery;
      if (_conversations.isNotEmpty) {
        _activeConversation = _conversations.first;
      }
    });
  }

  Future<void> _persistConversations() async {
    if (_activeConversation.messages.isNotEmpty) {
      _conversations.removeWhere((c) => c.id == _activeConversation.id);
      _conversations.insert(0, _activeConversation);
    }
    await _storage.saveConversations(_conversations);
  }

  Future<void> _handleSendMessage(
    String text, {
    String? attachmentLabel,
  }) async {
    if (text.trim().isEmpty || _isGenerating) return;

    final userMsg = ChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      isUser: true,
      text: text.trim(),
      timestamp: DateTime.now(),
      attachmentLabel: attachmentLabel,
    );

    setState(() {
      if (_activeConversation.messages.isEmpty) {
        _activeConversation.title = text.trim().length > 28
            ? '${text.trim().substring(0, 28)}...'
            : text.trim();
      }
      _activeConversation.messages.add(userMsg);
      _activeConversation.updatedAt = DateTime.now();
      _isGenerating = true;
    });

    final toolHint = _activeConversation.toolId == null
        ? null
        : kSmartTools
            .firstWhere(
              (t) => t.id == _activeConversation.toolId,
              orElse: () => kSmartTools.first,
            )
            .systemHint;

    // Brief natural feel pause for local responses
    if (widget.settings.engineMode == EngineMode.local ||
        !widget.settings.hasValidApiKey) {
      await Future<void>.delayed(const Duration(milliseconds: 420));
    }

    final reply = await IshaBrain.respond(
      userText: text.trim(),
      history: _activeConversation.messages
          .sublist(0, _activeConversation.messages.length - 1),
      mode: _activeConversation.mode,
      settings: widget.settings,
      toolHint: toolHint,
    );

    String? generatedPath;
    if (reply.suggestedImagePrompt != null) {
      final item = await _generateAndStoreImage(
        prompt: reply.suggestedImagePrompt!,
        style: reply.suggestedImageStyle ?? LocalImageStudio.styles.first,
        aspectRatio: '1:1',
      );
      generatedPath = item?.filePath;
    }

    final aiMsg = ChatMessage(
      id: 'a_${DateTime.now().microsecondsSinceEpoch}',
      isUser: false,
      text: reply.text,
      timestamp: DateTime.now(),
      imagePath: generatedPath,
      imagePrompt: reply.suggestedImagePrompt,
      imageStyle: reply.suggestedImageStyle,
      isLiveAi: reply.isLiveAi,
    );

    if (!mounted) return;
    setState(() {
      _activeConversation.messages.add(aiMsg);
      _activeConversation.updatedAt = DateTime.now();
      _isGenerating = false;
    });
    await _persistConversations();
  }

  Future<void> _handleRegenerate() async {
    if (_isGenerating || _activeConversation.messages.isEmpty) return;
    final lastUserIndex =
        _activeConversation.messages.lastIndexWhere((m) => m.isUser);
    if (lastUserIndex == -1) return;
    final lastPrompt = _activeConversation.messages[lastUserIndex].text;
    setState(() {
      if (!_activeConversation.messages.last.isUser) {
        _activeConversation.messages.removeLast();
      }
      _activeConversation.messages.removeAt(lastUserIndex);
    });
    await _handleSendMessage(lastPrompt);
  }

  Future<GeneratedImageItem?> _generateAndStoreImage({
    required String prompt,
    required String style,
    required String aspectRatio,
    int? seed,
  }) async {
    try {
      final effectiveSeed =
          seed ?? (DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF);
      final bytes = await LocalImageStudio.generateArtwork(
        prompt: prompt,
        style: style,
        aspectRatio: aspectRatio,
        seed: effectiveSeed,
      );
      final id = 'img_${DateTime.now().millisecondsSinceEpoch}';
      final path = await _storage.saveGeneratedImageBytes(id, bytes);
      final item = GeneratedImageItem(
        id: id,
        prompt: prompt,
        style: style,
        aspectRatio: aspectRatio,
        filePath: path,
        createdAt: DateTime.now(),
        seed: effectiveSeed,
      );
      if (mounted) {
        setState(() => _gallery.insert(0, item));
      } else {
        _gallery.insert(0, item);
      }
      await _storage.saveGallery(_gallery);
      return item;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('حدث خطأ أثناء صناعة الصورة، حاول مرة أخرى')),
        );
      }
      return null;
    }
  }

  Future<void> _saveToPhoneGallery(String filePath, String prompt) async {
    final file = File(filePath);
    if (!await file.exists()) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر العثور على ملف الصورة')),
      );
      return;
    }
    final bytes = await file.readAsBytes();
    final safeName = 'isha_${DateTime.now().millisecondsSinceEpoch}.png';
    final ok = await PlatformBridge.saveImageToGallery(
      bytes: bytes,
      fileName: safeName,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'تم حفظ الصورة في معرض جهازك بنجاح 🎉'
              : 'تم حفظ الصورة داخل معرض تطبيق إيشا (تصدير الجهاز متاح على أندرويد)',
        ),
      ),
    );
  }

  Future<void> _deleteGalleryImage(GeneratedImageItem item) async {
    try {
      final f = File(item.filePath);
      if (await f.exists()) await f.delete();
    } catch (_) {}
    setState(() => _gallery.removeWhere((g) => g.id == item.id));
    await _storage.saveGallery(_gallery);
  }

  void _startNewChat({AiMode? mode, String? toolId, String? title}) {
    setState(() {
      _activeConversation = _createEmptyConversation(
        mode: mode ?? _activeConversation.mode,
        toolId: toolId,
        title: title ?? 'محادثة جديدة',
      );
      _tabIndex = 0;
    });
  }

  Future<void> _selectTool(SmartTool tool) async {
    _startNewChat(
      mode: tool.defaultMode,
      toolId: tool.id,
      title: tool.title,
    );
    await _handleSendMessage(tool.starterPrompt);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;

    return Scaffold(
      key: _scaffoldKey,
      drawer: _buildHistoryDrawer(),
      body: NeonBackground(
        palette: p,
        glowIntensity: widget.settings.glowIntensity,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: IndexedStack(
                  index: _tabIndex,
                  children: [
                    ChatScreen(
                      palette: p,
                      settings: widget.settings,
                      conversation: _activeConversation,
                      isGenerating: _isGenerating,
                      onSendMessage: _handleSendMessage,
                      onRegenerate: _handleRegenerate,
                      onChangeMode: (mode) {
                        setState(() => _activeConversation.mode = mode);
                        _persistConversations();
                      },
                      onNewChat: () => _startNewChat(),
                      onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
                      onOpenImageStudio: () => setState(() => _tabIndex = 1),
                      onSaveGalleryImage: _saveToPhoneGallery,
                      onReactionChanged: (_) => _persistConversations(),
                    ),
                    ImageStudioScreen(
                      palette: p,
                      settings: widget.settings,
                      gallery: _gallery,
                      onGenerateImage: _generateAndStoreImage,
                      onSaveToPhoneGallery: _saveToPhoneGallery,
                      onDeleteImage: _deleteGalleryImage,
                    ),
                    ToolsScreen(
                      palette: p,
                      settings: widget.settings,
                      onSelectTool: _selectTool,
                    ),
                    SettingsScreen(
                      palette: p,
                      settings: widget.settings,
                      onSettingsChanged: widget.onSettingsChanged,
                      onClearAllChats: () async {
                        setState(() {
                          _conversations.clear();
                          _activeConversation = _createEmptyConversation();
                        });
                        await _storage.saveConversations([]);
                      },
                      onClearGallery: () async {
                        await _storage.clearGalleryFiles();
                        setState(() => _gallery.clear());
                      },
                    ),
                  ],
                ),
              ),
              _buildFloatingNavBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingNavBar() {
    final p = widget.palette;
    final items = const [
      _NavItem(icon: Icons.chat_bubble_rounded, label: 'محادثة'),
      _NavItem(icon: Icons.auto_awesome_rounded, label: 'الصور'),
      _NavItem(icon: Icons.grid_view_rounded, label: 'الأدوات'),
      _NavItem(icon: Icons.tune_rounded, label: 'الإعدادات'),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: p.surface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: p.primary.withValues(alpha: 0.28),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: p.primary.withValues(alpha: 0.14 * widget.settings.glowIntensity),
                blurRadius: 20,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final selected = _tabIndex == i;
              final item = items[i];
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _tabIndex = i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: selected ? p.buttonGradient : null,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: p.primary.withValues(alpha: 0.35),
                                blurRadius: 12,
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          size: 20,
                          color: selected ? Colors.white : Colors.white54,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                            color: selected ? Colors.white : Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryDrawer() {
    final p = widget.palette;
    return Drawer(
      backgroundColor: p.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(left: Radius.circular(30)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  NeonMiniSpark(palette: p, size: 36),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'إيشا AI',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                        ),
                        Text(
                          kCreatorFullName,
                          style: TextStyle(fontSize: 11.5, color: Colors.white60),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              NeonPillButton(
                palette: p,
                icon: Icons.add_rounded,
                label: 'محادثة جديدة',
                onPressed: () {
                  Navigator.pop(context);
                  _startNewChat();
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'المحادثات السابقة',
                style: TextStyle(fontSize: 13, color: Colors.white54, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _conversations.isEmpty
                    ? const Center(
                        child: Text(
                          'لا توجد محادثات محفوظة بعد',
                          style: TextStyle(color: Colors.white38, fontSize: 13),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _conversations.length,
                        itemBuilder: (ctx, i) {
                          final conv = _conversations[i];
                          final active = conv.id == _activeConversation.id;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: NeonCard(
                              palette: p,
                              radius: 20,
                              glowIntensity: active ? 0.65 : 0.1,
                              borderColor: active ? p.primary : Colors.white12,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              onTap: () {
                                Navigator.pop(context);
                                setState(() {
                                  _activeConversation = conv;
                                  _tabIndex = 0;
                                });
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 16,
                                    color: active ? p.primary : Colors.white54,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      conv.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 13.5),
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.close_rounded, size: 16, color: Colors.white38),
                                    onPressed: () async {
                                      setState(() {
                                        _conversations.removeWhere((c) => c.id == conv.id);
                                        if (_activeConversation.id == conv.id) {
                                          _activeConversation = _conversations.isNotEmpty
                                              ? _conversations.first
                                              : _createEmptyConversation();
                                        }
                                      });
                                      await _storage.saveConversations(_conversations);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});
  final IconData icon;
  final String label;
}
