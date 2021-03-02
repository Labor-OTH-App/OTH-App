import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';

import 'base_service.dart';

class BusConnectionService {
  BaseService _baseService = BaseService();

  Future<List<BusLine>> fetchBusLinePlan(
      BusStartLocation busStartLocation) async {
    List<BusLine> busLineItems = [];

    try {
      var busStartLocationId = busStartLocation.id;

      // Dont work with _baseService, because here is coming an HTML Website back
      final response = await http.Client()
          .get(Uri.parse(APIConfig.BUS_CONNECTION_API + "$busStartLocationId"));

      if (response.statusCode == 200) {

        // Parsing Website for Bus Connection Data (no official api available)
        var document = parse(response.body);
        var resultTables = document
            .getElementsByTagName('table')
            .where((element) => element.className.contains("trip"))
            .toList();

        for (var item in resultTables) {
          var tdItem = item.getElementsByTagName('td');

          var linkData = tdItem[1]
              .getElementsByTagName('a')
              .where((element) =>
                  element.attributes.containsKey('data-stopseq_linkdata'))
              .map((e) => e.attributes['data-stopseq_linkdata'])
              .toList();

          var jsonLinkData = json.decode(linkData[0]);

          int delay = 0;

          try{
            if (tdItem[0].getElementsByTagName('span')[0].getElementsByTagName("span")[0] != null){
              print(tdItem[0].getElementsByTagName('span')[0].getElementsByTagName("span")[0].text);
              delay =  int.parse(tdItem[0].getElementsByTagName('span')[0].getElementsByTagName("span")[0].text);
            } else {
              print("Keine Verspätung");
            }
          } catch (error) {

          }

          int y = int.parse(jsonLinkData['date'].toString().substring(0, 4));
          int m = int.parse(jsonLinkData['date'].toString().substring(4, 6));
          int d = int.parse(jsonLinkData['date'].toString().substring(6, 8));
          int hour = int.parse(jsonLinkData['time'].toString().substring(0, 2));
          int minute = int.parse(jsonLinkData['time'].toString().substring(3, 5));

          DateTime departureDateTime = new DateTime(y, m, d, hour, minute);

          var routeData = tdItem[1]
              .getElementsByTagName('a')[0]
              .getElementsByTagName('span');

          List<String> removeStringFromRouteData = ['Regensburg,', 'Regensburg', 'Rgbg.', 'Burgw.'];

          String routeDataStr = tdItem[2].innerHtml.toString().trim();

          for (var name in removeStringFromRouteData) {
            routeDataStr = routeDataStr.replaceAll(name, "");
          }

          if (departureDateTime != null &&
              routeData[0].innerHtml != null &&
              tdItem[2].innerHtml.toString() != null) {
            busLineItems.add(BusLine(departureDateTime, delay, "Linie " + routeData[0].innerHtml,
                routeDataStr.trim()));
          }
        }
      } else {
        throw Exception();
      }

      return busLineItems;
    } on DioError catch (error, stacktrace) {
      print(error);
      print(stacktrace);

      if (error.response.statusCode == 404)
        // Mensa API returns 404, when there is no food plan for the specific day
        return List();
      else
        return Future.error(error);
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      return Future.error(error);
    }
  }
}
