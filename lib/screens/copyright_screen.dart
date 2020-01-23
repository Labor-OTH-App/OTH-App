import 'package:flutter/material.dart';


class CopyrightScreen extends StatelessWidget {
  static const routeName = "/copyright-screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Impressum"),
      ),
      body: Center(child: Text("Impressum goes here"),),
    );
  }
}
