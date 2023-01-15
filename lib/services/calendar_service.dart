import 'dart:async';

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

  Future<List<Event>> getEvents({
    String deltaToken = '',
    int requestCount = 0,
  }) async {
    try {
      final queryParameters = _getQueryParameters();

      if (deltaToken != '') {
        queryParameters.addAll({
          'deltaToken': deltaToken,
        });
      }

      final Response<dynamic> res = await _baseService.get(
        APIConfig.calendarEvent,
        query: queryParameters,
        requestCount: requestCount,
      );

      // get events and deltaToken
      final responseData = Map<String, dynamic>.from(res.data);
      final rawEvents = List.from(responseData['events']);
      final String newDeltaToken = responseData['deltaToken'];

      // save new delta token
      final prefs = await SharedPreferences.getInstance();
      unawaited(prefs.setString('deltaToken', newDeltaToken));

      final List<Event> parsedEvents = [];

      if (rawEvents.isNotEmpty) {
        for (int i = 0; i < rawEvents.length; i++) {
          final mappedEvent = Map<String, dynamic>.from(rawEvents[i]);
          switch (mappedEvent['eventType']) {
            case 'occurrence':
              {
                final Event master = parsedEvents.firstWhere(
                  (master) => master.eventId == mappedEvent['masterId'],
                );
                final Map<String, dynamic> mappedMaster = master.toMap();
                mappedMaster['eventType'] = mappedEvent['eventType'];
                mappedMaster['startTime'] = mappedEvent['startTime'];
                mappedMaster['endTime'] = mappedEvent['endTime'];
                mappedMaster.addAll({'masterId': mappedEvent['masterId']});
                parsedEvents.add(Event.fromJson(mappedMaster));
                break;
              }
            case 'exception':
              {
                parsedEvents.add(Event.fromJson(mappedEvent));
                break;
              }
            case 'delete':
              {
                await CalendarStore.instance.delete(mappedEvent['eventId']);
                break;
              }
            default:
              parsedEvents.add(Event.fromJson(mappedEvent));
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
          return getEvents();
        }
      }
      return Future.error(error);
    }
  }

  Future<List<EventCategory>> getAllCategories({int requestCount = 0}) async {
    try {
      final res = await _baseService.get(
        APIConfig.calendarCategory,
        requestCount: requestCount,
      );
      final data = res.data;

      assert(data is List, 'The response data must be a list');

      final List<EventCategory> categories = [];
      for (final v in res.data) {
        final EventCategory category = EventCategory.fromJson(v);
        categories.add(category);
      }

      return categories;
    } on Exception catch (error) {
      return Future.error(error);
    }
  }

  Map<String, String> _getQueryParameters() {
    final dateFormat = DateFormat('yyyy-MM-dd');

    final currentDate = DateTime.now();
    final formattedMinStartDate = dateFormat.format(
      DateTime(currentDate.year, currentDate.month - _fetchMaxMonthBack),
    );
    final formattedMaxStartDate = dateFormat.format(
      DateTime(currentDate.year, currentDate.month + _fetchMaxMonthForward),
    );

    return {
      'minStartDate': formattedMinStartDate,
      'maxStartDate': formattedMaxStartDate,
    };
  }
}
