// ignore_for_file: avoid_classes_with_only_static_members

import 'package:flutter/material.dart';

/// Material Colors generated from
/// http://mcg.mbitson.com/#!?mcgpalette0=%23000000
class ThemeHelper {
  static const secondaryColorNum = 0xffF2F2F2;
  static const secondaryColor = Color(secondaryColorNum);

  static const canvasColorNum = 0xffE0E0E0;
  static const canvasColor = Color(canvasColorNum);

  static const focusColorNum = 0xffA1CD08;
  static const focusColor = Color(focusColorNum);

  static const Map<String, Color> primaryColorsMap = {
    'OTH': primaryColorOTH,
    'ANK': primaryColorANK,
    'ARC': primaryColorA,
    'BAU': primaryColorB,
    'BW': primaryColorBW,
    'EI': primaryColorEI,
    'IM': primaryColorIM,
    'MB': primaryColorM,
    'ASG': primaryColorS,
  };

  ///
  /// OTH Regensburg
  ///
  static const primaryHexColorOTH = 0xFF000000;
  static const primaryColorOTH = Color(primaryHexColorOTH);

  static const MaterialColor primaryMaterialColorOTH =
      MaterialColor(primaryHexColorOTH, <int, Color>{
    50: Color(0xFFE0E0E0),
    100: Color(0xFFB3B3B3),
    200: Color(0xFF808080),
    300: Color(0xFF4D4D4D),
    400: Color(0xFF262626),
    500: Color(primaryHexColorOTH),
    600: Color(0xFF000000),
    700: Color(0xFF000000),
    800: Color(0xFF000000),
    900: Color(0xFF000000),
  });

  ///
  /// Fakultät Angewandte Natur- und Kulturwissenschaften
  ///
  static const int primaryHexColorANK = 0xFFD5D2C2;
  static const primaryColorANK = Color(primaryHexColorANK);

  static const MaterialColor primaryColorSwatchANK =
      MaterialColor(primaryHexColorANK, <int, Color>{
    50: Color(0xFFFAFAF8),
    100: Color(0xFFF2F2ED),
    200: Color(0xFFEAE9E1),
    300: Color(0xFFE2E0D4),
    400: Color(0xFFDBD9CB),
    500: Color(primaryHexColorANK),
    600: Color(0xFFD0CDBC),
    700: Color(0xFFCAC7B4),
    800: Color(0xFFC4C1AC),
    900: Color(0xFFBAB69F),
  });

  ///
  /// Fakultät Architektur
  ///
  static const int primaryHexColorA = 0xFFFFED00;
  static const primaryColorA = Color(primaryHexColorA);

  static const MaterialColor primaryColorSwatchA =
      MaterialColor(primaryHexColorA, <int, Color>{
    50: Color(0xFFFFFDE0),
    100: Color(0xFFFFFAB3),
    200: Color(0xFFFFF680),
    300: Color(0xFFFFF24D),
    400: Color(0xFFFFF026),
    500: Color(primaryHexColorA),
    600: Color(0xFFFFEB00),
    700: Color(0xFFFFE800),
    800: Color(0xFFFFE500),
    900: Color(0xFFFFE000),
  });

  ///
  /// Fakultät Bauingenieurwesen
  ///
  static const int primaryHexColorB = 0xFFEF7D00;
  static const primaryColorB = Color(primaryHexColorB);

  static const MaterialColor primaryColorSwatchB =
      MaterialColor(primaryHexColorB, <int, Color>{
    50: Color(0xFFFDEFE0),
    100: Color(0xFFFAD8B3),
    200: Color(0xFFF7BE80),
    300: Color(0xFFF4A44D),
    400: Color(0xFFF19126),
    500: Color(primaryHexColorB),
    600: Color(0xFFED7500),
    700: Color(0xFFEB6A00),
    800: Color(0xFFE86000),
    900: Color(0xFFE44D00),
  });

  ///
  /// Fakultät Betriebswirtschaft
  ///
  static const int primaryHexColorBW = 0xFFC22E0C;
  static const primaryColorBW = Color(primaryHexColorBW);

  static const MaterialColor primaryColorSwatchBW =
      MaterialColor(primaryHexColorBW, <int, Color>{
    50: Color(0xFFF8E6E2),
    100: Color(0xFFEDC0B6),
    200: Color(0xFFE19786),
    300: Color(0xFFD46D55),
    400: Color(0xFFCB4D30),
    500: Color(primaryHexColorBW),
    600: Color(0xFFBC290A),
    700: Color(0xFFB42308),
    800: Color(0xFFAC1D06),
    900: Color(0xFF9F1203),
  });

  ///
  /// Fakultät Elektro- und Informationstechnik
  ///
  static const int primaryHexColorEI = 0xFF831F82;
  static const primaryColorEI = Color(primaryHexColorEI);

