import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/services/languages_service.dart';
import 'package:provider/provider.dart';

class LanguagesSwitcher extends StatelessWidget {
  const LanguagesSwitcher({Key key}) : super(key: key);

  static const languageList = AppLanguage.values;

  Color get backgroundColorSelected => Colors.black26;

  Color get backgroundColor => Colors.white70;

  Color get textColor => Colors.black;

  Color get textColorSelected => Colors.white;

  String _localizedTextForLanguage(BuildContext context, AppLanguage lang) {
    final loc = AppLocalizations.of(context);
    switch (lang) {
      case AppLanguage.en:
        return loc.languages_button_english;
      case AppLanguage.de:
        return loc.languages_button_german;
    }
    return describeEnum(lang);
  }

  Border _getBorderIfSelected(BuildContext context, AppLanguage lang) {
    final currentLanguageCode = Localizations.localeOf(context).languageCode;
    if (describeEnum(lang) == currentLanguageCode) {
      return Border.all(
        color: Colors.black38,
        strokeAlign: BorderSide.strokeAlignOutside,
        width: 3,
      );
    }
    return null;
  }

  Color _getLangButtonBackgroundColor(BuildContext context, AppLanguage lang) {
    final currentLanguageCode = Localizations.localeOf(context).languageCode;
    if (describeEnum(lang) == currentLanguageCode) {
      return backgroundColorSelected;
    }
    return backgroundColor;
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: languageList
          .map(
            (lang) => Consumer<LanguagesStore>(
              builder: (context, languageStore, _) => GestureDetector(
                onTap: () async => languageStore.setLanguage(lang),
                child: FractionallySizedBox(
                  widthFactor: 0.9,
                  child: Container(
                    margin: const EdgeInsets.only(top: 10),
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: _getBorderIfSelected(context, lang),
                      color: _getLangButtonBackgroundColor(
                        context,
                        lang,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _localizedTextForLanguage(context, lang),
                      style: TextStyle(
                        fontFamily: 'Open Sans',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('backgroundColor', backgroundColor))
      ..add(ColorProperty('textColor', textColor))
      ..add(ColorProperty('textColorSelected', textColorSelected))
      ..add(ColorProperty('backgroundColorSelected', backgroundColorSelected));
  }
}
