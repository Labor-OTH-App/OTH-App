import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class DsgvoStatementScreen extends StatelessWidget {
  static const routeName = '/dsgvo-statement-screen';

  const DsgvoStatementScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.privacy_policy_title.toUpperCase()),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(
                loc.privacy_policy_1,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                loc.privacy_policy_2 +
                    loc.privacy_policy_3 +
                    loc.privacy_policy_4 +
                    loc.privacy_policy_5 +
                    loc.privacy_policy_6 +
                    loc.privacy_policy_7 +
                    loc.privacy_policy_8,
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.privacy_policy_9,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                loc.privacy_policy_10 +
                    loc.privacy_policy_11 +
                    loc.privacy_policy_12 +
                    loc.privacy_policy_13 +
                    loc.privacy_policy_14 +
                    loc.privacy_policy_15 +
                    loc.privacy_policy_16 +
                    loc.privacy_policy_17 +
                    loc.privacy_policy_18 +
                    loc.privacy_policy_19 +
                    loc.privacy_policy_20 +
                    loc.privacy_policy_21 +
                    loc.privacy_policy_22 +
                    loc.privacy_policy_23 +
                    loc.privacy_policy_24 +
                    loc.privacy_policy_25,
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.privacy_policy_26,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                loc.privacy_policy_27 +
                    loc.privacy_policy_28 +
                    loc.privacy_policy_29 +
                    loc.privacy_policy_30 +
                    loc.privacy_policy_31 +
                    loc.privacy_policy_32 +
                    loc.privacy_policy_33,
              ),
              Text(
                loc.privacy_policy_34,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.privacy_policy_35,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(loc.privacy_policy_36),
            ],
          ),
        ),
      ),
    );
  }
}
