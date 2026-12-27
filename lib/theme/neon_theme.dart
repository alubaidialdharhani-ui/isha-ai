import 'package:material_ui/material_ui.dart';

enum NeonPaletteId { cyanPurple, emeraldCyan, roseViolet }

class NeonPalette {
  const NeonPalette({
    required this.id,
    required this.nameAr,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
  });

  final NeonPaletteId id;
  final String nameAr;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color background;
  final Color surface;
  final Color surfaceElevated;

  LinearGradient get brandGradient => LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [primary, secondary, accent],
      );

  LinearGradient get buttonGradient => LinearGradient(
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
        colors: [primary, secondary],
      );

  static const NeonPalette cyanPurple = NeonPalette(
    id: NeonPaletteId.cyanPurple,
    nameAr: 'سماوي وبنفسجي نيون',
    primary: Color(0xFF00E5FF),
    secondary: Color(0xFF7C3AED),
    accent: Color(0xFFA855F7),
    background: Color(0xFF050816),
    surface: Color(0xFF0C1229),
    surfaceElevated: Color(0xFF131B3A),
  );

  static const NeonPalette emeraldCyan = NeonPalette(
    id: NeonPaletteId.emeraldCyan,
    nameAr: 'زمردي وسماوي نيون',
    primary: Color(0xFF00FFA3),
    secondary: Color(0xFF00C2FF),
    accent: Color(0xFF38BDF8),
    background: Color(0xFF041011),
    surface: Color(0xFF081F22),
    surfaceElevated: Color(0xFF0E2C30),
  );

  static const NeonPalette roseViolet = NeonPalette(
    id: NeonPaletteId.roseViolet,
    nameAr: 'وردي وأرجواني نيون',
    primary: Color(0xFFFF3CAC),
    secondary: Color(0xFF784BA0),
    accent: Color(0xFF2B86C5),
    background: Color(0xFF0E0515),
    surface: Color(0xFF1A0D27),
    surfaceElevated: Color(0xFF261438),
  );

  static List<NeonPalette> get all => [cyanPurple, emeraldCyan, roseViolet];

  static NeonPalette fromId(NeonPaletteId id) {
    return all.firstWhere((p) => p.id == id, orElse: () => cyanPurple);
  }
}

ThemeData buildIshaTheme(NeonPalette palette) {
  final scheme = ColorScheme.dark(
    primary: palette.primary,
    secondary: palette.secondary,
    tertiary: palette.accent,
    surface: palette.surface,
    onPrimary: const Color(0xFF030712),
    onSecondary: Colors.white,
    onSurface: const Color(0xFFF3F6FF),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    splashColor: palette.primary.withValues(alpha: 0.14),
    highlightColor: palette.secondary.withValues(alpha: 0.10),
    cardTheme: CardThemeData(
      color: palette.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surfaceElevated.withValues(alpha: 0.85),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(26),
        borderSide: BorderSide(color: palette.primary.withValues(alpha: 0.28)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(26),
        borderSide: BorderSide(color: palette.primary.withValues(alpha: 0.22)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(26),
        borderSide: BorderSide(color: palette.primary, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.surfaceElevated,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      behavior: SnackBarBehavior.floating,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        color: Color(0xFFF8FAFF),
        letterSpacing: -0.3,
      ),
      headlineMedium: TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        color: Color(0xFFF3F6FF),
      ),
      titleLarge: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        color: Color(0xFFF3F6FF),
      ),
      titleMedium: TextStyle(
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        color: Color(0xFFEAF0FF),
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        height: 1.6,
        color: Color(0xFFE6ECFA),
      ),
      bodyMedium: TextStyle(
        fontSize: 13.5,
        height: 1.55,
        color: Color(0xFFC2CEE8),
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Color(0xFFB3C0DF),
      ),
    ),
  );
}
