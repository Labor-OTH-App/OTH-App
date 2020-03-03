import 'package:flutter/material.dart';


class AcknowledgementsScreen extends StatelessWidget {
  static const routeName = "/acknowledgement-screen";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Danksagungen"),
      ),
      body: Center(child: Text("Danksagung goes here"),),
    );
  }
}