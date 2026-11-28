import "dart:ui" show Locale, PlatformDispatcher;

/// Instant, offline, zero-permission region heuristic to determine whether
/// the user is likely in Bangladesh (BD).
///
/// Uses only synchronous platform signals (locale country code, time zone
/// name, and UTC offset) with zero network requests and zero permission prompts.
class RegionLanguageDetector {
  RegionLanguageDetector._();

  /// Optional test hook to override auto-detection cleanly in unit/widget tests.
  /// Must remain `null` in production.
  static String? debugOverrideDefaultLanguage;

  static final RegExp _bdtWordRegex = RegExp(r"\bbdt\b", caseSensitive: false);
  static final RegExp _nonBdUtc6AbbrevRegex = RegExp(
    r"\b(omst|kgt|btt|iot)\b",
    caseSensitive: false,
  );

  /// Returns `true` when the device locale or time zone indicates Bangladesh.
  static bool isProbablyBangladesh({
    Duration? timeZoneOffset,
    String? timeZoneName,
    List<Locale>? locales,
  }) {
    final effectiveLocales = locales ?? PlatformDispatcher.instance.locales;
    for (final locale in effectiveLocales) {
      if (locale.countryCode?.toUpperCase() == "BD") {
        return true;
      }
    }

    final now = DateTime.now();
    final tzLower = (timeZoneName ?? now.timeZoneName).trim().toLowerCase();
    final offset = timeZoneOffset ?? now.timeZoneOffset;

    if (tzLower.contains("dhaka") ||
        tzLower.contains("dacca") ||
        tzLower.contains("bangladesh") ||
        _bdtWordRegex.hasMatch(tzLower)) {
      return true;
    }

    // Bangladesh Standard Time (BST / Asia/Dhaka) is strictly UTC+06:00 with no DST.
    if (offset.inMinutes == 360) {
      const nonBdKeywords = [
        "omsk",
        "bishkek",
        "kyrgyz",
        "thimphu",
        "bhutan",
        "chagos",
        "vostok",
        "almaty",
        "astana",
        "kazakh",
        "urumqi",
        "xinjiang",
      ];
      for (final kw in nonBdKeywords) {
        if (tzLower.contains(kw)) {
          return false;
        }
      }
      if (_nonBdUtc6AbbrevRegex.hasMatch(tzLower)) {
        return false;
      }
      return true;
    }

    return false;
  }

  /// Returns `"bn"` when the user is likely in Bangladesh, otherwise `"en"`.
  static String detectDefaultLanguageCode({
    Duration? timeZoneOffset,
    String? timeZoneName,
    List<Locale>? locales,
  }) {
    final override = debugOverrideDefaultLanguage;
    if (override != null) {
      return override == "bn" ? "bn" : "en";
    }
    return isProbablyBangladesh(
      timeZoneOffset: timeZoneOffset,
      timeZoneName: timeZoneName,
      locales: locales,
    )
        ? "bn"
        : "en";
  }
}
