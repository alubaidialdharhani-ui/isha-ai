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
    nameAr: 'سماوي داكن (افتراضي)',
    primary: Color(0xFF4DA6FF),
    secondary: Color(0xFF1A73E8),
    accent: Color(0xFF38BDF8),
    background: Color(0xFF000000),
    surface: Color(0xFF131417),
    surfaceElevated: Color(0xFF1E1F23),
  );

  static const NeonPalette emeraldCyan = NeonPalette(
    id: NeonPaletteId.emeraldCyan,
    nameAr: 'زمردي وسماوي',
    primary: Color(0xFF00E5A3),
    secondary: Color(0xFF00B4D8),
    accent: Color(0xFF38BDF8),
    background: Color(0xFF000000),
    surface: Color(0xFF101819),
    surfaceElevated: Color(0xFF182426),
  );

  static const NeonPalette roseViolet = NeonPalette(
    id: NeonPaletteId.roseViolet,
    nameAr: 'أزرق وبنفسجي',
    primary: Color(0xFF7C8BFF),
    secondary: Color(0xFF7C3AED),
    accent: Color(0xFF38BDF8),
    background: Color(0xFF000000),
    surface: Color(0xFF13121A),
    surfaceElevated: Color(0xFF1E1C28),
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
    onPrimary: Colors.white,
    onSecondary: Colors.white,
    onSurface: const Color(0xFFE8EAED),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: palette.background,
    splashColor: palette.primary.withValues(alpha: 0.12),
    highlightColor: palette.secondary.withValues(alpha: 0.08),
    cardTheme: CardThemeData(
      color: palette.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surfaceElevated,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: const Color(0xFF18191C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: palette.surfaceElevated,
      contentTextStyle: const TextStyle(color: Colors.white, fontSize: 13.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
