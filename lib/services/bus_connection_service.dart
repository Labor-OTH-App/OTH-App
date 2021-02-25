import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/widgets/bus_connection/bus_line_list.dart';
import 'base_service.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;

class BusConnectionService {
  BaseService _baseService = BaseService();

  
  Future<List<BusLine>> fetchBusLinePlan(BusStartLocation busStartLocation) async {

    List<BusLine> busLineItems;

    try {
      var busStartLocationId = busStartLocation.id;

      print(busStartLocationId);

      //final response = await _baseService.get("https://api.mocki.io/v1/bd75082f");
      //JSON d =
      //final response = "{(data)}"
      //final rawFood = List.from("[{departure: 19.06.2015 10:35:50, line: Line6, to: Dachauplatz, category: Suppe}]");
      //final rawFood = List.from(response.data);
      
      if (busStartLocationId ==  4014030){

        busLineItems.add(BusLine(DateTime.now().add(new Duration(minutes: 5)), "Linie 6", "Roter-Brach-Weg", "Suppe"));

        final response = await http.Client().get(Uri.parse('https://bayern-fahrplan.de/xhr_departures_monitor?limit=40&zope_command=dm_next&nameInfo_dm=4014030'));

        if (response.statusCode == 200){
          var document = parse(response.body);
          var resultTables = document.getElementsByTagName('table')
                              .where((element) => element.className.contains("trip"))
                              .toList();

          //document.getElementsByClassName("trip");

          print(resultTables);
          //print(resultTables[0]);

/*          final hrefs = document
              .getElementsByTagName('a')
              .where((e) => e.attributes.containsKey('href'))
              .map((e) => e.attributes['href'])
              .toList();
          print(hrefs);*/


          for (var item in resultTables) {
            //print(i.toString()+name.innerHtml);
            var test1 = item.getElementsByTagName('td');
            print('test1:' + test1.toString());
            print('test cell:' + test1[1].innerHtml.toString());
            print('direction:' + test1[2].innerHtml.toString());
            var linkdata = test1[1].getElementsByTagName('a')
                            .where((element) => element.attributes.containsKey('data-stopseq_linkdata'))
                            .map((e) => e.attributes['data-stopseq_linkdata'])
                            .toList();
            var routedata = test1[1].getElementsByTagName('a')[0].getElementsByTagName('span');
            print('routedata:'+ routedata[0].innerHtml);
            //var linkdata = test1[1].attributes.containsKey('data-stopseq_linkdata'));
            //print('linkdata:' + linkdata.toString());
            var jsonParsed = json.decode(linkdata[0]);
            print(jsonParsed);
            DateFormat dateFormat = DateFormat("HH:mm");
            int y = int.parse(jsonParsed['date'].toString().substring(0,4));
            int m = int.parse(jsonParsed['date'].toString().substring(4,6));
            int d = int.parse(jsonParsed['date'].toString().substring(6,8));
            int hour = int.parse(jsonParsed['time'].toString().substring(0,2));
            int minute = int.parse(jsonParsed['time'].toString().substring(3,5));

            DateTime dato = new DateTime(y, m, d, hour, minute);

            print(dato);

            //var ptime = DateFormat().strptime('{} {}'.format(linkdata['date'], linkdata['time']), '%Y%m%d %H:%M')

            if (dato != null && routedata[0].innerHtml != null && test1[2].innerHtml.toString().trim() != null ) {
              BusLine a = await BusLine(dato, routedata[0].innerHtml,
                  test1[2].innerHtml.toString().trim(), "Suppe");
              print(a.toString());
            }
            //var test = item.querySelectorAll("a.data-stopseq_linkdata");
            //print(test);
          }

          print(document.getElementsByClassName("nodelay")[0].innerHtml);
          print(document.getElementsByTagName("p").length);
        } else {
          throw Exception();
        }

       // Future<http.Response> fetchPost() {
       //   return http.get('https://bayern-fahrplan.de/xhr_departures_monitor?limit=40&zope_command=dm_next&nameInfo_dm=4014030');
       // }

       // var response = await fetchPost();
       // parseData(response);


        return busLineItems;
      } else {
        BusLine a = BusLine(DateTime.now(), "Line 6", "Regensburg Klinikum", "Suppe");
        BusLine b = BusLine(DateTime.now().add(new Duration(minutes: 5)), "Linie 6", "Roter-Brach-Weg", "Suppe");
        BusLine c = BusLine(DateTime.now().add(new Duration(minutes: 8)), "Linie 21/24", "Regensburg HBF", "Suppe");
        BusLine d = BusLine(DateTime.now().add(new Duration(minutes: 12)), "Linie 28", "Hagelstadt", "Suppe");
        BusLine e = BusLine(DateTime.now().add(new Duration(minutes: 20)), "Linie 6", "Regensburg Klinikum", "Suppe");
        BusLine f = BusLine(DateTime.now().add(new Duration(minutes: 25)), "Linie 6", "Roter-Brach-Weg", "Suppe");
        BusLine g = BusLine(DateTime.now().add(new Duration(minutes: 28)), "Linie 21/24", "Regensburg HBF", "Suppe");
        BusLine h = BusLine(DateTime.now().add(new Duration(minutes: 32)), "Linie 28", "Hagelstadt", "Suppe");
        busLineItems = [a,b,c,d,e,f,g,h];
        return busLineItems;
      }


      /// here alot of parsing stuff
      

      /* if (busStartLocationId == 194){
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
    } else if (busStartLocationId != 4014030) {
    BusLine a = BusLine(DateTime.now(), "Line 1", "Pommernstraße", "Suppe");
    BusLine b = BusLine(DateTime.now().add(new Duration(minutes: 5)), "Linie 7", "Pentling", "Suppe");
    BusLine c = BusLine(DateTime.now().add(new Duration(minutes: 8)), "Linie 2", "Regensburg HBF", "Suppe");
    BusLine d = BusLine(DateTime.now().add(new Duration(minutes: 12)), "Linie 28", "Hagelstadt", "Suppe");
    BusLine e = BusLine(DateTime.now().add(new Duration(minutes: 20)), "Linie 6", "Regensburg Klinikum", "Suppe");
    BusLine f = BusLine(DateTime.now().add(new Duration(minutes: 25)), "Linie 6", "Roter-Brach-Weg", "Suppe");
    BusLine g = BusLine(DateTime.now().add(new Duration(minutes: 28)), "Linie 21/24", "Regensburg HBF", "Suppe");
    BusLine h = BusLine(DateTime.now().add(new Duration(minutes: 32)), "Linie 28", "Hagelstadt", "Suppe");
    busLineItems = [a,b,c,d,e,f,g,h];
    } */


      //List<BusLine> busLineItems = rawFood.map((busLine) => BusLine.fromJson(busLine)).toList();


      //print('bl: $busLineItems');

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