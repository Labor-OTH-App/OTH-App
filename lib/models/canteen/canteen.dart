import 'package:flutter/foundation.dart';
import 'opening_date.dart';

class Canteen {
  final int id;
  final String name;
  final List<OpeningDate> dates;

  Canteen({@required this.id, @required this.name, @required this.dates});
}