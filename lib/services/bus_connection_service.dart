import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/widgets/bus_connection/bus_line_list.dart';
import 'base_service.dart';


class BusConnectionService {
  BaseService _baseService = BaseService();

  Future<List<BusLine>> fetchBusLinePlan(BusStartLocation busStartLocation) async {
    try {
      var busStartLocationId = busStartLocation.id;

      print(busStartLocationId);

      //final response = await _baseService.get("https://api.mocki.io/v1/bd75082f");
      //JSON d =
      //final response = "{(data)}"
      //final rawFood = List.from("[{departure: 19.06.2015 10:35:50, line: Line6, to: Dachauplatz, category: Suppe}]");
      //final rawFood = List.from(response.data);


      /// here alot of parsing stuff


      List<BusLine> busLineItems;

      if (busStartLocationId == 195){
    BusLine a = BusLine(DateTime.now(), "Line 6", "Regensburg Klinikum", "Suppe");
    BusLine b = BusLine(DateTime.now().add(new Duration(minutes: 5)), "Linie 6", "Roter-Brach-Weg", "Suppe");
    BusLine c = BusLine(DateTime.now().add(new Duration(minutes: 8)), "Linie 21/24", "Regensburg HBF", "Suppe");
    BusLine d = BusLine(DateTime.now().add(new Duration(minutes: 12)), "Linie 28", "Hagelstadt", "Suppe");
    BusLine e = BusLine(DateTime.now().add(new Duration(minutes: 20)), "Linie 6", "Regensburg Klinikum", "Suppe");
    BusLine f = BusLine(DateTime.now().add(new Duration(minutes: 25)), "Linie 6", "Roter-Brach-Weg", "Suppe");
    BusLine g = BusLine(DateTime.now().add(new Duration(minutes: 28)), "Linie 21/24", "Regensburg HBF", "Suppe");
    BusLine h = BusLine(DateTime.now().add(new Duration(minutes: 32)), "Linie 28", "Hagelstadt", "Suppe");
     busLineItems = [a,b,c,d,e,f,g,h];
    } else if (busStartLocationId == 195){
    BusLine a = BusLine(DateTime.now(), "Line 1", "Pommernstraße", "Suppe");
    BusLine b = BusLine(DateTime.now().add(new Duration(minutes: 5)), "Linie 7", "Pentling", "Suppe");
    BusLine c = BusLine(DateTime.now().add(new Duration(minutes: 8)), "Linie 2", "Regensburg HBF", "Suppe");
    BusLine d = BusLine(DateTime.now().add(new Duration(minutes: 12)), "Linie 28", "Dachauplatz", "Suppe");
    BusLine e = BusLine(DateTime.now().add(new Duration(minutes: 20)), "Linie 1", "Fischmarkt", "Suppe");
    BusLine f = BusLine(DateTime.now().add(new Duration(minutes: 27)), "Line 1", "Pommernstraße", "Suppe");
    BusLine g = BusLine(DateTime.now().add(new Duration(minutes: 35)), "Linie 7", "Pentling", "Suppe");
    BusLine h = BusLine(DateTime.now().add(new Duration(minutes: 38)), "Linie 2", "Regensburg HBF", "Suppe");
     busLineItems = [a,b,c,d,e,f,g,h];
    } else {
    BusLine a = BusLine(DateTime.now(), "Line 1", "Pommernstraße", "Suppe");
    BusLine b = BusLine(DateTime.now().add(new Duration(minutes: 5)), "Linie 7", "Pentling", "Suppe");
    BusLine c = BusLine(DateTime.now().add(new Duration(minutes: 8)), "Linie 2", "Regensburg HBF", "Suppe");
    BusLine d = BusLine(DateTime.now().add(new Duration(minutes: 12)), "Linie 28", "Hagelstadt", "Suppe");
    BusLine e = BusLine(DateTime.now().add(new Duration(minutes: 20)), "Linie 6", "Regensburg Klinikum", "Suppe");
    BusLine f = BusLine(DateTime.now().add(new Duration(minutes: 25)), "Linie 6", "Roter-Brach-Weg", "Suppe");
    BusLine g = BusLine(DateTime.now().add(new Duration(minutes: 28)), "Linie 21/24", "Regensburg HBF", "Suppe");
    BusLine h = BusLine(DateTime.now().add(new Duration(minutes: 32)), "Linie 28", "Hagelstadt", "Suppe");
    busLineItems = [a,b,c,d,e,f,g,h];
    }


      //List<BusLine> busLineItems = rawFood.map((busLine) => BusLine.fromJson(busLine)).toList();


      //print('bl: $busLineItems');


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