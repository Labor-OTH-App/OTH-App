import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AcknowledgementsScreen extends StatelessWidget {
  static const routeName = "/acknowledgement-screen";

  const AcknowledgementsScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    AppLocalizations loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.acknowledgements_title),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              Image.asset('assets/images/studv_logo.png'),
              const SizedBox(
                height: 20,
              ),
              Text(loc.acknowledgements_text_1,
                  style: const TextStyle(fontSize: 16)),
              Text(loc.acknowledgements_text_2,
                  style: const TextStyle(fontSize: 16)),
              Text(loc.acknowledgements_text_3,
                  style: const TextStyle(fontSize: 16)),
              Text(loc.acknowledgements_text_4,
                  style: const TextStyle(fontSize: 16)),
              Text(loc.acknowledgements_text_5,
                  style: const TextStyle(fontSize: 16)),
              Text(
                loc.acknowledgements_text_6,
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.justify,
              ),
              Text(loc.acknowledgements_text_7,
                  style: const TextStyle(fontSize: 16)),
              Text(loc.acknowledgements_text_8,
                  style: const TextStyle(fontSize: 16)),
              Text(loc.acknowledgements_text_9,
                  style: const TextStyle(fontSize: 16)),
              Text(loc.acknowledgements_text_10,
                  style: const TextStyle(fontSize: 16)),
              Align(
                alignment: Alignment.topLeft,
                child: Text(loc.acknowledgements_text_11,
                    style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
