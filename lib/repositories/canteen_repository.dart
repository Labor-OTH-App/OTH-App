import 'package:oth_app/models/mensaplan/food.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';
import 'package:oth_app/services/canteen_service.dart';
import 'package:oth_app/models/mensaplan/canteen.dart';
import 'package:oth_app/models/mensaplan/canteen_dto.dart';
import 'package:oth_app/helpers/mensaplan/canteen_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';


class CanteenRepository {
  CanteenService _canteenService;

  CanteenRepository._() {
    _canteenService = CanteenService();
  }

  static final CanteenRepository instance = CanteenRepository._();

  static const recentSelectedCanteen = "SELECTED_CANTEEN";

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

   List<Canteen> getCanteens() {
    var dates = CanteenHelper.getDatesForCurrentAndNextWeek();
    return _canteenListDTO.map((canteenDTO) => Canteen(canteenDTO, dates)).toList();
  }

  Future<List<Food>> fetchFood(Canteen canteen, OpeningDate date, int position) async {
    return _canteenService.fetchFood(canteen, date, position);
  }

  Future<void> storeSelectedCanteen(Canteen canteen) async {
    var _prefs = await SharedPreferences.getInstance();
    _prefs.setInt(recentSelectedCanteen, canteen.id);
  }

  Future<Canteen> getStoredCanteen() async {
    var canteens = getCanteens();

    var _prefs = await SharedPreferences.getInstance();
    if (_prefs.containsKey(recentSelectedCanteen)) {
      var storedCanteenId = _prefs.getInt(recentSelectedCanteen);

      return canteens.firstWhere((canteen) => canteen.id == storedCanteenId, orElse: () => canteens.first);
    } else {
      return canteens.first;
    }
  }
}