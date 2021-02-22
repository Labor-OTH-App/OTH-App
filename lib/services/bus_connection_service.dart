import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'base_service.dart';


class BusConnectionService {
  BaseService _baseService = BaseService();

  Future<List<BusLine>> fetchBusLinePlan(BusStartLocation busStartLocation) async {
    try {
      var busStartLocationId = busStartLocation.id;

      final response = await _baseService.get(APIConfig.BUS_CONNECTION_API + "$busStartLocationId");
      final rawFood = List.from(response.data);

      /// here alot of parsing stuff

      List<BusLine> busLineItems = rawFood.map((busLine) => BusLine.fromJson(busLine)).toList();

      return busLineItems;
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