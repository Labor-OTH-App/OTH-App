import 'package:dio/dio.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/services/base_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalendarService {
  BaseService _baseService = BaseService();

  Future<List<Event>> getEvents(
      {String deltaToken: '', int requestCount: 0}) async {
    try {
      var queryParameters = {
        'minStartDate': '2020-01-01',
        'maxStartDate': '2030-01-01',
      };

      if (deltaToken != '')
        queryParameters.addAll({
          'deltaToken': deltaToken,
        });

      final res = await _baseService.get(APIConfig.CALENDAR_EVENT,
          query: queryParameters, requestCount: requestCount);

      // get events and deltaToken
      List rawEvents = List.from(res.data['events']);
      String newDeltaToken = res.data['deltaToken'];

      // save new delta token
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('deltaToken', newDeltaToken);

      List<Event> parsedEvents = [];

      if (rawEvents.length > 0) {
        for (int i = 0; i < rawEvents.length; i++) {
          var event = rawEvents[i];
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
                mappedMaster.addAll({'masterId': event['masterId']});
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
                await CalendarStore.instance.delete(event['eventId']);
                break;
              }
            default:
              parsedEvents.add(Event.fromJson(event));
              break;
          }
        }
      }

      return parsedEvents;
    } catch (error, stacktrace) {
      print(error);
      print(stacktrace);
      if (error is DioError) {
        if (error.response.statusCode == 400) {
          await CalendarStore.instance.deleteAll();
          return await getEvents();
        }
      }
      return Future.error(error);
    }
  }

  Future<List<EventCategory>> getAllCategories({int requestCount: 0}) async {
    try {
      final res = await _baseService.get(APIConfig.CALENDAR_CATEGORY,
          requestCount: requestCount);
      final data = res.data;

      assert(data is List);

      List<EventCategory> categories = [];
      for (var v in res.data) {
        EventCategory category = EventCategory.fromJson(v);
        categories.add(category);
      }

      return categories;
    } catch (error) {
      return Future.error(error);
    }
  }
}
