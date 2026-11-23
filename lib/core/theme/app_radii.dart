import 'package:flutter/widgets.dart';

class AppRadii {
  const AppRadii._();

  static const double sm8 = 8;
  static const double md12 = 12;
  static const double input14 = 14;
  static const double card20 = 20;
  static const double xl24 = 24;
  static const double chip999 = 999;

  static const BorderRadius smBorder = BorderRadius.all(Radius.circular(sm8));
  static const BorderRadius mdBorder = BorderRadius.all(Radius.circular(md12));
  static const BorderRadius inputBorder =
      BorderRadius.all(Radius.circular(input14));
  static const BorderRadius cardBorder =
      BorderRadius.all(Radius.circular(card20));
  static const BorderRadius chipBorder =
      BorderRadius.all(Radius.circular(chip999));

  static const BorderRadius cardRadius = cardBorder;
  static const BorderRadius pillRadius = chipBorder;
  static const BorderRadius fullBorder = chipBorder;
  static const BorderRadius inputRadius = inputBorder;
}
