import 'package:flutter/foundation.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';

class Canteen {
  final int id;
  final String name;
  final List<OpeningDate> dates;

  Canteen({@required this.id, @required this.name, @required this.dates});
}