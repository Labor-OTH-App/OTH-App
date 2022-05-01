import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  static const routeName = "/help-screen";

  const HelpScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hilfe"),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: const <Widget> [
              const Text(
                  "Hilfe\n",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Text(
                  "Hier erfährst du wie du die App optimal benutzen kannst und es werden häufig gestellte Fragen beantwortet. \n",
                  style: TextStyle(fontSize: 16)),
              const Text(
                  "Zu guter Letzt möchten wir uns noch bei Jule Brischar für die Ausarbeitung der Product Pages und für die Gestaltung der Plakate bedanken, sowie bei Liam McNeilly, Anna Ströb, Paul Koperski und Regina Griesbeck für ihr Engagement und die Richtungsvorgabe des gesamten Projekts.\n",
                  style: TextStyle(fontSize: 16)),

            ],
          ),
        ),
      ),
    );
  }
}
