import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_page_transitions.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  /// Bundled under assets/fonts (see pubspec `fonts:`).
  static const String fontFamily = 'PlusJakartaSans';

  static ThemeData get light => _buildTheme(
        ColorScheme.fromSeed(
          seedColor: AppColors.primaryLight,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primaryLight,
          onPrimary: Colors.white,
          primaryContainer: AppColors.lime,
          onPrimaryContainer: AppColors.primary,
          secondary: AppColors.teal,
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFD7F1F7),
          onSecondaryContainer: AppColors.primary,
          surface: AppColors.surface,
          onSurface: AppColors.textLight,
          onSurfaceVariant: AppColors.text2Light,
          surfaceContainerLowest: Colors.white,
          surfaceContainerLow: Colors.white,
          surfaceContainer: Colors.white,
          surfaceContainerHigh: const Color(0xFFE9F4EF),
          surfaceContainerHighest: AppColors.dividerLight,
          outline: const Color(0xFF9DB1A9),
          outlineVariant: AppColors.dividerLight,
          error: AppColors.error,
        ),
      );

  static ThemeData get dark => _buildTheme(
        ColorScheme.fromSeed(
          seedColor: AppColors.primaryLight,
          brightness: Brightness.dark,
        ).copyWith(
          primary: AppColors.primaryLight,
          onPrimary: Colors.white,
          primaryContainer: AppColors.primaryDark,
          onPrimaryContainer: AppColors.lime,
          secondary: AppColors.teal,
          onSecondary: Colors.white,
          surface: AppColors.surfaceDark,
          onSurface: AppColors.textDark,
          onSurfaceVariant: AppColors.text2Dark,
          surfaceContainerLowest: AppColors.pageDark,
          surfaceContainerLow: AppColors.cardDark,
          surfaceContainer: AppColors.cardDark,
          surfaceContainerHigh: const Color(0xFF1F2E27),
          surfaceContainerHighest: AppColors.dividerDark,
          outline: const Color(0xFF5B6B62),
          outlineVariant: AppColors.dividerDark,
          error: const Color(0xFFFF6B70),
        ),
      );

  static ThemeData _buildTheme(ColorScheme cs) {
    final dark = cs.brightness == Brightness.dark;
    final card = dark ? AppColors.cardDark : AppColors.cardLight;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      brightness: cs.brightness,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: cs.surface,
      splashFactory: InkRipple.splashFactory,
      highlightColor: AppColors.lime.withValues(alpha: 0.28),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SlideUpFadePageTransitionsBuilder(),
          TargetPlatform.iOS: SlideUpFadePageTransitionsBuilder(),
        },
      ),
    );

    OutlineInputBorder border(Color c, [double w = 1.5]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c, width: w),
        );

    return base.copyWith(
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl - 4),
          side: dark
              ? const BorderSide(color: AppColors.dividerDark)
              : BorderSide.none,
        ),
        color: card,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: border(cs.outlineVariant),
        enabledBorder: border(cs.outlineVariant),
        disabledBorder: border(cs.outlineVariant.withValues(alpha: 0.5)),
        focusedBorder: border(cs.primary, 2),
        errorBorder: border(cs.error),
        focusedErrorBorder: border(cs.error, 2),
        labelStyle: TextStyle(color: cs.onSurfaceVariant),
        hintStyle: TextStyle(color: cs.onSurfaceVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          backgroundColor: cs.primary,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          foregroundColor: cs.primary,
          side: BorderSide(color: cs.primary, width: 1.5),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: cs.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primary,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide(color: cs.outlineVariant),
        backgroundColor: card,
        selectedColor: cs.primary,
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: cs.onSurface,
        ),
        secondaryLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        checkmarkColor: Colors.white,
        showCheckmark: false,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          side: WidgetStatePropertyAll(BorderSide(color: cs.outlineVariant)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? cs.primary : card,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? Colors.white
                : cs.onSurface,
          ),
        ),
      ),
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Color(0xCCFFFFFF),
        indicatorColor: AppColors.lime,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
        unselectedLabelStyle:
            TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : cs.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? cs.primary
              : cs.surfaceContainerHighest,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: card,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: Colors.transparent,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: AppColors.lime,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? AppColors.primary
                : cs.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: s.contains(WidgetState.selected)
                ? cs.primary
                : cs.onSurfaceVariant,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dividerTheme: DividerThemeData(color: cs.outlineVariant, space: 1),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: cs.primary),
      textTheme: _textTheme(base.textTheme, cs),
    );
  }

  static TextTheme _textTheme(TextTheme base, ColorScheme cs) {
    TextStyle? w(TextStyle? s, FontWeight fw) =>
        s?.copyWith(fontWeight: fw, color: cs.onSurface);
    return base.copyWith(
      displayLarge: w(base.displayLarge, FontWeight.w800),
      headlineMedium: w(base.headlineMedium, FontWeight.w800),
      headlineSmall: w(base.headlineSmall, FontWeight.w800),
      titleLarge: w(base.titleLarge, FontWeight.w800),
      titleMedium: w(base.titleMedium, FontWeight.w800),
      titleSmall: w(base.titleSmall, FontWeight.w700),
      bodyLarge: base.bodyLarge?.copyWith(color: cs.onSurface),
      bodyMedium: base.bodyMedium?.copyWith(color: cs.onSurface),
      labelLarge: w(base.labelLarge, FontWeight.w700),
    );
  }
}
