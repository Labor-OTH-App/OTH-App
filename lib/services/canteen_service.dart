import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'base_service.dart';
import 'package:oth_app/models/canteen/food.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/models/canteen/opening_date.dart';


class CanteenService {
  BaseService _baseService = BaseService();

  Future<List<Food>> fetchFood(Canteen canteen, OpeningDate date, int position) async {
    try {
      var canteenId = canteen.id;

      List<Food> foodList = List();
      if (date.closed)
        return foodList;

      var dateString = date.date;

      final response = await _baseService.get(APIConfig.OPEN_MENSA_API + "/$canteenId/days/$dateString/meals");
      final rawFood = List.from(response.data);

      List<Food> foodItems = rawFood.map((food) => Food.fromJson(food)).toList();

      return foodItems;
    }
    on DioError catch (error, stacktrace) {
      print(error);
      print(stacktrace);

      if (error.response.statusCode == 404)
        // Mensa API returns 404, when there is no food plan for the specific day
        return List();
      else
        return Future.error(error);
    }
    catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }
}