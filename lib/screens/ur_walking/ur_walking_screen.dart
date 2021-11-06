import 'package:flutter/material.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class UrWalkingScreen extends StatelessWidget {
  static const routeName = "/ur-walking-screen";
  static const Map<String, String> linksToModuleHandBooks = {
    'ANK':
    'https://www.oth-regensburg.de/fakultaeten/angewandte-natur-und-kulturwissenschaften/studierende.html#panel-3042-2',
    'ARC':
    'https://www.oth-regensburg.de/fakultaeten/architektur/studiengaenge/katalog-der-modulhandbuecher.html',
    'BAU':
    'https://www.oth-regensburg.de/fakultaeten/bauingenieurwesen/studierende.html#panel-302-3',
    'BW':
    'https://www.oth-regensburg.de/fakultaeten/betriebswirtschaft/studierende.html#panel-55581-2',
    'EI':
    'https://www.oth-regensburg.de/fakultaeten/elektro-und-informationstechnik/studierende.html#panel-393-6',
    'MB':
    'https://www.oth-regensburg.de/de/fakultaeten/maschinenbau/studiengaenge/katalog-der-modulhandbuecher.html',
    'ASG':
    'https://www.oth-regensburg.de/fakultaeten/angewandte-sozial-und-gesundheitswissenschaften/studierende.html#panel-1691-2',
    'IM':
    'https://www.oth-regensburg.de/de/fakultaeten/informatik-und-mathematik/studierende.html#panel-505-2',
    'AL': '',
    'EXT': ''
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("abc"),
      ),
      body: ListView()
    );
  }
}