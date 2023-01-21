import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/services/languages_service.dart';
import 'package:provider/provider.dart';

class LanguagesSwitcher extends StatelessWidget {
  const LanguagesSwitcher({Key key}) : super(key: key);

  static const languageList = AppLanguage.values;

  final Color backgroundColorSelected = Colors.black26;
  final Color backgroundColor = Colors.white70;
  final Color textColor = Colors.black;
  final Color textColorSelected = Colors.white;

  String _localizedTextForLanguage(BuildContext context, AppLanguage lang) {
    AppLocalizations loc = AppLocalizations.of(context);
    switch (lang) {
      case AppLanguage.en:
        return loc.languages_button_english;
      case AppLanguage.de:
        return loc.languages_button_german;
      default:
        return describeEnum(lang);
    }
  }

  Border _getBorderIfSelected(BuildContext context, AppLanguage lang) {
    String currentLanguageCode = Localizations.localeOf(context).languageCode;
    if (describeEnum(lang) == currentLanguageCode) {
      return Border.all(
          color: Colors.black38, strokeAlign: StrokeAlign.outside, width: 3);
    }
    return null;
  }

  Color _getLangButtonBackgroundColor(BuildContext context, AppLanguage lang) {
    String currentLanguageCode = Localizations.localeOf(context).languageCode;
    if (describeEnum(lang) == currentLanguageCode) {
      return backgroundColorSelected;
    }
    return backgroundColor;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: languageList
          .map((lang) => Consumer<LanguagesStore>(
              builder: (context, languageStore, _) => GestureDetector(
                    onTap: () async => await languageStore.setLanguage(lang),
                    child: FractionallySizedBox(
                        widthFactor: 0.9,
                        child: Container(
                            margin: const EdgeInsets.only(top: 10),
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                                border: _getBorderIfSelected(context, lang),
                                color: _getLangButtonBackgroundColor(
                                    context, lang),
                                borderRadius: BorderRadius.circular(10)),
                            child: Text(
                              _localizedTextForLanguage(context, lang),
                              style: TextStyle(
                                  fontFamily: 'Open Sans',
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: textColor),
                            ))),
                  )))
          .toList(),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('backgroundColor', backgroundColor))
      ..add(ColorProperty('buttonColor', buttonColor))
      ..add(ColorProperty('textColor', textColor));
  }
}
