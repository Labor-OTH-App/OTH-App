import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/data/calendar_store.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/calendar/event.dart';
import 'package:oth_app/models/calendar/event_category.dart';
import 'package:oth_app/services/base_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalendarService {
  final BaseService _baseService = BaseService();

  static const int _fetchMaxMonthBack = 1;
  static const int _fetchMaxMonthForward = 4;

  Future<List<Event>> getEvents(
      {String deltaToken = '', int requestCount = 0}) async {
    try {
      var queryParameters = _getQueryParameters();

      if (deltaToken != '') {
        queryParameters.addAll({
          'deltaToken': deltaToken,
        });
      }

      final res = await _baseService.get(APIConfig.calendarEvent,
          query: queryParameters, requestCount: requestCount);

      // get events and deltaToken
      List rawEvents = List.from(res.data['events']);
      String newDeltaToken = res.data['deltaToken'];

      // save new delta token
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('deltaToken', newDeltaToken);

      List<Event> parsedEvents = [];

      if (rawEvents.isNotEmpty) {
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
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while getting events.', error, stacktrace);
      if (error is DioError) {
        if (error.response.statusCode == 400) {
          await CalendarStore.instance.deleteAll();
          return await getEvents();
        }
      }
      return Future.error(error);
    }
  }

  Future<List<EventCategory>> getAllCategories({int requestCount = 0}) async {
    try {
      final res = await _baseService.get(APIConfig.calendarCategory,
          requestCount: requestCount);
      final data = res.data;

      assert(data is List);

      List<EventCategory> categories = [];
      for (var v in res.data) {
        EventCategory category = EventCategory.fromJson(v);
        categories.add(category);
      }

      return categories;
    } on Exception catch (error) {
      return Future.error(error);
    }
  }

  Map<String, String> _getQueryParameters() {
    var dateFormat = DateFormat('yyyy-MM-dd');

    var currentDate = DateTime.now();
    var formattedMinStartDate = dateFormat.format(
        DateTime(currentDate.year, currentDate.month - _fetchMaxMonthBack));
    var formattedMaxStartDate = dateFormat.format(
        DateTime(currentDate.year, currentDate.month + _fetchMaxMonthForward));

    return {
      'minStartDate': formattedMinStartDate,
      'maxStartDate': formattedMaxStartDate,
    };
  }
}
