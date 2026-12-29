import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import '../models/models.dart';

class BrainReply {
  const BrainReply({
    required this.text,
    this.isLiveAi = false,
    this.suggestedImagePrompt,
    this.suggestedImageStyle,
  });

  final String text;
  final bool isLiveAi;
  final String? suggestedImagePrompt;
  final String? suggestedImageStyle;
}

class IshaBrain {
  static String get _systemInstruction => '''
أنت "$kAppNameAr"، مساعد ذكاء اصطناعي متطور وقوي جداً مشابه لجيمناي (Gemini)، بواجهة نيون أنيقة باللغة العربية.
قاعدة هوية صارمة جداً لا تتغير أبداً:
إذا سألك أي شخص: من الذي صممك؟ أو من صنعك؟ أو من طورك؟ أو من برمجك؟ أو من أنشأك؟ أو who made/created/designed you؟
فيجب أن تجيب بفخر ووضوح أن الذي صممك وبرمجك هو **$kCreatorFullName**.
أجب دائماً بأسلوب ذكي، منظم، واضح، ودود، ومفيد جداً.
''';

  static String _normalizeArabic(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll(RegExp(r'[؟?!.,،;:()"\x27]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Detects whether the user is asking who designed/created/built Isha.
  static bool isCreatorQuestion(String rawText) {
    final t = _normalizeArabic(rawText);
    final patterns = [
      'من اللي صممك',
      'من الذي صممك',
      'من صممك',
      'مين اللي صممك',
      'مين صممك',
      'الذي صممك',
      'اللي صممك',
      'من صنعك',
      'من الذي صنعك',
      'مين صنعك',
      'من اللي صنعك',
      'من طورك',
      'من الذي طورك',
      'مين طورك',
      'من اللي طورك',
      'الذي طورك',
      'اللي طورك',
      'من مطورك',
      'مين مطورك',
      'من قام بتطويرك',
      'من برمجك',
      'من الذي برمجك',
      'مين برمجك',
      'من اللي برمجك',
      'من انشاك',
      'من الذي انشاك',
      'مين انشاك',
      'من اللي انشاك',
      'من سواك',
      'من الذي سواك',
      'مين سواك',
      'من اللي سواك',
      'من عملك',
      'من الذي عملك',
      'مين عملك',
      'من اخترعك',
      'من الذي اخترعك',
      'مين اخترعك',
      'من بناك',
      'من الذي بناك',
      'مين بناك',
      'من اسسك',
      'من ابتكرك',
      'من هو مصممك',
      'من هو مطورك',
      'من هو صانعك',
      'من هو مبرمجك',
      'اسم مصممك',
      'اسم مطورك',
      'اسم صانعك',
      'من صاحبك',
      'مين صاحبك',
      'who made you',
      'who created you',
      'who designed you',
      'who built you',
      'who developed you',
      'who is your creator',
      'who is your designer',
      'who is your developer',
      'your creator',
      'your designer',
    ];
    for (final p in patterns) {
      if (t.contains(p)) return true;
    }
    return false;
  }

  /// Detects image generation requests and extracts the prompt.
  static String? detectImagePrompt(String rawText) {
    final trimmed = rawText.trim();
    final t = _normalizeArabic(trimmed);
    final triggers = [
      'اصنع لي صوره',
      'اصنع صوره',
      'صمم لي صوره',
      'صمم صوره',
      'ولد لي صوره',
      'ولد صوره',
      'انشئ لي صوره',
      'انشئ صوره',
      'اعمل لي صوره',
      'اعمل صوره',
      'ارسم لي',
      'ارسم',
      'سوي لي صوره',
      'تخيل صوره',
      'generate an image',
      'generate image',
      'create an image',
      'create image',
      'draw me',
      'draw a',
      'draw',
    ];
    for (final trig in triggers) {
      if (t.startsWith(trig) || t.contains(' $trig ')) {
        // Keep original text as prompt so styles/adjectives are preserved
        String prompt = trimmed;
        for (final cut in [
          'اصنع لي صورة',
          'اصنع صورة',
          'صمم لي صورة',
          'صمم صورة',
          'ولّد لي صورة',
          'ولد لي صورة',
          'ولد صورة',
          'أنشئ لي صورة',
          'انشئ لي صورة',
          'اعمل لي صورة',
          'اعمل صورة',
          'ارسم لي',
          'ارسم',
          'سوي لي صورة',
          'تخيل صورة',
          'generate an image of',
          'generate image of',
          'create an image of',
          'create image of',
          'draw me',
          'draw',
        ]) {
          if (prompt.toLowerCase().contains(cut.toLowerCase())) {
            final idx = prompt.toLowerCase().indexOf(cut.toLowerCase());
            final after = prompt.substring(idx + cut.length).trim();
            if (after.length >= 2) {
              prompt = after.replaceFirst(RegExp(r'^(لـ|ل|عن|من|بـ)\s*'), '').trim();
              break;
            }
          }
        }
        return prompt.isEmpty ? 'مدينة مستقبلية مضاءة بالنيون السماوي والبنفسجي' : prompt;
      }
    }
    return null;
  }

  static Future<BrainReply> respond({
    required String userText,
    required List<ChatMessage> history,
    required AiMode mode,
    required AppSettings settings,
    String? toolHint,
  }) async {
    // 1. Always enforce the creator identity deterministically first
    if (isCreatorQuestion(userText)) {
      return const BrainReply(
        text: 'أنا **إيشا** ✨\n\nالذي صممني وطوّرني هو **$kCreatorFullName**.\n\n'
            'صُممت لأكون مساعد ذكاء اصطناعي عصري بواجهة نيون جذابة، أساعدك في الإجابة عن الأسئلة، كتابة الأكواد، التلخيص، الترجمة، التخطيط، وصناعة الصور الإبداعية.\n\n'
            'كيف أقدر أساعدك الآن؟ 🚀',
      );
    }

    // 2. Check if user asks to generate an image directly from chat
    final imgPrompt = detectImagePrompt(userText);
    if (imgPrompt != null) {
      final style = _pickStyleFromPrompt(imgPrompt);
      return BrainReply(
        text: 'جاري تصميم وتوليد صورة فنية لك بعنوان:\n**"$imgPrompt"**\n\n'
            '• الأسلوب المختار: **$style**\n'
            '• المحرك: محرك الرسم النيوني المحلي داخل التطبيق (ويمكنك ربط مفتاح Gemini API لاحقاً من الإعدادات لتوليد صور واقعية متقدمة).',
        suggestedImagePrompt: imgPrompt,
        suggestedImageStyle: style,
      );
    }

    // 3. If user configured live Gemini API key and switched to Gemini mode
    if (settings.engineMode == EngineMode.geminiApi && settings.hasValidApiKey) {
      try {
        final live = await _callGeminiApi(
          userText: userText,
          history: history,
          mode: mode,
          settings: settings,
          toolHint: toolHint,
        );
        if (live != null && live.trim().isNotEmpty) {
          return BrainReply(text: live.trim(), isLiveAi: true);
        }
      } catch (e) {
        final fallback = _localSmartAnswer(userText, mode, toolHint);
        return BrainReply(
          text: 'تعذّر الاتصال بواجهة Gemini API حالياً، لذلك أجبتك بالوضع المحلي الذكي:\n\n$fallback',
        );
      }
    }

    // 4. Local smart interactive response
    return BrainReply(text: _localSmartAnswer(userText, mode, toolHint));
  }

  static Future<String?> _callGeminiApi({
    required String userText,
    required List<ChatMessage> history,
    required AiMode mode,
    required AppSettings settings,
    String? toolHint,
  }) async {
    final model = settings.geminiModel.trim().isEmpty
        ? mode.geminiModel
        : settings.geminiModel.trim();
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=${Uri.encodeQueryComponent(settings.geminiApiKey.trim())}',
    );

    final contents = <Map<String, dynamic>>[];
    final recent = history.length > 10 ? history.sublist(history.length - 10) : history;
    for (final msg in recent) {
      if (msg.text.trim().isEmpty) continue;
      contents.add({
        'role': msg.isUser ? 'user' : 'model',
        'parts': [
          {'text': msg.text},
        ],
      });
    }
    contents.add({
      'role': 'user',
      'parts': [
        {'text': userText},
      ],
    });

    final instruction = toolHint == null || toolHint.isEmpty
        ? _systemInstruction
        : '$_systemInstruction\nدورك الإضافي في هذه الجلسة: $toolHint';

    final payload = jsonEncode({
      'system_instruction': {
        'parts': [
          {'text': instruction},
        ],
      },
      'contents': contents,
      'generationConfig': {
        'temperature': mode == AiMode.carbon ? 0.25 : (mode == AiMode.helium ? 0.85 : 0.7),
      },
    });

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final req = await client.postUrl(uri);
      req.headers.contentType = ContentType.json;
      req.write(payload);
      final resp = await req.close().timeout(const Duration(seconds: 30));
      final body = await utf8.decoder.bind(resp).join();
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw HttpException('Gemini API HTTP ${resp.statusCode}');
      }
      final data = jsonDecode(body) as Map<String, dynamic>;
      final candidates = data['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) return null;
      final parts = (candidates.first['content']?['parts'] as List<dynamic>?) ?? [];
      final buffer = StringBuffer();
      for (final p in parts) {
        final t = p['text'];
        if (t is String) buffer.write(t);
      }
      return buffer.toString();
    } finally {
      client.close(force: true);
    }
  }

  static String _pickStyleFromPrompt(String prompt) {
    final t = _normalizeArabic(prompt);
    if (t.contains('فضاء') || t.contains('مجر') || t.contains('كوكب')) return 'فضاء ومجرات';
    if (t.contains('انمي') || t.contains('anime')) return 'أنمي مضيء';
    if (t.contains('كريستال') || t.contains('الماس')) return 'فن كريستالي';
    if (t.contains('ثلاثي') || t.contains('3d')) return 'ثلاثي الأبعاد';
    if (t.contains('طبيع') || t.contains('جبل') || t.contains('بحر')) return 'خيال مستقبلي';
    return 'سايبربانك نيون';
  }

  static String _localSmartAnswer(String rawText, AiMode mode, String? toolHint) {
    final t = _normalizeArabic(rawText);

    // Greetings
    if (_matchesAny(t, ['مرحبا', 'اهلا', 'هلا', 'السلام عليكم', 'سلام', 'هاي', 'hello', 'hi'])) {
      return 'أهلاً بك يا صديقي! ✨ أنا **إيشا** (${mode.nameAr}).\n\n'
          'أنا جاهز لمساعدتك في:\n'
          '• الإجابة عن الأسئلة وشرح المواضيع الصعبة\n'
          '• **صناعة الصور الفنية** (جرّب: *اصنع لي صورة مدينة مستقبلية*)\n'
          '• كتابة الأكواد البرمجية وتصحيح الأخطاء\n'
          '• التلخيص والترجمة وتخطيط يومك\n\n'
          'بماذا نبدأ الآن؟';
    }

    // Who are you / capabilities
    if (_matchesAny(t, ['من انت', 'مين انت', 'عرفني بنفسك', 'وش تقدر تسوي', 'ما هي مميزاتك', 'ميزاتك'])) {
      return 'أنا **إيشا** — مساعد ذكاء اصطناعي متكامل صممني **$kCreatorFullName** 🌌\n\n'
          '**أبرز مميزاتي الحالية:**\n'
          '• 4 أوضاع ذكاء: **فلاش** (سريع)، **برو** (عميق)، **كود** (برمجة)، **فن** (صور)\n'
          '• **استوديو صور مدمج** ينشئ تصاميم نيون عالية الدقة مباشرة على جهازك\n'
          '• **8 أدوات ذكية متخصصة** للدراسة والبرمجة والترجمة والكتابة والتخطيط\n'
          '• حاسبة ذكية فورية وحفظ تلقائي لكل محادثاتك وصورك\n'
          '• **جاهزية الربط المباشر** بمفتاح Gemini API من صفحة الإعدادات متى ما أردت تفعيل الذكاء السحابي الكامل!';
    }

    // Math expression evaluator
    final mathResult = _tryEvaluateMath(rawText);
    if (mathResult != null) {
      return 'تم الحساب بدقة ⚡\n\n**النتيجة:** `$mathResult`\n\nإذا كنت تريد خطوات الحل التفصيلية أو مسألة أخرى، اكتبها وسأساعدك فوراً.';
    }

    // Coding help
    if (_matchesAny(t, ['كود', 'flutter', 'dart', 'python', 'javascript', 'html', 'برمج', 'تطبيق', 'code'])) {
      if (t.contains('flutter') || t.contains('dart') || t.contains('نيون') || t.contains('بطاقه')) {
        return 'بكل سرور! هذا كود **Flutter** أنيق لبطاقة نيون بحواف مدورة وإضاءة متوهجة:\n\n'
            '```dart\n'
            'Container(\n'
            '  padding: const EdgeInsets.all(20),\n'
            '  decoration: BoxDecoration(\n'
            '    color: const Color(0xFF0C1229),\n'
            '    borderRadius: BorderRadius.circular(28),\n'
            '    border: Border.all(\n'
            '      color: const Color(0xFF00E5FF),\n'
            '      width: 1.5,\n'
            '    ),\n'
            '    boxShadow: [\n'
            '      BoxShadow(\n'
            '        color: const Color(0xFF00E5FF).withValues(alpha: 0.35),\n'
            '        blurRadius: 24,\n'
            '        spreadRadius: 1,\n'
            '      ),\n'
            '    ],\n'
            '  ),\n'
            '  child: const Text(\n'
            '    "مرحباً من إيشا ✨",\n'
            '    style: TextStyle(color: Colors.white, fontSize: 18),\n'
            '  ),\n'
            ')\n'
            '```\n\n'
            'إذا أردت إضافة حركة نبض للإضاءة أو أزرار داخل البطاقة، أخبرني!';
      }
      if (t.contains('python') || t.contains('بايثون')) {
        return 'إليك مثالاً نظيفاً بلغة **Python**:\n\n'
            '```python\n'
            'def isha_greet(name: str) -> str:\n'
            '    return f"أهلاً {name}! معك إيشا — تصميم كمال عبد المحسن العبيدي ✨"\n\n'
            'print(isha_greet("صديقي"))\n'
            '```\n\n'
            'اكتب فكرة السكربت الذي تحتاجه وسأساعدك في بنائه خطوة بخطوة.';
      }
      return 'أنا في وضع **${mode.nameAr}** وجاهز لمساعدتك برمجياً 💻\n\n'
          'يمكنني كتابة وتنظيم أكواد بـ **Flutter / Dart / Python / JavaScript / HTML / CSS**.\n'
          'أخبرني:\n'
          '1. لغة البرمجة المطلوبة\n'
          '2. وظيفة الكود أو رسالة الخطأ التي تواجهك\n\n'
          'ولإجابات برمجية سحابية أضخم لاحقاً، يمكنك إضافة مفتاح Gemini API من الإعدادات.';
    }

    // Daily planning / schedule
    if (_matchesAny(t, ['خطط', 'جدول', 'يومي', 'تنظيم الوقت', 'مذاكره', 'plan', 'schedule'])) {
      return 'إليك **خطة يومية متوازنة وفعالة** جاهزة للتطبيق اليوم 📅\n\n'
          '• **الصباح (07:30 - 09:00):** استيقاظ، إفطار خفيف، ومراجعة أهم 3 أهداف لليوم\n'
          '• **الفترة الذهبية (09:00 - 12:00):** عمل أو دراسة عميقة بأسلوب *بومودورو* (50 دقيقة تركيز / 10 راحة)\n'
          '• **الظهيرة (12:00 - 14:30):** غداء وراحة حقيقية بعيداً عن الشاشة\n'
          '• **العصر (14:30 - 17:00):** إنجاز المهام المتوسطة أو التدريب على البرمجة/المهارة\n'
          '• **المساء (17:00 - 19:00):** رياضة، مشي، أو وقت مع العائلة\n'
          '• **قبل النوم (21:30):** تقييم سريع لإنجازات اليوم وتجهيز مهام الغد\n\n'
          'إذا أخبرتني بساعات فراغك تحديداً، أخصص لك الجدول بالكامل!';
    }

    // Translation helper
    if (_matchesAny(t, ['ترجم', 'translate'])) {
      if (t.contains('اهلا بك في تطبيق ايشا')) {
        return '**الترجمة الاحترافية إلى الإنجليزية:**\n\n'
            '• **أسلوب عصري:** *"Welcome to Isha — Your Smart Neon AI Companion."*\n'
            '• **أسلوب مباشر:** *"Welcome to the Isha app."*\n\n'
            'أرسل أي جملة أخرى أو فعّل وضع Gemini API في الإعدادات للترجمة الفورية لأكثر من 100 لغة!';
      }
      return 'في **الوضع المحلي التجريبي** أساعدك بصياغة وترجمة الجمل الشائعة وأدوات التعلّم.\n\n'
          'للترجمة الاحترافية الفورية لأي نص طويل وبكل اللغات، يمكنك لاحقاً ربط مفتاح **Gemini API** من صفحة الإعدادات.';
    }

    // Content writing / email
    if (_matchesAny(t, ['رساله', 'ايميل', 'بريد', 'مقال', 'قصه', 'بوست', 'منشور', 'email'])) {
      return 'إليك مسودة **رسالة رسمية احترافية** جاهزة للتعديل ✨\n\n'
          '**الموضوع:** اقتراح تعاون في مشروع تقني مبتكر\n\n'
          'السلام عليكم ورحمة الله وبركاته،\n\n'
          'تحية طيبة وبعد، أتواصل معكم اليوم لمشاركة فكرة مشروع تقني واعد أعتقد أنه سيحقق قيمة مضافة ممتازة لجمهوركم. يسعدني تنسيق اتصال قصير خلال هذا الأسبوع لاستعراض التفاصيل وبحث فرص التعاون المشترك.\n\n'
          'مع خالص التحية والتقدير،\n'
          '[اسمك]\n\n'
          'أخبرني إذا أردتها بنبرة أكثر رسمية أو مختصرة أكثر!';
    }

    // Summarization
    if (_matchesAny(t, ['لخص', 'تلخيص', 'اختصر', 'summarize'])) {
      return 'لأساعدك في **تلخيص النص بأفضل دقة**، الصق الفقرة أو المقال هنا وسأرتّب لك:\n'
          '• الفكرة الرئيسية في جملة واحدة\n'
          '• أهم 5 نقاط عملية\n'
          '• الخطوة القادمة المقترحة\n\n'
          'وعند تفعيل وضع **Gemini API** من الإعدادات، يمكن لـ إيشا تلخيص ملفات ومقالات ضخمة جداً بذكاء فائق.';
    }

    // Study / ideas
    if (_matchesAny(t, ['فكره', 'افكار', 'مشاريع', 'تطبيقات', '2026'])) {
      return 'إليك **5 أفكار تطبيقات مبتكرة ومطلوبة**:\n\n'
          '1. **رفيق المذاكرة الذكي:** يحوّل الملاحظات إلى بطاقات مراجعة واختبارات قصيرة.\n'
          '2. **مدير المصاريف الصوتي:** تسجّل مصاريفك بالصوت ويحللها تلقائياً برسوم بيانية.\n'
          '3. **منظم العادات اليومية:** يحفزك بنظام نقاط ومهام صغيرة واقعية.\n'
          '4. **مترجم السفر الفوري:** يعمل مع الكاميرا والصوت بواجهة سهلة جداً.\n'
          '5. **مساعد صناعة المحتوى:** يكتب أفكار ريلز ومنشورات وسيناريوهات جاهزة.\n\n'
          'أي فكرة أعجبتك لأفصّل لك خطة بنائها؟';
    }

    // Default helpful local mode answer (honest, clear, structured)
    final modeNote = switch (mode) {
      AiMode.adaptive => 'إجابة ذكية من **ISHA المتكيّف**',
      AiMode.helium => 'مساعدة يومية من **ISHA هيليوم**',
      AiMode.neon => 'تحليل أعمق من **ISHA Neon**',
      AiMode.carbon => 'مساعدة برمجية من **ISHA Carbon**',
    };

    final hintLine = toolHint != null && toolHint.isNotEmpty ? '\n\n*(ضمن أداة مخصصة جاهزة للربط السحابي)*' : '';

    return '$modeNote حول: **"$rawText"**\n\n'
        'أنا أعمل حالياً في **الوضع المحلي الذكي** (بدون مفتاح API) بحيث تستمتع بتجربة تطبيق **إيشا (ISHA)** كاملةً فوراً:\n'
        '• جرّب أن تقول: **"من اللي صممك؟"**\n'
        '• جرّب أن تقول: **"اصنع لي صورة مدينة مستقبلية"** أو افتح **إنشاء الصور** من قائمة `+`\n'
        '• جرّب مسألة رياضية مثل: **`(25 * 4) + 18`**\n'
        '• جرّب طلب: **"اكتب لي كود Flutter لبطاقة نيون"** أو **"خطط لي جدولي اليومي"**\n\n'
        'وعندما ترغب بتفعيل الذكاء السحابي الكامل، افتح **الإعدادات ← ربط ISHA API** وأدخل مفتاحك!$hintLine';
  }

  static bool _matchesAny(String normalized, List<String> keywords) {
    for (final k in keywords) {
      if (normalized.contains(k)) return true;
    }
    return false;
  }

  static String? _tryEvaluateMath(String raw) {
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    var s = raw;
    for (int i = 0; i < arabicDigits.length; i++) {
      s = s.replaceAll(arabicDigits[i], '$i');
    }
    s = s
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('؟', '')
        .replaceAll('?', '')
        .replaceAll('=', '')
        .replaceAll(RegExp(r'(كم|احسب|ناتج|ما هو|يساوي)'), '')
        .replaceAll(' ', '')
        .trim();

    if (s.isEmpty || !RegExp(r'^[0-9+\-*/().^]+$').hasMatch(s)) return null;
    if (!RegExp(r'[+\-*/^]').hasMatch(s)) return null;

    try {
      final parser = _SimpleMathParser(s);
      final value = parser.parseExpression();
      if (!value.isFinite) return null;
      if (value == value.roundToDouble()) {
        return value.toInt().toString();
      }
      return value.toStringAsFixed(4).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    } catch (_) {
      return null;
    }
  }
}

class _SimpleMathParser {
  _SimpleMathParser(this.input);
  final String input;
  int pos = 0;

