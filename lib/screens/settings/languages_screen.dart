import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import 'package:oth_app/widgets/languages_button.dart';

class LanguagesScreen extends StatelessWidget {
  const LanguagesScreen({Key key}) : super(key: key);
  static const routeName = '/languages-screen';
  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.languages_title.toUpperCase())),
      body: Material(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${loc.languages_select}: '),
              const SizedBox(width: 15),
              const LanguagesSwitcher()
            ],
          ),
        ),
      ),
    );
  }
}
