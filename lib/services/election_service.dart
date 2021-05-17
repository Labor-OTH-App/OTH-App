import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/services/base_service.dart';

class ElectionService {
  BaseService _baseService = BaseService();

  Future<List> fetchElectionTypes() async {
    try {
      APIConfig.OPEN_MENSA_API;
      return null;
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