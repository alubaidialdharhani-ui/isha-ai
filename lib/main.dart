import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models/models.dart';
import 'screens/home_shell.dart';
import 'services/storage_service.dart';
import 'theme/neon_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF050816),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const IshaApp());
}

class IshaApp extends StatefulWidget {
  const IshaApp({super.key});

  @override
  State<IshaApp> createState() => _IshaAppState();
}

class _IshaAppState extends State<IshaApp> {
  AppSettings _settings = AppSettings();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final loaded = await StorageService.instance.loadSettings();
    if (!mounted) return;
    setState(() => _settings = loaded);
  }

  Future<void> _updateSettings(AppSettings updated) async {
    setState(() => _settings = updated);
    await StorageService.instance.saveSettings(updated);
  }

  @override
  Widget build(BuildContext context) {
    final palette = NeonPalette.fromId(_settings.paletteId);
    return MaterialApp(
      title: 'إيشا - Isha AI',
      debugShowCheckedModeBanner: false,
      theme: buildIshaTheme(palette),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: HomeShell(
        settings: _settings,
        palette: palette,
        onSettingsChanged: _updateSettings,
      ),
    );
  }
}
