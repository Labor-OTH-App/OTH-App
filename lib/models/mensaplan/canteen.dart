import 'package:oth_app/models/mensaplan/canteen_dto.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';

class Canteen {
  final int id;
  final String name;
  final List<OpeningDate> dates;

  Canteen(CanteenDTO canteenDTO, List<OpeningDate> dates)
      : id = canteenDTO.id,
        name = canteenDTO.name,
        this.dates = dates;
}