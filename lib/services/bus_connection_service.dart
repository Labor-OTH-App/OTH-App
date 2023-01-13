import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/bus_connection/bus_line_info.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';

class BusConnectionService {
  Future<List<BusLine>> fetchBusLinePlan(
      BusStartLocation busStartLocation) async {
    final List<BusLine> busLineItems = [];

    try {
      final busStartLocationId = busStartLocation.id;

      // Dont work with _baseService, because here is coming an HTML Website back
      final response = await http.Client()
          .get(Uri.parse('${APIConfig.busConnectionApi}$busStartLocationId'));

      if (response.statusCode == 200) {
        // Parsing Website for Bus Connection Data (no official api available)
        final document = parse(response.body);
        final resultTables = document
            .getElementsByTagName('table')
            .where((element) => element.className.contains('trip'))
            .toList();

        for (final item in resultTables) {
          final tdItem = item.getElementsByTagName('td');

          final linkData = tdItem[1]
              .getElementsByTagName('a')
              .where((element) =>
                  element.attributes.containsKey('data-stopseq_linkdata'))
              .map((e) => e.attributes['data-stopseq_linkdata'])
              .toList();

          final jsonLinkData = json.decode(linkData[0]);

          final BusLineData busLineData = BusLineData(
              jsonLinkData['line'],
              jsonLinkData['stop'],
              jsonLinkData['tripCode'],
              jsonLinkData['date'],
              jsonLinkData['time']);

          int delay = 0;

          try {
            final tdItemSpan1 = tdItem
                ?.elementAt(0)
                ?.getElementsByTagName('"span"')
                ?.elementAt(0);
            final tdItemSpan2 =
                tdItemSpan1?.getElementsByTagName('"span"')?.elementAt(0);

            if (tdItemSpan2 != null) {
              delay = int.parse(tdItemSpan2?.text);
            }
          } on Exception {
            delay = 0;
          }

          final int y =
              int.parse(jsonLinkData['date'].toString().substring(0, 4));
          final int m =
              int.parse(jsonLinkData['date'].toString().substring(4, 6));
          final int d =
              int.parse(jsonLinkData['date'].toString().substring(6, 8));
          final int hour =
              int.parse(jsonLinkData['time'].toString().substring(0, 2));
          final int minute =
              int.parse(jsonLinkData['time'].toString().substring(3, 5));

          final DateTime departureDateTime = DateTime(y, m, d, hour, minute);

          final routeData = tdItem[1]
              .getElementsByTagName('a')[0]
              .getElementsByTagName('span');

          final List<String> removeStringFromRouteData = [
            'Regensburg,',
            'Regensburg',
            'Rgbg.',
            'Burgw.'
          ];

          String routeDataStr = tdItem[2].innerHtml.toString().trim();

          for (final name in removeStringFromRouteData) {
            routeDataStr = routeDataStr.replaceAll(name, '');
          }

          routeDataStr = routeDataStr.replaceAll('Straße', 'Str.');

          if (departureDateTime != null &&
              routeData[0].innerHtml != null &&
              tdItem[2].innerHtml.toString() != null) {
            busLineItems.add(BusLine(
                departureDateTime,
                delay,
                'Linie ${routeData[0].innerHtml}',
                routeDataStr.trim(),
                busLineData));
          }
        }
      } else {
        throw Exception();
      }

      return busLineItems;
    } on DioError catch (error, stacktrace) {
      AppLogger.e('Error while loading bus connections.', error, stacktrace);

      if (error.response.statusCode == 404) {
        return [];
      } else {
        return Future.error(error);
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while loading bus connections.', error, stacktrace);
      return Future.error(error);
    }
  }

  static Future<List<BusLineInfo>> fetchBusLineInfo(
      BusLineData busLineData) async {
    final List<BusLineInfo> busLineInfoItems = [];

    String trimAndRemoveStationName(
        String busLineInfoData, int trimLength, int trimChar) {
      final List<String> removeStringFromRouteData = [
        'Regensburg,',
        'Regensburg-',
        'Regensburg',
        'Rgbg.',
        'Burgw.'
      ];
      var replaceStr = busLineInfoData;
      for (final name in removeStringFromRouteData) {
        replaceStr = replaceStr.replaceAll(name, '').trim();
      }
      replaceStr = replaceStr.replaceAll('Straße', 'Str.');
      var replaceAndTrimStr = '';
      if (replaceStr.length > trimLength) {
        final i = replaceStr.indexOf(RegExp('-| '), trimChar);
        if (i > -1) {
          replaceAndTrimStr = replaceStr.substring(0, i + 1);
          replaceAndTrimStr += '\n';
          replaceAndTrimStr += replaceStr.substring(i + 1);
        } else {
          replaceAndTrimStr = replaceStr;
        }
      } else {
        replaceAndTrimStr = replaceStr;
      }
      return replaceAndTrimStr;
    }

    String trimArrivalDeparture(String busLineInfoData) {
      var result = '';
      if (busLineInfoData.contains('entfällt')) {
        final i = busLineInfoData.indexOf('entfällt');
        if (i > -1) {
          result = busLineInfoData.substring(0, i - 1);
          result += '\n';
          result += busLineInfoData.substring(i);
        }
      } else if (busLineInfoData.contains('+0')) {
        result = busLineInfoData.replaceAll('+0', '');
      } else if (busLineInfoData.contains('+')) {
        final i = busLineInfoData.indexOf('+');
        if (i > -1) {
          result = busLineInfoData.substring(0, i);
          result += '\n';
          result += busLineInfoData.substring(i);
        }
      } else {
        result = busLineInfoData;
      }
      return result;
    }

    try {
      final String url =
          'line=${busLineData.line}&stop=${busLineData.stop}&tripCode='
          '${busLineData.tripCode}&date=${busLineData.date}&time=${busLineData.time}&tStOTType=no&useRealtime=1';

      // Dont work with _baseService, because here is coming an HTML Website back
      final response = await http.Client()
          .get(Uri.parse(APIConfig.busConnectionLineApi + url));

      if (response.statusCode == 200) {
        // Parsing Website for Bus Info Data (no official api available)
        final document = parse(response.body);
        final resultTables = document
            .getElementsByTagName('tr')
            .where((element) => element.className.contains('stops-on'))
            .toList();

        for (final element in resultTables) {
          final busLineInfoData = element.getElementsByTagName('td').toList();

          busLineInfoItems.add(BusLineInfo(
              trimAndRemoveStationName(busLineInfoData[0].text, 18, 10),
              trimArrivalDeparture(busLineInfoData[1].text),
              trimArrivalDeparture(busLineInfoData[2].text),
              busLineInfoData[3].text));
        }
      } else {
        throw Exception();
      }
      return busLineInfoItems;
    } on DioError catch (error, stacktrace) {
      AppLogger.e('Error while fetching bus line info.', error, stacktrace);

      if (error.response.statusCode == 404) {
        return [];
      } else {
        return Future.error(error);
      }
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while fetching bus line info.', error, stacktrace);
      return Future.error(error);
    }
  }
}
