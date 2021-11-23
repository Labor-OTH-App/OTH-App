import 'package:device_calendar/device_calendar.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/timetable/timetable_export_helper.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';

class ExportSubjectDialog extends StatefulWidget {
  final Subject subject;

  ExportSubjectDialog({Key key, this.subject}) : super(key: key);

  @override
  _ExportSubjectDialogState createState() => _ExportSubjectDialogState();
}

class _ExportSubjectDialogState extends State<ExportSubjectDialog> {
  DeviceCalendarPlugin _deviceCalendarPlugin;

  String exportFailedNoCalendar =
      'Konnte nicht exportiert werden, kein Kalender auf dem Gerät gefunden.';
  String exportSuccess = 'Fach erfolgreich exportiert.';
  String _currentCalendarID = '';
  List<Calendar> _calendars;

  _ExportSubjectDialogState() {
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
      title: Text("Fach exportieren"),
      content: Text(
          "Das Fach aus der OTH-App wird in den Systemkalender exportiert."),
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
              exportCalendar(widget.subject);
            })
      ],
    );
  }

  void exportCalendar(Subject subject) async {
    //TODO: hier muss der nutzer wählen können welchen kalender er will
    if (_calendars.isNotEmpty) {
      setState(() {
        _currentCalendarID = _calendars[0].id;
      });
      await _addEventToCalendar(subject);
      Navigator.of(context).pop();
      showSuccessOrFailureDialog(exportSuccess);
    } else {
      Navigator.of(context).pop();
      showSuccessOrFailureDialog(exportFailedNoCalendar);
    }
  }

  Future _addEventToCalendar(Subject subject) async {
        for (Occurrence occurrence in subject.occurrences) {
          Event event =
          ExportHelper.createEvent(subject, occurrence, _currentCalendarID);
          final createEventResult =
          await _deviceCalendarPlugin.createOrUpdateEvent(event);
          if (!createEventResult.isSuccess &&
              (createEventResult.data?.isNotEmpty ?? true)) {}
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
                child: Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop();
                }),
          ],
        );
      },
    );
  }
}
