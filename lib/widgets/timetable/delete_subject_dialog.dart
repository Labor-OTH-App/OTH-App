import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/models/timetable/subject.dart';

class DeleteSubjectDialog extends StatelessWidget {
  final Subject subject;

  DeleteSubjectDialog({this.subject});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text("Fach löschen"),
      content: Text("Willst du das Fach ${subject.name} wirklich löschen? Es werden dadurch auch alle Vorlesungen/Übungen dieses Faches gelöscht."),
      actions: [
        FlatButton(
          child: Text('Abbrechen', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        FlatButton(
          child: Text('Ok', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () async {
            await TimetableStore.instance.delete(subject);
            BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
            Navigator.of(context).pop();
          },
        )
      ],
    );
  }
}
