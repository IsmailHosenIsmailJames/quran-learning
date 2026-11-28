import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";

class AppTheme {
  static const Color primaryTeal = Color(0xFF0F5A45);
  static const Color secondaryEmerald = Color(0xFF1B6B63);
  static const Color accentGold = Color(0xFFA67C2E);

  static const String englishUiFont = "PlusJakartaSans";
  static const String englishReadingFont = "Lexend";
  static const String banglaFont = "HindSiliguri";
  static const String banglaFallbackFont = "NotoSansBengali";

  static ThemeData get lightTheme => light();

  static ThemeData get darkTheme => dark();

  static ThemeData light({bool isBangla = false}) => _buildTheme(
        brightness: Brightness.light,
        palette: AppPalette.light,
        isBangla: isBangla,
      );

  static ThemeData dark({bool isBangla = false}) => _buildTheme(
        brightness: Brightness.dark,
        palette: AppPalette.dark,
        isBangla: isBangla,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppPalette palette,
    bool isBangla = false,
  }) {
    final bool isDark = brightness == Brightness.dark;
    final String uiFont = isBangla ? banglaFont : englishUiFont;
    final String readingFont = isBangla ? banglaFont : englishReadingFont;
    final List<String> fallback = isBangla
        ? const [banglaFallbackFont, englishUiFont]
        : const [banglaFont, banglaFallbackFont];
    final bodyStyleOverride = TextStyle(
      fontFamily: readingFont,
      fontFamilyFallback: fallback,
    );
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.emerald,
      onPrimary: isDark ? const Color(0xFF062118) : const Color(0xFFFFFDFA),
      primaryContainer: palette.emeraldSoft,
      onPrimaryContainer: palette.emerald,
      secondary: palette.gold,
      onSecondary: isDark ? const Color(0xFF211705) : const Color(0xFFFFFDFA),
      secondaryContainer: palette.goldSoft,
      onSecondaryContainer: palette.gold,
      tertiary: palette.tajweedQalqalah,
      onTertiary: palette.paper,
      error: palette.danger,
      onError: palette.paper,
      surface: palette.paper,
      onSurface: palette.ink,
      surfaceContainerHighest: palette.recessed,
      onSurfaceVariant: palette.mutedInk,
      outline: palette.border,
      outlineVariant: palette.border.withValues(alpha: 0.6),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: uiFont,
      fontFamilyFallback: fallback,
      textTheme: TextTheme(
        bodyLarge: bodyStyleOverride,
        bodyMedium: bodyStyleOverride,
        bodySmall: bodyStyleOverride,
      ),
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.canvas,
      cardColor: palette.paper,
      dividerColor: palette.border,
      hintColor: palette.mutedInk,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: palette.canvas,
        foregroundColor: palette.ink,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: uiFont,
          fontFamilyFallback: fallback,
          color: palette.ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: palette.paper,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.paper,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.emeraldSoft,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: uiFont,
            fontFamilyFallback: fallback,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? palette.emerald : palette.mutedInk,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? palette.emerald : palette.mutedInk,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.emerald,
          foregroundColor: isDark ? const Color(0xFF062118) : palette.paper,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: uiFont,
            fontFamilyFallback: fallback,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          side: BorderSide(color: palette.border, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: TextStyle(
            fontFamily: uiFont,
            fontFamilyFallback: fallback,
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.recessed,
        selectedColor: palette.emeraldSoft,
        side: BorderSide(color: palette.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: TextStyle(
          fontFamily: uiFont,
          fontFamilyFallback: fallback,
          color: palette.ink,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.paper,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.recessed.withValues(alpha: 0.55),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.emerald, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.ink,
        contentTextStyle: TextStyle(
          fontFamily: readingFont,
          fontFamilyFallback: fallback,
          color: palette.paper,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
