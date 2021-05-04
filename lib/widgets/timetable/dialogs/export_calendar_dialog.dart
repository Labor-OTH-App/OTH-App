import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/helpers/timetable/export_helper.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';

class ExportCalendarDialog extends StatefulWidget {

  @override
  _ExportCalendarDialogState createState() => _ExportCalendarDialogState();

}

class _ExportCalendarDialogState extends State<ExportCalendarDialog> {

  DeviceCalendarPlugin _deviceCalendarPlugin;

  bool calendarSelected = false;
  String selectedCalendar = "";
  String calendarSelectionText = 'Kalender für Stundenplan-Export auswählen.';
  String _currentCalendarID = '';
  List<Subject> _subjects;

  _ExportCalendarDialogState() {
    _deviceCalendarPlugin = new DeviceCalendarPlugin();
  }

  @override
  initState() {
    super.initState();
    _retrieveCalendars();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Stundenplan exportieren"),
      content: Text("Der Stundenplan aus der OTH-App wird in den Systemkalender exportiert."),
      actions: <Widget>[
        TextButton(
          child: Text(
            'Abbrechen',
            style: TextStyle(color: Theme.of(context).primaryColor),
            semanticsLabel: "Abbrechen",
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
            child: Text(
              'Exportieren',
              style: TextStyle(color: Theme.of(context).primaryColor),
              semanticsLabel: "Exportieren",
            ),
            onPressed: () {
              exportCalendar();
            }
        )
      ],
    );
  }

  void exportCalendar() async {
    var result = await  _deviceCalendarPlugin.createCalendar('abc', localAccountName: '');
    print(result?.data);



   // print(calendarId?.isSuccess);
  //  print(calendarId?.data);

   // if (calendarId.isSuccess &&
   //     (calendarId.data?.isNotEmpty ?? false)) {
   //   setState(() {
   //     _currentCalendarID = calendarId.data;
   //   });
 //   }
   // print(_currentCalendarID);
   // _addEventsToCalendar();
  }

  Future _addEventsToCalendar() async {
    TimetableState state = BlocProvider.of<TimetableBloc>(context).state;
    if(state is TimetableLoaded) {
      _subjects = state.subjects;
    }

    for (Subject subject in _subjects) {
      for (Occurrence occurrence in subject.occurrences) {
        Event event = ExportHelper.createEvent(subject, occurrence, _currentCalendarID);
        final createEventResult = await _deviceCalendarPlugin.createOrUpdateEvent(event);
        if (createEventResult.isSuccess &&
            (createEventResult.data?.isNotEmpty ?? false)) {
        }
      }
    }
  }

  void _retrieveCalendars() async {
    try {
      var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();
      if (permissionsGranted.isSuccess && !permissionsGranted.data) {
        permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
        if (!permissionsGranted.isSuccess || !permissionsGranted.data) {
          return;
        }
      }
    } catch (e) {
      print(e);
    }
  }
}