import '../theme/neon_theme.dart';

enum AiMode {
  flash(
    id: 'flash',
    nameAr: 'إيشا فلاش',
    shortAr: 'فلاش',
    subtitleAr: 'إجابات سريعة وذكية يومياً',
    geminiModel: 'gemini-2.5-flash',
  ),
  pro(
    id: 'pro',
    nameAr: 'إيشا برو',
    shortAr: 'برو',
    subtitleAr: 'تحليل عميق وتفكير منظم',
    geminiModel: 'gemini-2.5-pro',
  ),
  code(
    id: 'code',
    nameAr: 'إيشا كود',
    shortAr: 'كود',
    subtitleAr: 'برمجة، تصحيح أخطاء ومشاريع',
    geminiModel: 'gemini-2.5-pro',
  ),
  art(
    id: 'art',
    nameAr: 'إيشا فن',
    shortAr: 'فن',
    subtitleAr: 'صناعة صور وأفكار إبداعية',
    geminiModel: 'gemini-2.5-flash',
  );

  const AiMode({
    required this.id,
    required this.nameAr,
    required this.shortAr,
    required this.subtitleAr,
    required this.geminiModel,
  });

  final String id;
  final String nameAr;
  final String shortAr;
  final String subtitleAr;
  final String geminiModel;

  static AiMode fromId(String? id) {
    return AiMode.values.firstWhere(
      (m) => m.id == id,
      orElse: () => AiMode.flash,
    );
  }
}

enum EngineMode { local, geminiApi }

enum MessageReaction { none, liked, disliked }

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.imagePath,
    this.imagePrompt,
    this.imageStyle,
    this.isLiveAi = false,
    this.reaction = MessageReaction.none,
    this.attachmentLabel,
  });

  final String id;
  final bool isUser;
  String text;
  final DateTime timestamp;
  final String? imagePath;
  final String? imagePrompt;
  final String? imageStyle;
  final bool isLiveAi;
  MessageReaction reaction;
  final String? attachmentLabel;

  Map<String, dynamic> toJson() => {
        'id': id,
        'isUser': isUser,
        'text': text,
        'timestamp': timestamp.toIso8601String(),
        'imagePath': imagePath,
        'imagePrompt': imagePrompt,
        'imageStyle': imageStyle,
        'isLiveAi': isLiveAi,
        'reaction': reaction.name,
        'attachmentLabel': attachmentLabel,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
        isUser: json['isUser'] as bool? ?? false,
        text: json['text'] as String? ?? '',
        timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
        imagePath: json['imagePath'] as String?,
        imagePrompt: json['imagePrompt'] as String?,
        imageStyle: json['imageStyle'] as String?,
        isLiveAi: json['isLiveAi'] as bool? ?? false,
        reaction: MessageReaction.values.firstWhere(
          (r) => r.name == json['reaction'],
          orElse: () => MessageReaction.none,
        ),
        attachmentLabel: json['attachmentLabel'] as String?,
      );
}

class Conversation {
  Conversation({
    required this.id,
    required this.title,
    required this.updatedAt,
    required this.messages,
    this.toolId,
    this.mode = AiMode.flash,
  });

  final String id;
  String title;
  DateTime updatedAt;
  final List<ChatMessage> messages;
  final String? toolId;
  AiMode mode;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'updatedAt': updatedAt.toIso8601String(),
        'messages': messages.map((m) => m.toJson()).toList(),
        'toolId': toolId,
        'mode': mode.id,
      };

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: json['title'] as String? ?? 'محادثة جديدة',
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
        messages: (json['messages'] as List<dynamic>? ?? [])
            .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        toolId: json['toolId'] as String?,
        mode: AiMode.fromId(json['mode'] as String?),
      );
}

class GeneratedImageItem {
  const GeneratedImageItem({
    required this.id,
    required this.prompt,
    required this.style,
    required this.aspectRatio,
    required this.filePath,
    required this.createdAt,
    required this.seed,
  });

  final String id;
  final String prompt;
  final String style;
  final String aspectRatio;
  final String filePath;
  final DateTime createdAt;
  final int seed;

  Map<String, dynamic> toJson() => {
        'id': id,
        'prompt': prompt,
        'style': style,
        'aspectRatio': aspectRatio,
        'filePath': filePath,
        'createdAt': createdAt.toIso8601String(),
        'seed': seed,
      };

  factory GeneratedImageItem.fromJson(Map<String, dynamic> json) => GeneratedImageItem(
        id: json['id'] as String? ?? '',
        prompt: json['prompt'] as String? ?? '',
        style: json['style'] as String? ?? 'سايبربانك نيون',
        aspectRatio: json['aspectRatio'] as String? ?? '1:1',
        filePath: json['filePath'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
        seed: json['seed'] as int? ?? 1,
      );
}

class SmartTool {
  const SmartTool({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.starterPrompt,
    required this.systemHint,
    required this.defaultMode,
    required this.iconCode,
    required this.colorIndex,
  });

  final String id;
  final String title;
  final String subtitle;
  final String starterPrompt;
  final String systemHint;
  final AiMode defaultMode;
  final String iconCode;
  final int colorIndex;
}

class AppSettings {
  AppSettings({
    this.engineMode = EngineMode.local,
    this.geminiApiKey = '',
    this.geminiModel = 'gemini-2.5-flash',
    this.paletteId = NeonPaletteId.cyanPurple,
    this.glowIntensity = 0.85,
    this.hapticsEnabled = true,
    this.typingAnimation = true,
  });

  EngineMode engineMode;
  String geminiApiKey;
  String geminiModel;
  NeonPaletteId paletteId;
  double glowIntensity;
  bool hapticsEnabled;
  bool typingAnimation;

