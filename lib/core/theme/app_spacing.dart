/// Spacing and radius constants used across the app.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double full = 999;
}

/// Common icon / decorative sizes (avoid magic numbers in widgets).
abstract final class AppSizes {
  static const double iconSm = 18;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 56;
  static const double iconHero = 64;
  static const double iconSplash = 72;
  static const double emptyListFraction = 0.5;
  static const double emptyListShortFraction = 0.45;
  static const double loadMoreExtent = 200;
  static const double progressSm = 18;
  static const double progressMd = 24;
  static const double hairline = 2;
  static const double stockBarHeight = 4;
  static const double stockBarWidth = 56;
  static const double lowStockCardWidth = 180;
  static const double lowStockCardHeight = 112;
  static const double chartRadius = 64;
  static const double chartLegendSwatch = 12;
  static const double chartBarWidth = 18;
  static const double reportTotalsWidth = 140;
}

/// Shared durations for debounce / animations.
abstract final class AppDurations {
  static const Duration searchDebounce = Duration(milliseconds: 400);
  static const Duration previewDebounce = Duration(milliseconds: 400);
}
