import 'package:flutter/widgets.dart';

class AppSpacing {
  const AppSpacing._();

  // 8-pt base grid
  static const double xs4 = 4;
  static const double sm8 = 8;
  static const double md12 = 12;
  static const double md16 = 16;
  static const double lg20 = 20;
  static const double lg24 = 24;
  static const double xl24 = 24;
  static const double xl28 = 28;
  static const double xl32 = 32;
  static const double xl40 = 40;
  static const double xl48 = 48;
  static const double xl64 = 64;

  // Max width for tablet / desktop responsiveness
  static const double maxContentWidth = 600;
  static const double pageMargin = 16;

  // Edge insets helpers
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: md16,
    vertical: lg20,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(md16);
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: md16,
    vertical: md12,
  );
}
