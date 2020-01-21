import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:oth_app/models/event.dart';

class EventProvider extends ChangeNotifier {

  final List<Event> _rawEvents = [];
  final Map<DateTime, double> _scrollingOffsets = {};
  final Map<DateTime, List<Event>> _events = {};

  final _backendUrl = '';

  UnmodifiableMapView<DateTime, List<Event>> get events => UnmodifiableMapView(_events);

  UnmodifiableListView<Event> get rawEvents => UnmodifiableListView(_rawEvents);

  UnmodifiableMapView<DateTime, double> get scrollingOffsets => UnmodifiableMapView(_scrollingOffsets);

  Future<bool> loadEventsOfMonth(int month, int year) async {
    final eventsUrl = _backendUrl + '';

    if(_rawEvents.length > 0)
      _rawEvents.clear();
    if(_events.length > 0)
      _events.clear();
    if(month == 12 && year == 2019) {
      _rawEvents.addAll([
        Event('1', [], 'Party', DateTime(2019, 12, 10, 10), DateTime(2019, 12, 10, 12), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Infoveranstaltung', DateTime(2019, 12, 10, 11), DateTime(2019, 12, 10, 12), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kleidertausch', DateTime(2019, 12, 11, 9), DateTime(2019, 12, 11, 10), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Montagskino', DateTime(2019, 12, 11), DateTime(2019, 12, 11), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Auslandsinformationen', DateTime(2019, 12, 12), DateTime(2019, 12, 12), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Campusfest', DateTime(2019, 12, 12), DateTime(2019, 12, 12), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'LAN-Party', DateTime(2019, 12, 12), DateTime(2019, 12, 12), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kneipentour', DateTime(2019, 12, 13), DateTime(2019, 12, 13), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kinderbetreuung', DateTime(2019, 12, 13), DateTime(2019, 12, 13), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Hackaton', DateTime(2019, 12, 14), DateTime(2019, 12, 14), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Public Viewing', DateTime(2019, 12, 15), DateTime(2019, 12, 15), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2019, 12, 15), DateTime(2019, 12, 15), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Auslandsinformationen', DateTime(2019, 12, 15), DateTime(2019, 12, 15), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2019, 12, 15), DateTime(2019, 12, 15), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2019, 12, 16), DateTime(2019, 12, 16), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Hackaton', DateTime(2019, 12, 16), DateTime(2019, 12, 16), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2019, 12, 16), DateTime(2019, 12, 16), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kneipentour', DateTime(2019, 12, 17), DateTime(2019, 12, 17), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2019, 12, 17), DateTime(2019, 12, 17), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kneipentour', DateTime(2019, 12, 18), DateTime(2019, 12, 18), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2019, 12, 18), DateTime(2019, 12, 18), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
      ]);
    } else if (month == 1 && year == 2020) {
      _rawEvents.addAll([
        Event('1', [], 'Party', DateTime(2020, 1, 1), DateTime(2020, 1, 1), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Infoveranstaltung', DateTime(2020, 1, 1), DateTime(2020, 1, 1), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kleidertausch', DateTime(2020, 1, 1), DateTime(2020, 1, 1), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Montagskino', DateTime(2020, 1, 1), DateTime(2020, 1, 1), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Auslandsinformationen', DateTime(2020, 1, 2), DateTime(2020, 1, 2), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Campusfest', DateTime(2020, 1, 2), DateTime(2020, 1, 2), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'LAN-Party', DateTime(2020, 1, 2), DateTime(2020, 1, 2), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kneipentour', DateTime(2020, 1, 3), DateTime(2020, 1, 3), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kinderbetreuung', DateTime(2020, 1, 3), DateTime(2020, 1, 3), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Hackaton', DateTime(2020, 1, 4), DateTime(2020, 1, 4), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Public Viewing', DateTime(2020, 1, 5), DateTime(2020, 1, 5), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2020, 1, 5), DateTime(2020, 1, 5), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Auslandsinformationen', DateTime(2020, 1, 5), DateTime(2020, 1, 5), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2020, 1, 5), DateTime(2020, 1, 5), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2020, 1, 6), DateTime(2020, 1, 6), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Hackaton', DateTime(2020, 1, 6), DateTime(2020, 1, 6), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2020, 1, 6), DateTime(2020, 1, 6), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Kneipentour', DateTime(2020, 1, 7), DateTime(2020, 1, 7), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
        Event('1', [], 'Party', DateTime(2020, 1, 21, 13, 33), DateTime(2020, 1, 21, 13, 35), 'Mensa',
            Organizer('Fachschaft Mathematik und Informatik', 'fachschaftei@st.oth-regensburg.de', 'blabla'), 'Blablabla'),
      ]);
    } else {
      return true;
    }
    _getScrollingOffsetsAndGroupedEvents();
    return true;

    // TODO: load events from backend
  }

  void _getScrollingOffsetsAndGroupedEvents() {
    List<Event> eventsOfDay = [];
    double offset = 0.0;
    final double listTileHeight = 68.0;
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
        offset += 42;
        _scrollingOffsets.addAll({_rawEvents[i].startDate : offset});
        offset += listTileHeight;
      }
      if(i == _rawEvents.length - 1)
        _events.addAll({_rawEvents[i].startDate : eventsOfDay});
    }
    _scrollingOffsets.addAll({_rawEvents[0].startDate : 0.0});
  }
}