  bool get hasValidApiKey => geminiApiKey.trim().length > 10;

  Map<String, dynamic> toJson() => {
        'engineMode': engineMode.name,
        'geminiApiKey': geminiApiKey,
        'geminiModel': geminiModel,
        'paletteId': paletteId.name,
        'glowIntensity': glowIntensity,
        'hapticsEnabled': hapticsEnabled,
        'typingAnimation': typingAnimation,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        engineMode: EngineMode.values.firstWhere(
          (e) => e.name == json['engineMode'],
          orElse: () => EngineMode.local,
        ),
        geminiApiKey: json['geminiApiKey'] as String? ?? '',
        geminiModel: json['geminiModel'] as String? ?? 'gemini-2.5-flash',
        paletteId: NeonPaletteId.values.firstWhere(
          (p) => p.name == json['paletteId'],
          orElse: () => NeonPaletteId.cyanPurple,
        ),
        glowIntensity: (json['glowIntensity'] as num?)?.toDouble() ?? 0.85,
        hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
        typingAnimation: json['typingAnimation'] as bool? ?? true,
      );
}

const String kCreatorFullName = 'كمال عبد المحسن العبيدي';
const String kAppNameAr = 'إيشا';

const List<SmartTool> kSmartTools = [
  SmartTool(
    id: 'study',
    title: 'مساعد الدراسة',
    subtitle: 'شرح مبسط، أسئلة اختبار، وخطط مذاكرة ذكية',
    starterPrompt: 'اشرح لي موضوعاً صعباً بطريقة سهلة وممتعة مع أسئلة مراجعة',
    systemHint: 'أنت مساعد دراسي ذكي تشرح المفاهيم ببساطة وتضع أسئلة مراجعة.',
    defaultMode: AiMode.pro,
    iconCode: 'school',
    colorIndex: 0,
  ),
  SmartTool(
    id: 'coder',
    title: 'المبرمج المحترف',
    subtitle: 'كتابة كود، تحليل الأخطاء، وهندسة المشاريع',
    starterPrompt: 'اكتب لي كود Flutter لبطاقة نيون أنيقة بحواف مدورة',
    systemHint: 'أنت مهندس برمجيات خبير تكتب أكواداً نظيفة مع شرح موجز.',
    defaultMode: AiMode.code,
    iconCode: 'code',
    colorIndex: 1,
  ),
  SmartTool(
    id: 'translator',
    title: 'المترجم الفوري',
    subtitle: 'ترجمة احترافية طبيعية بين العربية والإنجليزية وغيرها',
    starterPrompt: 'ترجم هذه الجملة إلى الإنجليزية بأسلوب احترافي: أهلاً بك في تطبيق إيشا',
    systemHint: 'أنت مترجم محترف تقدم ترجمة دقيقة بأسلوب طبيعي.',
    defaultMode: AiMode.flash,
    iconCode: 'translate',
    colorIndex: 2,
  ),
  SmartTool(
    id: 'writer',
    title: 'كاتب المحتوى',
    subtitle: 'رسائل رسمية، منشورات، قصص، وسكربتات إبداعية',
    starterPrompt: 'اكتب لي رسالة بريد إلكتروني رسمية ومقنعة لطلب تعاون في مشروع تقني',
    systemHint: 'أنت كاتب محتوى مبدع تصيغ النصوص بوضوح وجاذبية.',
    defaultMode: AiMode.flash,
    iconCode: 'edit',
    colorIndex: 0,
  ),
  SmartTool(
    id: 'summarizer',
    title: 'المحلل والملخّص',
    subtitle: 'تحويل النصوص الطويلة إلى نقاط مركزة ومفيدة',
    starterPrompt: 'لخّص لي هذا النص في 5 نقاط رئيسية واضحة',
    systemHint: 'أنت خبير تلخيص وتحليل تستخرج الأفكار الجوهرية بدقة.',
    defaultMode: AiMode.pro,
    iconCode: 'summarize',
    colorIndex: 1,
  ),
  SmartTool(
    id: 'planner',
    title: 'مخطط الأهداف واليوم',
    subtitle: 'جداول يومية، إدارة الوقت، وبناء العادات الناجحة',
    starterPrompt: 'خطط لي جدولي اليومي بين الدراسة والرياضة وتعلم البرمجة',
    systemHint: 'أنت مستشار إنتاجية ترتب الجداول والأولويات بشكل عملي.',
    defaultMode: AiMode.flash,
    iconCode: 'calendar',
    colorIndex: 2,
  ),
  SmartTool(
    id: 'prompts',
    title: 'خبير الأوصاف الفنية',
    subtitle: 'تحويل فكرتك إلى وصف احترافي لتوليد صور مبهرة',
    starterPrompt: 'اكتب لي وصفاً فنياً مذهلاً لصورة مدينة مستقبلية مضاءة بالنيون',
    systemHint: 'أنت خبير برومبتات فنية تصيغ أوصافاً غنية بالتفاصيل والإضاءة.',
    defaultMode: AiMode.art,
    iconCode: 'sparkles',
    colorIndex: 0,
  ),
  SmartTool(
    id: 'brainstorm',
    title: 'مولّد الأفكار',
    subtitle: 'أفكار مشاريع، تطبيقات، ومحتوى مبتكر خارج الصندوق',
    starterPrompt: 'أعطني 5 أفكار تطبيقات مبتكرة ومطلوبة في عام 2026',
    systemHint: 'أنت مبدع استراتيجي تقدم أفكاراً أصلية وقابلة للتنفيذ.',
    defaultMode: AiMode.pro,
    iconCode: 'bulb',
    colorIndex: 1,
  ),
];
