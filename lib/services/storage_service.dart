import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../models/models.dart';
import 'platform_bridge.dart';

class StorageService {
  StorageService._();

  static final StorageService instance = StorageService._();

  Directory? _baseDir;

  Future<Directory> _ensureBaseDir() async {
    if (_baseDir != null) return _baseDir!;
    final nativePath = await PlatformBridge.getFilesDir();
    final path = nativePath ?? '${Directory.systemTemp.path}/isha_ai';
    final dir = Directory(path);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    _baseDir = dir;
    return dir;
  }

  Future<File> _file(String name) async {
    final dir = await _ensureBaseDir();
    return File('${dir.path}/$name');
  }

  Future<String> saveGeneratedImageBytes(String id, Uint8List bytes) async {
    final dir = await _ensureBaseDir();
    final imagesDir = Directory('${dir.path}/gallery');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    final file = File('${imagesDir.path}/$id.png');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<AppSettings> loadSettings() async {
    try {
      final file = await _file('settings.json');
      if (!await file.exists()) return AppSettings();
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map) {
        return AppSettings.fromJson(Map<String, dynamic>.from(decoded));
      }
    } catch (_) {}
    return AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    try {
      final file = await _file('settings.json');
      await file.writeAsString(jsonEncode(settings.toJson()), flush: true);
    } catch (_) {}
  }

  Future<List<Conversation>> loadConversations() async {
    try {
      final file = await _file('conversations.json');
      if (!await file.exists()) return [];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is List) {
        return decoded
            .map((e) => Conversation.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      }
    } catch (_) {}
    return [];
  }

  Future<void> saveConversations(List<Conversation> conversations) async {
    try {
      final file = await _file('conversations.json');
      final encoded = jsonEncode(conversations.map((c) => c.toJson()).toList());
      await file.writeAsString(encoded, flush: true);
    } catch (_) {}
  }

  Future<List<GeneratedImageItem>> loadGallery() async {
    try {
      final file = await _file('gallery.json');
      if (!await file.exists()) return [];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is List) {
        final items = decoded
            .map((e) => GeneratedImageItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .where((item) => item.filePath.isNotEmpty)
            .toList();
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return items;
      }
    } catch (_) {}
    return [];
  }

  Future<void> saveGallery(List<GeneratedImageItem> items) async {
    try {
      final file = await _file('gallery.json');
      await file.writeAsString(
        jsonEncode(items.map((i) => i.toJson()).toList()),
        flush: true,
      );
    } catch (_) {}
  }

  Future<void> clearGalleryFiles() async {
    try {
      final dir = await _ensureBaseDir();
      final imagesDir = Directory('${dir.path}/gallery');
      if (await imagesDir.exists()) {
        await imagesDir.delete(recursive: true);
      }
      final file = await _file('gallery.json');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
