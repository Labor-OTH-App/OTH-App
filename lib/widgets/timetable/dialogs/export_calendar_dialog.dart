import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/helpers/timetable/timetable_export_helper.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';

class ExportCalendarDialog extends StatefulWidget {
  const ExportCalendarDialog({Key key}) : super(key: key);

  @override
  _ExportCalendarDialogState createState() => _ExportCalendarDialogState();
}

class _ExportCalendarDialogState extends State<ExportCalendarDialog> {
  DeviceCalendarPlugin _deviceCalendarPlugin;

  String exportFailedNoCalendar =
      'Konnte nicht exportiert werden, kein Kalender auf dem Gerät gefunden.';
  String exportFailedNoSubjects =
      'Konnte nicht exportiert werden, da keine Fächer angelegt wurden.';
  String exportSuccess = 'Kalender erfolgreich exportiert.';
  String _currentCalendarID = '';
  List<Subject> _subjects;
  List<Calendar> _calendars;

  _ExportCalendarDialogState() {
    _deviceCalendarPlugin = DeviceCalendarPlugin();
  }

  @override
  initState() {
    super.initState();
    _retrieveCalendars();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Stundenplan exportieren"),
      content: const Text(
          "Der Stundenplan aus der OTH-App wird in den Systemkalender exportiert."),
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
            })
      ],
    );
  }

  void exportCalendar() async {
    if (_calendars.isNotEmpty) {
      setState(() {
        _currentCalendarID = _calendars[0].id;
      });
      await _addEventsToCalendar();
      Navigator.of(context).pop();
      showSuccessOrFailureDialog(exportSuccess);
    } else {
      Navigator.of(context).pop();
      showSuccessOrFailureDialog(exportFailedNoCalendar);
    }
  }

  Future _addEventsToCalendar() async {
    TimetableState state = BlocProvider.of<TimetableBloc>(context).state;
    if (state is TimetableLoaded) {
      _subjects = state.subjects;
    }

    if (_subjects != null && _subjects.isNotEmpty) {
      for (Subject subject in _subjects) {
        for (Occurrence occurrence in subject.occurrences) {
          Event event =
              ExportHelper.createEvent(subject, occurrence, _currentCalendarID);
          final createEventResult =
              await _deviceCalendarPlugin.createOrUpdateEvent(event);
          if (!createEventResult.isSuccess &&
              (createEventResult.data?.isNotEmpty ?? true)) {}
        }
      }
    } else {
      Navigator.of(context).pop();
      showSuccessOrFailureDialog(exportFailedNoSubjects);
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
      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      setState(() {
        _calendars = calendarsResult?.data;
      });
    } catch (e) {
      print(e);
    }
  }

  void showSuccessOrFailureDialog(String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(text),
          actions: <Widget>[
            TextButton(
                child: const Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop();
                }),
          ],
        );
      },
    );
  }
}
