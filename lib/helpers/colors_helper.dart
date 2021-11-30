import 'package:flutter/material.dart';

class ColorsHelper {
  static const PRIMARY_COLOR_NUM = 0xFF000000;
  static const PRIMARY_COLOR = Color(PRIMARY_COLOR_NUM);

  static const SECONDARY_COLOR_NUM = 0xffF2F2F2;
  static const SECONDARY_COLOR = Color(SECONDARY_COLOR_NUM);

  static const CANVAS_COLOR_NUM = 0xffE0E0E0;
  static const CANVAS_COLOR = Color(CANVAS_COLOR_NUM);

  static const FOCUS_COLOR_NUM = 0xffA1CD08;
  static const FOCUS_COLOR = Color(FOCUS_COLOR_NUM);

  static const MaterialColor PRIMARY_SWATCH = const MaterialColor(
    PRIMARY_COLOR_NUM,
    const <int, Color>{
      50: PRIMARY_COLOR,
      100: PRIMARY_COLOR,
      200: PRIMARY_COLOR,
      300: PRIMARY_COLOR,
      400: PRIMARY_COLOR,
      500: PRIMARY_COLOR,
      600: PRIMARY_COLOR,
      700: PRIMARY_COLOR,
      800: PRIMARY_COLOR,
      900: PRIMARY_COLOR,
    },
  );
}
