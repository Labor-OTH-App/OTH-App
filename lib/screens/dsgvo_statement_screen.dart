import 'package:flutter/material.dart';


class DsgvoStatementScreen extends StatelessWidget {
  static const routeName = "/dsgvo-statement-screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("DSGVO Statement"),
      ),
      body: Center(child: Text("DSGVO Statement goes here"),),
    );
  }
}
