import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class DsgvoStatementScreen extends StatefulWidget {
  const DsgvoStatementScreen({Key? key}) : super(key: key);

  static const routeName = '/dsgvo-statement-screen';

  @override
  State<DsgvoStatementScreen> createState() => _DsgvoStatementScreenState();
}

class _DsgvoStatementScreenState extends State<DsgvoStatementScreen> {
  static const String privacyPolicyUrl = 'https://mobile-app.oth-regensburg.de';

  @override
  void initState() {
    super.initState();
    _openPrivacyPolicy();
  }

  Future<void> _openPrivacyPolicy() async {
    final Uri url = Uri.parse(privacyPolicyUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
      // Zurück zur vorherigen Seite, nachdem der Browser gestartet wurde
      Navigator.pop(context);
    } else {
      throw 'Could not launch $privacyPolicyUrl';
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
