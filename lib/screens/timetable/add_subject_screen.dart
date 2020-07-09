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
  Subject _subject;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if(_subject == null) {
      _subject = ModalRoute.of(context).settings.arguments;
      if(_subject == null)
        _subject = Subject(id: Uuid().v1(), name: "", shortName: "", professor: "", generalNote: "", occurrences: [Occurrence(id: Uuid().v1())]);
    }
  }

  Future<bool> _onWillPop() async {
    for(int i = 0; i < _subject.occurrences.length; i++) {
      if(_subject.occurrences[i].room == null)
        _subject.occurrences.removeAt(i);
    }
    return true;
  }

  void _addOccurrence() {
   setState(() {
     _subject.occurrences.add(Occurrence(id: Uuid().v1()));
   });
  }

  void _saveSubject() async {
    if(_formKey.currentState.validate()) {
      _formKey.currentState.save();

      if(_subject.color == null)
        return;

      _createTimetableOccurrences();

      await TimetableStore.instance.update(_subject);
      BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
      Navigator.of(context).pop();
    }
  }

  void _createTimetableOccurrences() {
    for(Occurrence o in _subject.occurrences) {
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
        padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0.0),
        child: _buildForm(),
      ),
      floatingActionButton: _getFAB(),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Center(child: Text('Fach hinzufügen')),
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
      if(i == 0)
        widgets.add(OccurrenceForm(occurrence: _subject.occurrences[i], withTitle: true,));
      else
        widgets.add(OccurrenceForm(occurrence: _subject.occurrences[i], withTitle: false,));
    }
    widgets.add(_getAddOccurrenceButton());
    return widgets;
  }

  Widget _getAddOccurrenceButton() {
    return InkWell(
      onTap: _addOccurrence,
      child: Padding(
        padding: const EdgeInsets.only(top: 2.0, bottom: 18.0),
        child: Icon(Icons.add, size: 30,),
      ),
    );
  }

  Widget _getFAB() {
    return FloatingActionButton.extended(
      label: Text("Speichern", style: TextStyle(color: Colors.white),),
      icon: Icon(Icons.save, color: Colors.white,),
      onPressed: _saveSubject,
      backgroundColor: Theme.of(context).primaryColor,
    );
  }
}
