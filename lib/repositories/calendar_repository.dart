import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:oth_app/models/event.dart';

class CalendarRepo {

  final _backendUrl = 'im-vm-031.oth-regensburg.de';

  Future<Map<String, dynamic>> getEvents(DateTime startTime, DateTime endTime, [String deltaToken = '']) async {
    var queryParameters = {
      'minStartDate': '${startTime.toIso8601String().substring(0, 10)}',
      'maxStartDate': '${endTime.toIso8601String().substring(0, 10)}',
    };

    if(deltaToken != '')
      queryParameters.addAll({
        'deltaToken': deltaToken,
      });

    final uri = Uri.https(_backendUrl, '/v1/eventcalendar/event', queryParameters);
    print('URI: ' + uri.toString());

    final Response response = await Dio().getUri(uri, options: Options(headers: {HttpHeaders.contentTypeHeader: 'application/json'})).timeout(Duration(seconds: 5));

    if(response.statusCode != 200)
      throw Exception();
    return parsedJson(response.toString());
  }

  Map<String, Object> parsedJson(String body) {
    // decode json
    final jsonDecoded = Map<dynamic, dynamic>.from(json.decode(body));

    // get events and deltaToken
    List events = List.from(jsonDecoded['events']);
    String deltaToken = jsonDecoded['deltaToken'];

    // parse to Event
    List<Event> parsedEvents = [];
    events.forEach((event) {
      parsedEvents.add(Event.fromJson(event));
    });

    // construct map
    return {
      "events" : parsedEvents,
      "deltaToken" : deltaToken,
    };
  }
}