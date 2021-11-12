import 'package:flutter/material.dart';

class ColorsHelper {
  static const PRIMARY_COLOR_HEX = 0xFF000000;
  static const PRIMARY_COLOR = Color(PRIMARY_COLOR_HEX);

  static const MaterialColor PRIMARY_SWATCH = const MaterialColor(
    PRIMARY_COLOR_HEX,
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
