import 'package:flutter/material.dart';

/// Feedkhata palette, taken from the HTML prototype.
/// Mint-green + teal gradient with a lime accent.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF0A6B52);
  static const Color primaryLight = Color(0xFF0B9A6A); // "act" in prototype
  static const Color primaryDark = Color(0xFF0F2A21);
  static const Color teal = Color(0xFF0891B2);
  static const Color sky = Color(0xFF38BDF8);
  static const Color lime = Color(0xFFD9F36B);

  static const Color secondary = Color(0xFF6B7C75);
  static const Color secondaryLight = Color(0xFF9AA89F);

  // Surfaces
  static const Color surface = Color(0xFFF2FAF7);
  static const Color surfaceDark = Color(0xFF101A16);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF18251F);
  static const Color pageLight = Color(0xFFD8EFE6);
  static const Color pageDark = Color(0xFF0A110E);

  // Text
  static const Color textLight = Color(0xFF12261F);
  static const Color text2Light = Color(0xFF6B7C75);
  static const Color textDark = Color(0xFFEDF2EE);
  static const Color text2Dark = Color(0xFF9AA89F);

  // Dividers
  static const Color dividerLight = Color(0xFFDFEDE7);
  static const Color dividerDark = Color(0xFF27352E);

  // Status
  static const Color error = Color(0xFFE5484D);
  static const Color warning = Color(0xFFE08A00);
  static const Color success = Color(0xFF0B9A6A);
  static const Color info = Color(0xFF2F80ED);

  // Payment modes
  static const Color cash = Color(0xFF0B9A6A);
  static const Color upi = Color(0xFF2F80ED);
  static const Color credit = Color(0xFFE08A00);

  // Gradients
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B9A6A), Color(0xFF0891B2)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B9A6A), Color(0xFF0891B2), Color(0xFF38BDF8)],
    stops: [0, 0.7, 1],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [Color(0xFF19C37D), Color(0xFF0891B2), Color(0xFF38BDF8)],
    stops: [0, 0.65, 1],
  );

  static const LinearGradient limeGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFD9F36B), Color(0xFF0B9A6A)],
  );

  /// Avatar pastel colours (same set as the prototype).
  static const List<Color> avatarPastels = [
    Color(0xFFC8E66B),
    Color(0xFFBFE3D0),
    Color(0xFFF7D9A8),
    Color(0xFFCFE0F2),
    Color(0xFFF4C9C4),
  ];

  static Color avatarColor(String seed) {
    if (seed.isEmpty) return avatarPastels.first;
    return avatarPastels[seed.runes.first % avatarPastels.length];
  }

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color cardOf(BuildContext context) =>
      isDark(context) ? cardDark : cardLight;

  static Color text2Of(BuildContext context) =>
      isDark(context) ? text2Dark : text2Light;

  static Color dividerOf(BuildContext context) =>
      isDark(context) ? dividerDark : dividerLight;

  /// Soft card shadow (none in dark mode, where borders carry depth).
  static List<BoxShadow> cardShadow(BuildContext context) => isDark(context)
      ? const []
      : const [
          BoxShadow(
            color: Color(0x0F17251F),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ];

  static const List<BoxShadow> glowShadow = [
    BoxShadow(
      color: Color(0x400891B2),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];

  /// Ink colour on pastel avatars (prototype `.av` color #173F32).
  static const Color avatarInk = Color(0xFF173F32);
}
