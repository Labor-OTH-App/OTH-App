import 'dart:async';

import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/models/canteen/food.dart';
import 'package:oth_app/services/canteen_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CanteenRepository {
  CanteenService _canteenService;

  CanteenRepository._() {
    _canteenService = CanteenService();
  }

  static final CanteenRepository instance = CanteenRepository._();

  static const recentSelectedCanteen = 'SELECTED_CANTEEN';

  SharedPreferences _prefs;

  List<Canteen> getCanteens() => [
        Canteen(id: 195, name: 'Mensa OTH Regensburg'),
        Canteen(id: 300, name: 'Abendsmensa OTH Regensburg'),
        Canteen(id: 194, name: 'Mensa UNI Regensburg'),
        Canteen(id: 314, name: 'Cafeteria Prüfening Regensburg'),
        Canteen(id: 316, name: 'Cafeteria Chemie Regensburg'),
        Canteen(id: 315, name: 'Cafeteria Philosophie-Theologie Regensburg'),
        Canteen(id: 319, name: 'Cafeteria Sport Regensburg')
      ];

  Future<List<Food>> fetchFood(Canteen canteen, DateTime date) async =>
      _canteenService.fetchFood(canteen, date);

  Future<void> storeSelectedCanteen(Canteen canteen) async {
    _prefs ??= await SharedPreferences.getInstance();

    unawaited(_prefs.setInt(recentSelectedCanteen, canteen.id));
  }

  Future<Canteen> getStoredCanteen() async {
    _prefs ??= await SharedPreferences.getInstance();

    final canteens = getCanteens();

    if (_prefs.containsKey(recentSelectedCanteen)) {
      final storedCanteenId = _prefs.getInt(recentSelectedCanteen);

      return canteens.firstWhere(
        (canteen) => canteen.id == storedCanteenId,
        orElse: () => canteens.first,
      );
    } else {
      return canteens.first;
    }
  }
}
