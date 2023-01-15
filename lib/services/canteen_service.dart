import 'dart:async';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/models/canteen/food.dart';

import 'package:oth_app/services/base_service.dart';

class CanteenService {
  final BaseService _baseService = BaseService();
  final DateFormat _dateFormat = DateFormat('yyyy-MM-dd');

  Future<List<Food>> fetchFood(Canteen canteen, DateTime date) async {
    try {
      final canteenId = canteen.id;

      final dateString = _dateFormat.format(date);

      final response = await _baseService
          .get('${APIConfig.openMensaApi}/$canteenId/days/$dateString/meals');
      final rawFood = List.from(response.data);

      final List<Food> foodItems =
          rawFood.map((food) => Food.fromJson(food)).toList();

      final String postData =
          '_MIME Type=application/x-www-form-urlencoded; charset=utf-8&func=make_spl&locId=HS-R-tag&lang=de&date=$dateString&w=nw_';
      final semiStructuredData = await _baseService.postUrlEncoded(
        APIConfig.openMensaMealPlansApi,
        postData,
      );
      unawaited(sortFoodInfo(semiStructuredData, foodItems));

      return foodItems;
    } on DioError catch (error, stacktrace) {
      AppLogger.e('Error while fetching food.', error, stacktrace);

      if (error.response.statusCode == 404) {
        return List.empty(growable: true);
      } else {
        return Future.error(error);
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while fetching food.', error, stacktrace);
      return Future.error(error);
    }
  }
}
