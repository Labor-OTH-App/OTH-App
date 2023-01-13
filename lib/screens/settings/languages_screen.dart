import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../widgets/languages_button.dart';

class LanguagesScreen extends StatelessWidget {
  const LanguagesScreen({Key key}) : super(key: key);
  static const routeName = "/languages-screen";
  @override
  Widget build(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.languages_title.toUpperCase())),
      body: Material(
          child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: SizedBox(
                  width: double.infinity,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(loc.languages_select),
                        Divider(
                          height: 15,
                          thickness: 3,
                          color: Theme.of(context).dividerColor,
                        ),
                        // const LanguagesSwitcher()
                        const Expanded(
                          child: LanguagesSwitcher(),
                        )
                      ])))
          // child: Expanded(
          //     child: Column(
          //   mainAxisAlignment: MainAxisAlignment.start,
          //   crossAxisAlignment: CrossAxisAlignment.center,
          //   children: [
          //     Expanded(child: Text('${loc.languages_select}: ')),
          //     const SizedBox(width: 15),
          //     const LanguagesSwitcher()
          //   ],
          // )),
          ),
    );
  }
}
