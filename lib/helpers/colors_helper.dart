import 'package:flutter/material.dart';

class ColorsHelper {
  static const primaryColorNum = 0xFF000000;
  static const primaryColor = Color(primaryColorNum);

  static const secondaryColorNum = 0xffF2F2F2;
  static const secondaryColor = Color(secondaryColorNum);

  static const canvasColorNum = 0xffE0E0E0;
  static const canvasColor = Color(canvasColorNum);

  static const focusColorNum = 0xffA1CD08;
  static const focusColor = Color(focusColorNum);

  static const MaterialColor primarySwatch = MaterialColor(
    primaryColorNum,
    <int, Color>{
      50: primaryColor,
      100: primaryColor,
      200: primaryColor,
      300: primaryColor,
      400: primaryColor,
      500: primaryColor,
      600: primaryColor,
      700: primaryColor,
      800: primaryColor,
      900: primaryColor,
    },
  );
}
