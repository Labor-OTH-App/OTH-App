import 'package:flutter/material.dart';
import 'package:oth_app/models/event.dart';

class EventProvider extends ChangeNotifier {

  var _rawEvents = [];
  var _scrollingOffsets = {};
  var _events = {};

  final _backendUrl = '';

  Map<DateTime, List<Event>> get events {
    return {..._events};
  }

  List<Event> get rawEvents {
    return [..._rawEvents];
  }

  Map<DateTime, double> get scrollingOffsets {
    return {..._scrollingOffsets};
  }

  Future<bool> loadEventsOfMonth(int month, int year) async {
    final eventsUrl = _backendUrl + '';

    if(month == 12 && year == 2019) {
      _rawEvents = [
        Event('1', 'Party', DateTime(2019, 12, 10, 10), DateTime(2019, 12, 10, 12), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Infoveranstaltung', DateTime(2019, 12, 10, 11), DateTime(2019, 12, 10, 12), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kleidertausch', DateTime(2019, 12, 11, 9), DateTime(2019, 12, 11, 10), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Montagskino', DateTime(2019, 12, 11), DateTime(2019, 12, 11), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Auslandsinformationen', DateTime(2019, 12, 12), DateTime(2019, 12, 12), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Campusfest', DateTime(2019, 12, 12), DateTime(2019, 12, 12), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'LAN-Party', DateTime(2019, 12, 12), DateTime(2019, 12, 12), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kneipentour', DateTime(2019, 12, 13), DateTime(2019, 12, 13), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kinderbetreuung', DateTime(2019, 12, 13), DateTime(2019, 12, 13), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Hackaton', DateTime(2019, 12, 14), DateTime(2019, 12, 14), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Public Viewing', DateTime(2019, 12, 15), DateTime(2019, 12, 15), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2019, 12, 15), DateTime(2019, 12, 15), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Auslandsinformationen', DateTime(2019, 12, 15), DateTime(2019, 12, 15), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2019, 12, 15), DateTime(2019, 12, 15), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2019, 12, 16), DateTime(2019, 12, 16), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Hackaton', DateTime(2019, 12, 16), DateTime(2019, 12, 16), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2019, 12, 16), DateTime(2019, 12, 16), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kneipentour', DateTime(2019, 12, 17), DateTime(2019, 12, 17), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2019, 12, 17), DateTime(2019, 12, 17), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kneipentour', DateTime(2019, 12, 18), DateTime(2019, 12, 18), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2019, 12, 18), DateTime(2019, 12, 18), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
      ];
    } else if (month == 1 && year == 2020) {
      _rawEvents = [
        Event('1', 'Party', DateTime(2020, 1, 1), DateTime(2020, 1, 1), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Infoveranstaltung', DateTime(2020, 1, 1), DateTime(2020, 1, 1), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kleidertausch', DateTime(2020, 1, 1), DateTime(2020, 1, 1), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Montagskino', DateTime(2020, 1, 1), DateTime(2020, 1, 1), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Auslandsinformationen', DateTime(2020, 1, 2), DateTime(2020, 1, 2), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Campusfest', DateTime(2020, 1, 2), DateTime(2020, 1, 2), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'LAN-Party', DateTime(2020, 1, 2), DateTime(2020, 1, 2), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kneipentour', DateTime(2020, 1, 3), DateTime(2020, 1, 3), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kinderbetreuung', DateTime(2020, 1, 3), DateTime(2020, 1, 3), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Hackaton', DateTime(2020, 1, 4), DateTime(2020, 1, 4), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Public Viewing', DateTime(2020, 1, 5), DateTime(2020, 1, 5), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2020, 1, 5), DateTime(2020, 1, 5), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Auslandsinformationen', DateTime(2020, 1, 5), DateTime(2020, 1, 5), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2020, 1, 5), DateTime(2020, 1, 5), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2020, 1, 6), DateTime(2020, 1, 6), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Hackaton', DateTime(2020, 1, 6), DateTime(2020, 1, 6), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2020, 1, 6), DateTime(2020, 1, 6), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Kneipentour', DateTime(2020, 1, 7), DateTime(2020, 1, 7), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
        Event('1', 'Party', DateTime(2020, 1, 7), DateTime(2020, 1, 7), 'Mensa',
            'Fachschaft Mathematik und Informatik', 'Blablabla'),
      ];
    } else {
      _rawEvents = [];
      _events = {};
      return true;
    }
    _getScrollingOffsetsAndGroupedEvents();
    return true;

    // TODO: load events from backend
  }

  void _getScrollingOffsetsAndGroupedEvents() {
    List<Event> eventsOfDay = [];
    _events = {};
    double offset = 0.0;
    final double listTileHeight = 60.0;
    for(int i = 0; i < _rawEvents.length; i++) {
      if(i == 0) {
        eventsOfDay.add(_rawEvents[i]);
        offset += listTileHeight;
      } else if(_rawEvents[i].startDate.day == _rawEvents[i - 1].startDate.day) {
        eventsOfDay.add(_rawEvents[i]);
        offset += listTileHeight;
      } else {
        _events.addAll({_rawEvents[i - 1].startDate : eventsOfDay});
        eventsOfDay = [];
        eventsOfDay.add(_rawEvents[i]);
        offset += 70;
        _scrollingOffsets.addAll({_rawEvents[i].startDate : offset});
        offset += listTileHeight;
      }
      if(i == _rawEvents.length - 1)
        _events.addAll({_rawEvents[i].startDate : eventsOfDay});
    }
    _scrollingOffsets.addAll({_rawEvents[0].startDate : 0.0});
  }
}