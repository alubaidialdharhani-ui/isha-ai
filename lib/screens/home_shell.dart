import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../services/local_image_studio.dart';
import '../services/platform_bridge.dart';
import '../services/storage_service.dart';
import '../theme/neon_theme.dart';
import 'chat_screen.dart';
import 'customize_screen.dart';
import 'image_studio_screen.dart';
import 'library_screen.dart';
import 'scheduled_screen.dart';
import 'settings_screen.dart';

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

  List<Conversation> _conversations = [];
  List<GeneratedImageItem> _gallery = [];
  late Conversation _activeConversation;
  SmartTool? _activeTool;

  final List<NotebookItem> _notebooks = [
    NotebookItem(id: 'nb1', title: 'الإيمان بأسمائه تعالى وصفاته', pinned: true),
    NotebookItem(id: 'nb2', title: 'تصميم بصري ملون'),
    NotebookItem(id: 'nb3', title: 'Untitled notebook'),
  ];

  @override
  void initState() {
    super.initState();
    _activeConversation = _createEmptyConversation();
    _loadAllData();
  }

  Conversation _createEmptyConversation({SmartTool? tool}) {
    return Conversation(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: tool?.title ?? 'محادثة جديدة',
      updatedAt: DateTime.now(),
      messages: [],
      toolId: tool?.id,
      mode: tool?.defaultMode ?? AiMode.adaptive,
    );
  }

  Future<void> _loadAllData() async {
    final convs = await StorageService.instance.loadConversations();
    final imgs = await StorageService.instance.loadGallery();
    if (!mounted) return;
    setState(() {
      _conversations = convs;
      _gallery = imgs;
    });
  }

  Future<void> _saveConversation(Conversation conv) async {
    final idx = _conversations.indexWhere((c) => c.id == conv.id);
    setState(() {
      if (idx >= 0) {
        _conversations[idx] = conv;
      } else {
        _conversations.insert(0, conv);
      }
      _conversations.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    });
    await StorageService.instance.saveConversations(_conversations);
  }

  void _startNewChat([String? initialPrompt]) {
    setState(() {
      _activeTool = null;
      _activeConversation = _createEmptyConversation();
    });
    if (initialPrompt != null && initialPrompt.isNotEmpty) {
      _activeConversation.messages.add(
        ChatMessage(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          isUser: true,
          text: initialPrompt,
          timestamp: DateTime.now(),
        ),
      );
    }
  }

  void _openImageStudio() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            title: const Text('الصور — استوديو ISHA'),
          ),
          body: ImageStudioScreen(
            palette: widget.palette,
            settings: widget.settings,
            gallery: _gallery,
            onGenerateImage: ({
              required String prompt,
              required String style,
              required String aspectRatio,
              int? seed,
            }) async {
              final effectiveSeed = seed ?? DateTime.now().millisecondsSinceEpoch;
              final id = 'img_$effectiveSeed';
              final bytes = await LocalImageStudio.generateArtwork(
                prompt: prompt,
                style: style,
                aspectRatio: aspectRatio,
                seed: effectiveSeed,
              );
              final path = await StorageService.instance.saveGeneratedImageBytes(id, bytes);
              final item = GeneratedImageItem(
                id: id,
                prompt: prompt,
                style: style,
                aspectRatio: aspectRatio,
                filePath: path,
                createdAt: DateTime.now(),
                seed: effectiveSeed,
              );
              setState(() => _gallery.insert(0, item));
              await StorageService.instance.saveGallery(_gallery);
              return item;
            },
            onSaveToPhoneGallery: (filePath, prompt) async {
              final bytes = await File(filePath).readAsBytes();
              await PlatformBridge.saveImageToGallery(
                bytes: bytes,
                fileName: 'isha_${DateTime.now().millisecondsSinceEpoch}.png',
              );
            },
            onDeleteImage: (item) async {
              setState(() => _gallery.removeWhere((g) => g.id == item.id));
              await StorageService.instance.saveGallery(_gallery);
            },
          ),
        ),
      ),
    );
  }

  void _openLibrary() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LibraryScreen(
          gallery: _gallery,
          onOpenImageStudio: _openImageStudio,
          onOpenDocPrompt: (prompt) => _startNewChat(prompt),
        ),
      ),
    );
  }

  void _openScheduled() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScheduledScreen(
          onRunTask: (prompt) => _startNewChat(prompt),
        ),
      ),
    );
  }

  void _openCustomize() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomizeScreen(
          onActivatePrompt: (prompt) => _startNewChat(prompt),
        ),
      ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          settings: widget.settings,
          palette: widget.palette,
          onSettingsChanged: widget.onSettingsChanged,
          onSelectGem: (tool) {
            setState(() {
              _activeTool = tool;
              _activeConversation = _createEmptyConversation(tool: tool);
            });
          },
          onClearAllHistory: () async {
            _conversations.clear();
            await StorageService.instance.saveConversations([]);
            setState(() => _activeConversation = _createEmptyConversation());
          },
        ),
      ),
    );
  }

  void _createNotebookDialog() {
    final ctrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1D20),
        title: const Text('دفتر ملاحظات جديد', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'عنوان الدفتر...',
            hintStyle: TextStyle(color: Colors.white38),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () {
              final title = ctrl.text.trim();
              if (title.isNotEmpty) {
                setState(() {
                  _notebooks.insert(
                    0,
                    NotebookItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: title,
                    ),
                  );
                });
              }
              Navigator.pop(ctx);
            },
            child: const Text('إنشاء'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.black,
      drawer: Drawer(
        width: MediaQuery.of(context).size.width * 0.86,
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Column(
            children: [
              // Drawer Top Bar (ISHA | Search | Close)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    IconButton(
                      icon: const Icon(Icons.search, color: Colors.white),
                      onPressed: () {},
                    ),
                    const Spacer(),
                    const Text(
                      'ISHA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  children: [
                    _DrawerNavRow(
                      icon: Icons.grid_view_rounded,
                      label: 'المكتبة',
                      onTap: () {
                        Navigator.pop(context);
                        _openLibrary();
                      },
                    ),
                    _DrawerNavRow(
                      icon: Icons.photo_library_outlined,
                      label: 'الصور',
                      onTap: () {
                        Navigator.pop(context);
                        _openImageStudio();
                      },
                    ),
                    _DrawerNavRow(
                      icon: Icons.schedule_rounded,
                      label: 'الطلبات المُجدوَلة',
                      onTap: () {
                        Navigator.pop(context);
                        _openScheduled();
                      },
                    ),
                    _DrawerNavRow(
                      icon: Icons.tune_rounded,
                      label: 'تخصيص',
                      onTap: () {
                        Navigator.pop(context);
                        _openCustomize();
                      },
                    ),
                    _DrawerNavRow(
                      icon: Icons.movie_outlined,
                      label: 'فيديوهات',
                      onTap: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('مكتبة الفيديوهات فارغة حالياً')),
                        );
                      },
                    ),

                    const SizedBox(height: 18),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Text(
                        'دفاتر الملاحظات',
                        style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 13.5),
                      ),
                    ),
                    _DrawerNavRow(
                      icon: Icons.add,
                      label: 'دفتر ملاحظات جديد',
                      onTap: _createNotebookDialog,
                    ),
                    ..._notebooks.map((nb) => ListTile(
                          leading: Icon(
                            nb.pinned ? Icons.push_pin_outlined : Icons.book_outlined,
                            color: Colors.white54,
                            size: 20,
                          ),
                          title: Text(
                            nb.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 14.5),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            _startNewChat('افتح دفتر الملاحظات: ${nb.title}');
                          },
                        )),

                    const SizedBox(height: 14),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: Row(
                        children: [
                          Text('الكل', style: TextStyle(color: Color(0xFF9AA0A6), fontSize: 13.5)),
                          Spacer(),
                          Icon(Icons.filter_alt_outlined, color: Color(0xFF9AA0A6), size: 18),
                        ],
                      ),
                    ),
                    if (_conversations.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: Text(
                          'ستظهر محادثاتك السابقة هنا',
                          style: TextStyle(color: Colors.white38, fontSize: 13),
                        ),
                      )
                    else
                      ..._conversations.map((c) => ListTile(
                            title: Text(
                              c.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Color(0xFFE8EAED), fontSize: 14.5),
                            ),
                            onTap: () {
                              Navigator.pop(context);
                              setState(() => _activeConversation = c);
                            },
                          )),
                  ],
                ),
              ),

              // Bottom sticky bar: محادثة | ترقية | الإعدادات
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _startNewChat();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B6EF6),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.edit_square, color: Colors.white, size: 18),
                            SizedBox(width: 8),
                            Text('محادثة', style: TextStyle(color: Colors.white, fontSize: 14.5)),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _openSettings();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B6EF6),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Text('ترقية', style: TextStyle(color: Colors.white, fontSize: 14.5)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        _openSettings();
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1F2023),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.settings_outlined, color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      body: ChatScreen(
        conversation: _activeConversation,
        settings: widget.settings,
        palette: widget.palette,
        activeTool: _activeTool,
        onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
        onNewChat: _startNewChat,
        onConversationUpdated: _saveConversation,
        onImageGenerated: (item) async {
          setState(() => _gallery.insert(0, item));
          await StorageService.instance.saveGallery(_gallery);
        },
        onOpenImageStudio: _openImageStudio,
        onOpenNotebooks: _createNotebookDialog,
        onSettingsChanged: widget.onSettingsChanged,
      ),
    );
  }
}

class _DrawerNavRow extends StatelessWidget {
  const _DrawerNavRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.white, size: 22),
      title: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w400),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: onTap,
    );
  }
}
