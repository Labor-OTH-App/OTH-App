import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class UrWalkingScreen extends StatelessWidget {
  static const routeName = "/ur-walking-screen";

  const UrWalkingScreen({Key key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Navigation'),
      ),
      body: const WebView(
         initialUrl: 'https://urwalking.ur.de/navi/?dest=%5B156,6,Zentralbibliothek%5D&destlabel=Auskunft-Information&v=ur',
        javascriptMode: JavascriptMode.unrestricted,
       ),
    );
  }

}
