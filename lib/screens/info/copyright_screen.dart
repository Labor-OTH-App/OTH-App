import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CopyrightScreen extends StatelessWidget {
  static const routeName = '/copyright-screen';

  const CopyrightScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.imprint_title.toUpperCase()),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Text(loc.imprint_1),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.imprint_2,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.imprint_3 +
                      loc.imprint_4 +
                      loc.imprint_5 +
                      loc.imprint_6 +
                      loc.imprint_7 +
                      loc.imprint_8 +
                      loc.imprint_9 +
                      loc.imprint_10,
                ),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.imprint_11,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text(loc.imprint_12 + loc.imprint_13),
              ),
              Align(
                  alignment: Alignment.topLeft,
                  child: Text(
                    loc.imprint_14,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  )),
              Text(loc.imprint_15 + loc.imprint_16),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.imprint_17,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(loc.imprint_18),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.imprint_19,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                loc.imprint_20 +
                    loc.imprint_21 +
                    loc.imprint_22 +
                    loc.imprint_23 +
                    loc.imprint_24,
                textAlign: TextAlign.left,
              ),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.imprint_25,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(loc.imprint_26),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.imprint_27,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(loc.imprint_28),
              Text(loc.imprint_29),
              Align(
                alignment: Alignment.topLeft,
                child: Text(
                  loc.imprint_30,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(loc.imprint_31),
              Text(loc.imprint_32),
            ],
          ),
        ),
      ),
    );
  }
}
