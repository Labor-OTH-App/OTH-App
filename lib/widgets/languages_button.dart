import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/services/languages_service.dart';
import 'package:provider/provider.dart';

class LanguagesSwitcher extends StatelessWidget {
  const LanguagesSwitcher({Key key}) : super(key: key);

  final Color backgroundColor = Colors.white70;
  final Color buttonColor = Colors.blueAccent;
  final Color textColor = Colors.black;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return SizedBox(
      width: 200,
      height: 30,
      child: Consumer<LanguagesStore>(
          builder: (context, languagesStore, _) => Stack(
                children: <Widget>[
                  InkWell(
                    onTap: () async {
                      await languagesStore.toggleLanguage();
                    },
                    child: Container(
                      height: 30,
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Center(
                                child: Text(
                                  loc.languages_button_english,
                                  style: TextStyle(
                                    fontFamily: 'Open Sans',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  loc.languages_button_german,
                                  style: TextStyle(
                                    fontFamily: 'Open Sans',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ),
                          ]),
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      await languagesStore.toggleLanguage();
                    },
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.decelerate,
                      alignment:
                          Localizations.localeOf(context).languageCode == 'en'
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                      child: Container(
                        width: 100,
                        height: 30,
                        decoration: ShapeDecoration(
                          color: buttonColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          Localizations.localeOf(context).languageCode == 'en'
                              ? loc.languages_button_english
                              : loc.languages_button_german,
                          style: TextStyle(
                            fontFamily: 'Open Sans',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              )),
    );
  }
}