  static const MaterialColor primaryColorSwatchEI =
      MaterialColor(primaryHexColorEI, <int, Color>{
    50: Color(0xFFF0E4F0),
    100: Color(0xFFDABCDA),
    200: Color(0xFFC18FC1),
    300: Color(0xFFA862A8),
    400: Color(0xFF964195),
    500: Color(primaryHexColorEI),
    600: Color(0xFF7B1B7A),
    700: Color(0xFF70176F),
    800: Color(0xFF661265),
    900: Color(0xFF530A52),
  });

  ///
  /// Fakultät Informatik und Mathematik
  ///
  static const int primaryHexColorIM = 0xFF164194;
  static const primaryColorIM = Color(primaryHexColorIM);

  static MaterialColor primaryColorSwatchIM =
      const MaterialColor(primaryHexColorIM, <int, Color>{
    50: Color(0xFFE3E8F2),
    100: Color(0xFFB9C6DF),
    200: Color(0xFF8BA0CA),
    300: Color(0xFF5C7AB4),
    400: Color(0xFF395EA4),
    500: Color(primaryHexColorIM),
    600: Color(0xFF133B8C),
    700: Color(0xFF103281),
    800: Color(0xFF0C2A77),
    900: Color(0xFF061C65),
  });

  ///
  /// Fakultät Maschinenbau
  ///
  static const int primaryHexColorM = 0xFF009BAC;
  static const primaryColorM = Color(primaryHexColorM);

  static const MaterialColor primaryColorSwatchM =
      MaterialColor(primaryHexColorM, <int, Color>{
    50: Color(0xFFE0F3F5),
    100: Color(0xFFB3E1E6),
    200: Color(0xFF80CDD6),
    300: Color(0xFF4DB9C5),
    400: Color(0xFF26AAB8),
    500: Color(primaryHexColorM),
    600: Color(0xFF0093A5),
    700: Color(0xFF00899B),
    800: Color(0xFF007F92),
    900: Color(0xFF006D82),
  });

  ///
  /// Fakultät Angewandte Sozial- und Gesundheitswissenschaften
  ///
  static const int primaryHexColorS = 0xFF008C49;
  static const primaryColorS = Color(primaryHexColorS);

  static const MaterialColor primaryColorSwatchS =
      MaterialColor(primaryHexColorS, <int, Color>{
    50: Color(0xFFE0F1E9),
    100: Color(0xFFB3DDC8),
    200: Color(0xFF80C6A4),
    300: Color(0xFF4DAF80),
    400: Color(0xFF269D64),
    500: Color(primaryHexColorS),
    600: Color(0xFF008442),
    700: Color(0xFF007939),
    800: Color(0xFF006F31),
    900: Color(0xFF005C21),
  });

  static MaterialColor getFacultyMaterialColor(String faculty) {
    switch (faculty) {
      case 'ANK':
        return primaryColorSwatchANK;
      case 'ARC':
        return primaryColorSwatchA;
      case 'BAU':
        return primaryColorSwatchB;
      case 'BW':
        return primaryColorSwatchBW;
      case 'EI':
        return primaryColorSwatchEI;
      case 'IM':
        return primaryColorSwatchIM;
      case 'MB':
        return primaryColorSwatchM;
      case 'ASG':
        return primaryColorSwatchS;
      default:
        return primaryMaterialColorOTH;
    }
  }

  static Color getFacultyTextColor(String faculty) {
    switch (faculty) {
      case 'ANK':
      case 'ARC':
        return Colors.black;
      default:
        return Colors.white;
    }
  }

  static Image getBannerImage(String faculty, {double height = 36}) {
    switch (faculty) {
      case 'ANK':
      case 'ARC':
        return Image.asset(
          'assets/images/othr_banner.png',
          height: height,
        );
      default:
        return Image.asset(
          'assets/images/othr_banner_inverted.png',
          height: height,
        );
    }
  }

  static ThemeData getDynamicFacultyTheme(String faculty) {
    final appBarColor = getFacultyMaterialColor(faculty);
    final textColor = getFacultyTextColor(faculty);

    return ThemeData(
      primarySwatch: ThemeHelper.primaryMaterialColorOTH,
      appBarTheme: AppBarTheme(
        color: appBarColor.shade500,
        iconTheme: IconThemeData(color: textColor),
        titleTextStyle:
            TextStyle(color: textColor, fontSize: 21, fontFamily: 'ABeeZee'),
      ),
      colorScheme: ColorScheme.fromSwatch(
        primarySwatch: ThemeHelper.primaryMaterialColorOTH,
      ).copyWith(secondary: ThemeHelper.secondaryColor),
      buttonTheme: const ButtonThemeData(
        buttonColor: primaryColorOTH,
        textTheme: ButtonTextTheme.primary,
      ),
      canvasColor: ThemeHelper.canvasColor,
      focusColor: ThemeHelper.focusColor,
      fontFamily: 'ABeeZee',
    );
  }
}
