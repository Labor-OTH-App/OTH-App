import 'package:oth_app/models/mensaplan/food.dart';
import 'package:oth_app/models/mensaplan/opening_date.dart';
import 'package:oth_app/services/canteen_service.dart';
import 'package:oth_app/models/mensaplan/canteen.dart';
import 'package:oth_app/helpers/mensaplan/canteen_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';


class CanteenRepository {
  CanteenService _canteenService;

  CanteenRepository._() {
    _canteenService = CanteenService();
  }

  static final CanteenRepository instance = CanteenRepository._();

  static const recentSelectedCanteen = "SELECTED_CANTEEN";


  List<Canteen> getCanteens() {
    var dates = CanteenHelper.getDatesForCurrentAndNextWeek();

    return [
      Canteen(id: 195, name: "Mensa OTH Regensburg", dates: dates),
      Canteen(id: 300, name: "Abendsmensa OTH Regensburg", dates: dates),
      Canteen(id: 314, name: "Cafeteria Prüfening Regensburg", dates: dates),
      Canteen(id: 194, name: "Mensa UNI Regensburg", dates: dates),
      Canteen(id: 316, name: "Cafeteria Chemie Regensburg", dates: dates),
      Canteen(id: 315, name: "Cafeteria Philosophie-Theologie Regensburg", dates: dates),
      Canteen(id: 319, name: "Cafeteria Sport Regensburg", dates: dates)
    ];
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