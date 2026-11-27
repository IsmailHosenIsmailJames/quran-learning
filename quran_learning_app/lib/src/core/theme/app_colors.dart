import "package:material_ui/material_ui.dart";

/// Authentic "Mushaf Modern" semantic palette for light (Warm Parchment)
/// and dark (Tahajjud Obsidian-Emerald) modes.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color canvas;
  final Color paper;
  final Color recessed;
  final Color border;
  final Color ink;
  final Color mutedInk;

  final Color emerald;
  final Color emeraldSoft;
  final Color gold;
  final Color goldSoft;

  final Color tajweedHeavy;
  final Color tajweedQalqalah;
  final Color tajweedGhunnah;
  final Color tajweedMadd;
  final Color tajweedIkhfa;

  final Color success;
  final Color warning;
  final Color danger;

  const AppPalette({
    required this.canvas,
    required this.paper,
    required this.recessed,
    required this.border,
    required this.ink,
    required this.mutedInk,
    required this.emerald,
    required this.emeraldSoft,
    required this.gold,
    required this.goldSoft,
    required this.tajweedHeavy,
    required this.tajweedQalqalah,
    required this.tajweedGhunnah,
    required this.tajweedMadd,
    required this.tajweedIkhfa,
    required this.success,
    required this.warning,
    required this.danger,
  });

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFF7F3EA),
    paper: Color(0xFFFFFDFA),
    recessed: Color(0xFFEFE9DC),
    border: Color(0xFFE6DEC8),
    ink: Color(0xFF1B1917),
    mutedInk: Color(0xFF635D53),
    emerald: Color(0xFF0F5A45),
    emeraldSoft: Color(0xFFE3F0EB),
    gold: Color(0xFFA67C2E),
    goldSoft: Color(0xFFF7EEDB),
    tajweedHeavy: Color(0xFFA63D2F),
    tajweedQalqalah: Color(0xFF1B6B63),
    tajweedGhunnah: Color(0xFF2E6F40),
    tajweedMadd: Color(0xFF6C3B7E),
    tajweedIkhfa: Color(0xFF2C5282),
    success: Color(0xFF1F6E4A),
    warning: Color(0xFFA66B1F),
    danger: Color(0xFFA63D2F),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF0D1210),
    paper: Color(0xFF151D1A),
    recessed: Color(0xFF1C2622),
    border: Color(0xFF25322D),
    ink: Color(0xFFEFEADF),
    mutedInk: Color(0xFF9AA39C),
    emerald: Color(0xFF3FA384),
    emeraldSoft: Color(0xFF173128),
    gold: Color(0xFFD4A953),
    goldSoft: Color(0xFF2C2415),
    tajweedHeavy: Color(0xFFE07A6B),
    tajweedQalqalah: Color(0xFF52B7AA),
    tajweedGhunnah: Color(0xFF68BA7F),
    tajweedMadd: Color(0xFFB984CC),
    tajweedIkhfa: Color(0xFF7DA6D6),
    success: Color(0xFF58B986),
    warning: Color(0xFFD99B4E),
    danger: Color(0xFFE07A6B),
  );

  @override
  AppPalette copyWith({
    Color? canvas,
    Color? paper,
    Color? recessed,
    Color? border,
    Color? ink,
    Color? mutedInk,
    Color? emerald,
    Color? emeraldSoft,
    Color? gold,
    Color? goldSoft,
    Color? tajweedHeavy,
    Color? tajweedQalqalah,
    Color? tajweedGhunnah,
    Color? tajweedMadd,
    Color? tajweedIkhfa,
    Color? success,
    Color? warning,
    Color? danger,
  }) {
    return AppPalette(
      canvas: canvas ?? this.canvas,
      paper: paper ?? this.paper,
      recessed: recessed ?? this.recessed,
      border: border ?? this.border,
      ink: ink ?? this.ink,
      mutedInk: mutedInk ?? this.mutedInk,
      emerald: emerald ?? this.emerald,
      emeraldSoft: emeraldSoft ?? this.emeraldSoft,
      gold: gold ?? this.gold,
      goldSoft: goldSoft ?? this.goldSoft,
      tajweedHeavy: tajweedHeavy ?? this.tajweedHeavy,
      tajweedQalqalah: tajweedQalqalah ?? this.tajweedQalqalah,
      tajweedGhunnah: tajweedGhunnah ?? this.tajweedGhunnah,
      tajweedMadd: tajweedMadd ?? this.tajweedMadd,
      tajweedIkhfa: tajweedIkhfa ?? this.tajweedIkhfa,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      paper: Color.lerp(paper, other.paper, t)!,
      recessed: Color.lerp(recessed, other.recessed, t)!,
      border: Color.lerp(border, other.border, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      emeraldSoft: Color.lerp(emeraldSoft, other.emeraldSoft, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldSoft: Color.lerp(goldSoft, other.goldSoft, t)!,
      tajweedHeavy: Color.lerp(tajweedHeavy, other.tajweedHeavy, t)!,
      tajweedQalqalah: Color.lerp(tajweedQalqalah, other.tajweedQalqalah, t)!,
      tajweedGhunnah: Color.lerp(tajweedGhunnah, other.tajweedGhunnah, t)!,
      tajweedMadd: Color.lerp(tajweedMadd, other.tajweedMadd, t)!,
      tajweedIkhfa: Color.lerp(tajweedIkhfa, other.tajweedIkhfa, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

/// Maps Tajweed rule tags and categories uniformly to the manuscript ink palette.
Color tajweedColorForTag(String tag, AppPalette p) {
  final normalized = tag.trim().toLowerCase();
  switch (normalized) {
    case "istila":
    case "heavy":
    case "pur":
    case "lam_allah_pur":
    case "rasmul_khat":
      return p.tajweedHeavy;
    case "qalqalah":
    case "leen":
    case "leen_letter":
    case "izhar":
    case "izhar_shafawi":
      return p.tajweedQalqalah;
    case "ghunnah":
    case "wajib_ghunnah":
    case "idgham":
    case "idgham_ghunnah":
    case "idgham_shafawi":
      return p.tajweedGhunnah;
    case "madd":
    case "1_alif":
    case "3_alif":
    case "4_alif":
    case "muqattaat":
    case "shamsiyyah_rule":
      return p.tajweedMadd;
    case "ikhfa":
    case "iqlab":
    case "ikhfa_shafawi":
    case "waqf":
    case "bareeq":
    case "lam_allah_bareeq":
    case "symbol":
    case "imalah":
      return p.tajweedIkhfa;
    default:
      return p.ink;
  }
}
