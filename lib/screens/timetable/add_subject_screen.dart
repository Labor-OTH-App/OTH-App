import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/widgets/timetable/occurrence_form.dart';
import 'package:oth_app/widgets/timetable/subject_form.dart';
import 'package:uuid/uuid.dart';

class AddSubjectScreen extends StatefulWidget {
  static const routeName = '/add-subject-screen';

  @override
  _AddSubjectScreenState createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {

  final _formKey = GlobalKey<FormState>();
  List<GlobalKey<FormState>> _occurrenceKeys = [GlobalKey<FormState>()];
  List<int> _ignores = [];
  Subject _subject;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if(_subject == null) {
      _subject = ModalRoute.of(context).settings.arguments;
      if(_subject == null)
        _subject = Subject(id: Uuid().v1(), name: "", shortName: "", professor: "", generalNote: "", occurrences: [Occurrence(id: Uuid().v1())]);
      else {
        for(int i = 1; i < _subject.occurrences.length; i++)
          _occurrenceKeys.add(GlobalKey<FormState>());
      }
    }
  }

  Future<bool> _onWillPop() async {
    for(int i = 0; i < _subject.occurrences.length; i++) {
      if(_subject.occurrences[i].room == null)
        _subject.occurrences.removeAt(i);
    }
    return true;
  }

  void _onDelete(int index) {
    _ignores.add(index);
  }

  void _addOccurrence() {
    _occurrenceKeys.add(GlobalKey<FormState>());
    setState(() {
      _subject.occurrences.add(Occurrence(id: Uuid().v1()));
    });
  }

  void _saveSubject() async {

    if(_formKey.currentState.validate() && _validateOccurrences()) {
      _formKey.currentState.save();

      if (_subject.color == null)
        return;

      await _createTimetableOccurrences();

      await TimetableStore.instance.update(_subject);
      BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
      Navigator.of(context).pop();
    } else if (_subject.occurrences.length == 0) {
      await showDialog(
          context: context,
          builder: (BuildContext ctx) {
            return AlertDialog(
              title: Text("Vorkommen fehlt"),
              content: Text("Du musst mindestens eine Vorlesung oder Übung hinzufügen."),
              actions: [
                FlatButton(
                  child: Text("Ok"),
                  onPressed: () => Navigator.of(context).pop(),
                )
              ],
            );
          }
      );
    } else {
      if(!_validateOccurrences()) {
        await showDialog(
            context: context,
            builder: (BuildContext ctx) {
              return AlertDialog(
                title: Text("Fehlende Informationen"),
                content: Text("Du musst alle markierten Felder ausfüllen."),
                actions: [
                  FlatButton(
                    child: Text("Ok"),
                    onPressed: () => Navigator.of(context).pop(),
                  )
                ],
              );
            }
        );
      }
    }
  }

  bool _validateOccurrences() {
    for(int i = 0; i < _occurrenceKeys.length; i++) {
      if (_ignores.contains(i) && _subject.occurrences.length > i)
        _subject.occurrences.removeAt(i);
    }

    bool validated = true;
    for(int i = 0; i < _occurrenceKeys.length; i++) {
      if (!_ignores.contains(i)) {
        if(_occurrenceKeys[i].currentState != null && _occurrenceKeys[i].currentState.validate())
          _occurrenceKeys[i].currentState.save();
        else
          validated = false;
      }
    }
    return validated;
  }

  Future _createTimetableOccurrences() async {
    Subject originalSubject = await TimetableStore.instance.get(_subject.id);

    for(Occurrence o in _subject.occurrences) {
      if(originalSubject != null) {
        int index = originalSubject.occurrences.indexWhere((occ) => occ.id == o.id);
        if(index != -1) {
          Occurrence original = originalSubject.occurrences[index];
          if(o.startTime == original.startTime
              && o.endTime == original.endTime
              && o.room == original.room
              && o.repetition == original.repetition
              && o.exercise == original.exercise) {
            continue;
          } else {
            // TODO: only update timetable occurrences instead of replacing them
          }
        }
      }
      switch (o.repetition) {
        case Repetition.once:
          o.timetableOccurrences = [TimetableOccurrence(
              id: Uuid().v1(),
              room: o.room,
              name: _subject.name,
              shortName: _subject.shortName,
              exercise: o.exercise,
              professor: _subject.professor,
              startTime: o.startTime,
              endTime: o.endTime)
          ];
          break;
        case Repetition.weekly:
          o.timetableOccurrences = List.generate(20, (index) {
            return TimetableOccurrence(
                id: Uuid().v1(),
                room: o.room,
                name: _subject.name,
                shortName: _subject.shortName,
                exercise: o.exercise,
                professor: _subject.professor,
                startTime: o.startTime.add(Duration(days: index * 7)),
                endTime: o.endTime.add(Duration(days: index * 7)));
          });
          break;
        case Repetition.twoWeekly:
          o.timetableOccurrences = List.generate(20, (index) {
            return TimetableOccurrence(
                id: Uuid().v1(),
                room: o.room,
                name: _subject.name,
                shortName: _subject.shortName,
                exercise: o.exercise,
                professor: _subject.professor,
                startTime: o.startTime.add(Duration(days: index * 14)),
                endTime: o.endTime.add(Duration(days: index * 14)));
          });
          break;
        case Repetition.monthly:
          o.timetableOccurrences = List.generate(20, (index) {
            return TimetableOccurrence(
                id: Uuid().v1(),
                room: o.room,
                name: _subject.name,
                shortName: _subject.shortName,
                exercise: o.exercise,
                professor: _subject.professor,
                startTime: o.startTime.add(Duration(days: index * 28)),
                endTime: o.endTime.add(Duration(days: index * 28)));
          });
          break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 0.0, 0.0),
        child: _buildForm(),
      ),
      floatingActionButton: _getFAB(),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      title: Text('Fach hinzufügen'),
      centerTitle: true,
    );
  }

  Widget _buildForm() {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Form(
        key: _formKey,
        child: ListView(
          children: _getListView(),
        ),
      ),
    );
  }

  List<Widget> _getListView() {
    List<Widget> widgets = [];
    widgets.add(SubjectForm(subject: _subject));
    for (int i = 0; i < _subject.occurrences.length; i++) {
      widgets.add(OccurrenceForm(
        occurrence: _subject.occurrences[i], onDelete: _onDelete, formKey: _occurrenceKeys[i], index: i,));
    }
    widgets.add(_getAddOccurrenceButton());
    return widgets;
  }

  Widget _getAddOccurrenceButton() {
    return InkWell(
      onTap: _addOccurrence,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18.0),
        child: Icon(Icons.add, size: 30,),
      ),
    );
  }

  Widget _getFAB() {
    return FloatingActionButton(
      child: Icon(Icons.save, color: Colors.white,),
      onPressed: _saveSubject,
      backgroundColor: Theme.of(context).primaryColor,
    );
  }
}
