import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'base_service.dart';
import 'package:oth_app/models/canteen/food.dart';
import 'package:oth_app/models/canteen/canteen.dart';

class CanteenService {
  final BaseService _baseService = BaseService();
  final DateFormat _dateFormat = DateFormat("yyyy-MM-dd");

  Future<List<Food>> fetchFood(Canteen canteen, DateTime date) async {
    try {
      var canteenId = canteen.id;

      var dateString = _dateFormat.format(date);

      final response = await _baseService
          .get(APIConfig.OPEN_MENSA_API + "/$canteenId/days/$dateString/meals");
      final rawFood = List.from(response.data);

      List<Food> foodItems =
          rawFood.map((food) => Food.fromJson(food)).toList();

      return foodItems;
    } on DioError catch (error, stacktrace) {
      print(error);
      print(stacktrace);

      if (error.response.statusCode == 404) {
        // Mensa API returns 404, when there is no food plan for the specific day
        return List.empty(growable: true);
      } else {
        return Future.error(error);
      }
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }
}
