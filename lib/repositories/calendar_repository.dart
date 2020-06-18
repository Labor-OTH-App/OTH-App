import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:oth_app/data/event_store.dart';
import 'package:oth_app/models/calendar/event.dart';

class CalendarRepo {

  final _backendUrl = 'im-vm-031.oth-regensburg.de';

  Future<Map<String, dynamic>> getEvents([String deltaToken = '']) async {
    var queryParameters = {
      'minStartDate': '2020-01-01',
      'maxStartDate': '2030-01-01',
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
    return await parsedJson(response.toString());
  }

  Future<Map<String, Object>> parsedJson(String body) async {
    // decode json
    final jsonDecoded = Map<dynamic, dynamic>.from(json.decode(body));

    // get events and deltaToken
    List events = List.from(jsonDecoded['events']);
    String deltaToken = jsonDecoded['deltaToken'];

    // parse to Event
    List<Event> parsedEvents = [];
    if(events.length > 0) {
      for(int i = 0; i < events.length; i++) {
        var event = events[i];
        switch (event['eventType']) {
          case 'occurrence':
            {
              Event master = parsedEvents.firstWhere((master) {
                return master.eventId == event['masterId'];
              });
              Map<String, dynamic> mappedMaster = master.toMap();
              mappedMaster['eventType'] = event['eventType'];
              mappedMaster['startTime'] = event['startTime'];
              mappedMaster['endTime'] = event['endTime'];
              mappedMaster.addAll({'masterId' : event['masterId']});
              parsedEvents.add(Event.fromJson(mappedMaster));
              break;
            }
          case 'exception':
            {
              final mappedEvent = Map<String, dynamic>.from(event);
              parsedEvents.add(Event.fromJson(mappedEvent));
              break;
            }
          case 'delete':
            {
              await EventStore.instance.delete(event['eventId']);
              break;
            }
          default:
            parsedEvents.add(Event.fromJson(event));
            break;
        }
      }
    }
    // construct map
    return {
      "events" : parsedEvents,
      "deltaToken" : deltaToken,
    };
  }
}