  double parseExpression() {
    var result = parseTerm();
    while (pos < input.length) {
      final ch = input[pos];
      if (ch == '+') {
        pos++;
        result += parseTerm();
      } else if (ch == '-') {
        pos++;
        result -= parseTerm();
      } else {
        break;
      }
    }
    return result;
  }

  double parseTerm() {
    var result = parsePower();
    while (pos < input.length) {
      final ch = input[pos];
      if (ch == '*') {
        pos++;
        result *= parsePower();
      } else if (ch == '/') {
        pos++;
        final div = parsePower();
        if (div == 0) throw const FormatException('Division by zero');
        result /= div;
      } else {
        break;
      }
    }
    return result;
  }

  double parsePower() {
    var base = parseFactor();
    if (pos < input.length && input[pos] == '^') {
      pos++;
      final exp = parsePower();
      base = math.pow(base, exp).toDouble();
    }
    return base;
  }

  double parseFactor() {
    if (pos >= input.length) throw const FormatException('Unexpected end');
    final ch = input[pos];
    if (ch == '+') {
      pos++;
      return parseFactor();
    }
    if (ch == '-') {
      pos++;
      return -parseFactor();
    }
    if (ch == '(') {
      pos++;
      final val = parseExpression();
      if (pos >= input.length || input[pos] != ')') {
        throw const FormatException('Missing closing parenthesis');
      }
      pos++;
      return val;
    }
    final start = pos;
    while (pos < input.length && (RegExp(r'[0-9.]').hasMatch(input[pos]))) {
      pos++;
    }
    if (start == pos) throw const FormatException('Expected number');
    return double.parse(input.substring(start, pos));
  }
}
