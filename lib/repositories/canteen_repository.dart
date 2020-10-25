import 'package:oth_app/models/mensaplan/food.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';
import 'package:oth_app/services/canteen_service.dart';
import 'package:oth_app/models/mensaplan/canteen.dart';
import 'package:oth_app/models/mensaplan/canteen_dto.dart';
import 'package:oth_app/helpers/mensaplan/canteen_helper.dart';


class CanteenRepository {
  CanteenService _canteenService;

  CanteenRepository._() {
    _canteenService = CanteenService();
  }

  static final CanteenRepository instance = CanteenRepository._();

  static final List<CanteenDTO> _canteenListDTO = [
    CanteenDTO(id: 195, name: 'Mensa OTH Regensburg'),
    CanteenDTO(id: 300, name: 'Abendsmensa OTH Regensburg'),
    CanteenDTO(id: 314, name: 'Cafeteria Prüfening Regensburg'),
    CanteenDTO(id: 194, name: 'Mensa UNI Regensburg'),
    CanteenDTO(id: 316, name: 'Cafeteria Chemie Regensburg'),
    CanteenDTO(id: 315, name: 'Cafeteria Philosophie-Theologie Regensburg'),
    CanteenDTO(id: 319, name: 'Cafeteria Sport Regensburg')
  ];

  Future<List<Canteen>> fetchCanteens() async {
    List<Canteen> canteens = List();
    for (var canteenDTO in _canteenListDTO) {
      canteens.add(Canteen(canteenDTO, CanteenHelper.getDatesForCurrentAndNextWeek()));
    }

    return canteens;
  }

  Future<List<Food>> fetchFood(Canteen canteen, OpeningDate date, int position) async {
    return _canteenService.fetchFood(canteen, date, position);
  }
}