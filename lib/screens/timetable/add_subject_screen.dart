import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/models/meta/semester_period.dart';
import 'package:oth_app/models/timetable/add_subject_screen_arguments.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/services/meta_service.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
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
  int _newOccurrences;
  int _hiddenOccurrences = 0;
  bool _changed = false;
  int _existingOccurrences = 0;
  DateTime _timeSlotStartDate;


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    AddSubjectScreenArguments arguments = ModalRoute.of(context).settings.arguments;
    if(arguments != null){
      if(_timeSlotStartDate == null)
        _timeSlotStartDate = arguments.timeSlotStartDate;
      if(_subject == null){
        _subject = arguments.subject;
      }
    }
    if(_subject == null) {
      _subject = Subject(
          id: Uuid().v1(),
          name: "",
          shortName: "",
          professor: "",
          generalNote: "",
          occurrences: []
      );
        _newOccurrences = 1;
    } else {
      _existingOccurrences = _subject.occurrences.length;
      _newOccurrences = 0;
    }
  }

  Future<bool> _onWillPop() async {
    if(_changed || (_existingOccurrences != _subject.occurrences.length && _subject.occurrences.length != 0))
      return await _showNotSavedDialog();
    else {
      for(Occurrence occ in _subject.occurrences)
        occ.isDeleted = false;
      return true;
    }
  }

  Future<bool> _showNotSavedDialog() async {
    return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext ctx) {
          return AlertDialog(
            title: Text("Nicht gespeichert"),
            content: Text("Die Änderungen wurden nicht gespeichert. Willst du trotzdem fortfahren?"),
            actions: [
              TextButton(
                child: Text("Abbrechen", style: TextStyle(color: Theme.of(context).primaryColor),),
                onPressed: () => Navigator.of(context).pop(false),
              ),
              TextButton(
                child: Text("Verlassen", style: TextStyle(color: Theme.of(context).primaryColor)),
                onPressed: () {
                  for(Occurrence occ in _subject.occurrences)
                    occ.isDeleted = false;
                  Navigator.of(context).pop(true);
                },
              )
            ],
          );
        }
    );
  }

  void _addOccurrence() {
    setState(() {
      _newOccurrences++;
    });
  }

  void _saveOccurrences(Occurrence occ, bool deleted) {
    int index = _subject.occurrences.indexWhere((element) =>
    element.id == occ.id);
    if (index != -1) {
      if (deleted)
        _subject.occurrences.removeAt(index);
      else
        _subject.occurrences[index] = occ;
    } else if(!deleted) {
      _subject.occurrences.add(occ);
    }
  }

  void _onChanged(String _) {
    _changed = true;
  }

  void _onDeleted(Occurrence occurrence, bool last) {
    int index = _subject.occurrences.indexWhere((element) => element.id == occurrence.id);
    if(index != -1) {
      if(last)
        setState(() {
          _existingOccurrences--;
        });
      else
        _existingOccurrences--;
      _subject.occurrences[index].isDeleted = true;
    } else if(index == -1) {
      if(last)
        setState(() {
          _hiddenOccurrences++;
        });
      else
        _hiddenOccurrences++;
    }
  }

  void _saveSubject() async {
    if(_formKey.currentState.validate()) {
      _formKey.currentState.save();

      if(_subject.color == null) {
        _showMissingInformationDialog();
        return;
      }

      if(_newOccurrences + _existingOccurrences - _hiddenOccurrences < 1) {
        _showMissingOccurrenceDialog();
        return;
      }

      // check if subject already exists
      bool editMode = await TimetableStore.instance.get(_subject.id) != null;

      await _saveTimetableOccurrences();

      await TimetableStore.instance.update(_subject);
      BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
      // if we are editing we can pop TimeTableOccurrence dialog so we are back in calendar after saving
      if(editMode)
        Navigator.of(context).pop();
      Navigator.of(context).pop();

    } else {
      _showMissingInformationDialog();
    }
  }

  void _showMissingOccurrenceDialog() {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: Text("Vorkommen fehlt"),
          content: Text("Du musst mindestens eine Vorlesung oder Übung hinzufügen."),
          actions: [
            TextButton(
              child: Text("Ok", style: TextStyle(color: Theme.of(context).primaryColor),),
              onPressed: () => Navigator.of(context).pop(),
            )
          ],
        );
      }
    );
  }

  void _showMissingInformationDialog() {
    showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return AlertDialog(
            title: Text("Fehlende Informationen"),
            content: Text("Du musst alle markierten Felder ausfüllen."),
            actions: [
              TextButton(
                child: Text("Ok", style: TextStyle(color: Theme.of(context).primaryColor)),
                onPressed: () => Navigator.of(context).pop(),
              )
            ],
          );
        }
    );
  }

  Future _saveTimetableOccurrences() async {
    Subject originalSubject = await TimetableStore.instance.get(_subject.id);

    List<int> removeIndex = [];

    for(int i = 0; i < _subject.occurrences.length; i++) {
      if(originalSubject != null) {
        int storedOccIndex = originalSubject.occurrences.indexWhere((oldOcc) => oldOcc.id == _subject.occurrences[i].id);
        if (storedOccIndex != -1) {
          if(_subject.occurrences[i].isDeleted != null && _subject.occurrences[i].isDeleted)
            removeIndex.add(i);
          else
            _updateTimetableOccurrences(originalSubject.occurrences[storedOccIndex], _subject.occurrences[i]);
          continue;
        }
      }
      await _createTimetableOccurrences(_subject.occurrences[i]);
    }

    for(int index in removeIndex)
      _subject.occurrences.removeAt(index);
  }

  void _updateTimetableOccurrences(Occurrence stored, Occurrence newOcc) {
    if(_changed) {
      newOcc.timetableOccurrences = [];
      for (TimetableOccurrence timetableOcc in stored.timetableOccurrences) {
        // set new date
        DateTime startTime = timetableOcc.startTime;
        DateTime endTime = timetableOcc.endTime;
        int startDay = startTime.day;
        if (startTime.weekday != newOcc.startTime.weekday) {
          if (startTime.weekday < newOcc.startTime.weekday) {
            startDay += (newOcc.startTime.weekday - startTime.weekday);
          } else {
            startDay -= (startTime.weekday - newOcc.startTime.weekday);
          }
        }
        timetableOcc.startTime = DateTime(
            startTime.year, startTime.month, startDay,
            newOcc.startTime.hour, newOcc.startTime.minute);
        timetableOcc.endTime = DateTime(
            endTime.year, endTime.month, startDay,
            newOcc.endTime.hour, newOcc.endTime.minute);

        timetableOcc.exercise = newOcc.exercise;
        timetableOcc.room = newOcc.room;
        timetableOcc.shortName = _subject.shortName;
        timetableOcc.name = _subject.name;
        timetableOcc.professor = _subject.professor;

        newOcc.timetableOccurrences.add(timetableOcc);
      }
    }
  }

  Future _createTimetableOccurrences(Occurrence newOcc) async {
    MetaDataState state = BlocProvider.of<MetaDataBloc>(context).state;
    List<SemesterPeriod> periods;
    if(state is MetaDataLoaded) {
      periods = state.metaData.semesterPeriods;
    } else {
      try {
        LoadingIndicator loading = LoadingIndicator(context);
        loading.show(context);
        periods = (await MetaDataService().getMetaData()).semesterPeriods;
        loading.hide();
      } catch(error, stacktrace) {
        print(error);
        print(stacktrace);
        // TODO: show snack bar with error
      }
    }

    SemesterPeriod currentPeriod = periods.firstWhere((period) {
      return period.start.isBefore(DateTime.now()) && period.end.isAfter(DateTime.now());
    });

    DateTime semesterStart = currentPeriod.start;

    switch (newOcc.repetition) {
      case Repetition.once:
        newOcc.timetableOccurrences = [TimetableOccurrence(
            id: Uuid().v1(),
            room: newOcc.room,
            name: _subject.name,
            shortName: _subject.shortName,
            exercise: newOcc.exercise,
            professor: _subject.professor,
            startTime: newOcc.startTime,
            endTime: newOcc.endTime)
        ];
        break;
      case Repetition.weekly:
        if(newOcc.startTime.weekday > semesterStart.weekday) {
          newOcc.startTime = DateTime(
              semesterStart.year, semesterStart.month, semesterStart.day,
              newOcc.startTime.hour, newOcc.startTime.minute)
              .add(Duration(days: newOcc.startTime.weekday - semesterStart.weekday));
          newOcc.endTime = DateTime(
              semesterStart.year, semesterStart.month, semesterStart.day,
              newOcc.endTime.hour, newOcc.endTime.minute)
              .add(Duration(days: newOcc.endTime.weekday - semesterStart.weekday));
        } else {
          newOcc.startTime = DateTime(
              semesterStart.year, semesterStart.month, semesterStart.day,
              newOcc.startTime.hour, newOcc.startTime.minute)
              .add(Duration(days: 7 - (semesterStart.weekday - newOcc.startTime.weekday)));
          newOcc.endTime = DateTime(
              semesterStart.year, semesterStart.month, semesterStart.day,
              newOcc.endTime.hour, newOcc.endTime.minute)
              .add(Duration(days: 7 - (semesterStart.weekday - newOcc.endTime.weekday)));
        }
        List<TimetableOccurrence> timetableOccurrences = [];
        int i = 0;
        while(_getNewEndTime(newOcc.endTime, i * 7).isBefore(currentPeriod.end)) {
          DateTime newStartTime = _getNewStartTime(newOcc.startTime, i * 7);
          DateTime newEndTime = _getNewEndTime(newOcc.endTime, i * 7);
          timetableOccurrences.add(TimetableOccurrence(
              id: Uuid().v1(),
              room: newOcc.room,
              name: _subject.name,
              shortName: _subject.shortName,
              exercise: newOcc.exercise,
              professor: _subject.professor,
              startTime: newStartTime,
              endTime: newEndTime
          ));
          i++;
        }
        newOcc.timetableOccurrences = timetableOccurrences;
        break;
      case Repetition.twoWeekly:
        List<TimetableOccurrence> timetableOccurrences = [];
        int i = 0;
        while(_getNewEndTime(newOcc.endTime, i * 14).isBefore(currentPeriod.end)) {
          DateTime newStartTime = _getNewStartTime(newOcc.startTime, i * 14);
          DateTime newEndTime = _getNewEndTime(newOcc.endTime, i * 14);
          timetableOccurrences.add(TimetableOccurrence(
              id: Uuid().v1(),
              room: newOcc.room,
              name: _subject.name,
              shortName: _subject.shortName,
              exercise: newOcc.exercise,
              professor: _subject.professor,
              startTime: newStartTime,
              endTime: newEndTime
          ));
          i++;
        }
        newOcc.timetableOccurrences = timetableOccurrences;
        break;
      case Repetition.monthly:
        List<TimetableOccurrence> timetableOccurrences = [];
        int i = 0;
        while(_getNewEndTime(newOcc.endTime, i * 28).isBefore(currentPeriod.end)) {
          DateTime newStartTime = _getNewStartTime(newOcc.startTime, i * 28);
          DateTime newEndTime = _getNewEndTime(newOcc.endTime, i * 28);
          timetableOccurrences.add(TimetableOccurrence(
              id: Uuid().v1(),
              room: newOcc.room,
              name: _subject.name,
              shortName: _subject.shortName,
              exercise: newOcc.exercise,
              professor: _subject.professor,
              startTime: newStartTime,
              endTime: newEndTime
          ));
          i++;
        }
        newOcc.timetableOccurrences = timetableOccurrences;
        break;
    }
  }

  DateTime _getNewStartTime(DateTime occStart, int addedDays) {
    DateTime newStartTime = occStart.add(Duration(days: addedDays));
    if(newStartTime.hour != occStart.hour)
      newStartTime = DateTime(newStartTime.year, newStartTime.month, newStartTime.day, occStart.hour, newStartTime.minute);
    return newStartTime;
  }

  DateTime _getNewEndTime(DateTime occEnd, int addedDays) {
    DateTime newEndTime = occEnd.add(Duration(days: addedDays));
    if(newEndTime.hour != occEnd.hour)
      newEndTime = DateTime(newEndTime.year, newEndTime.month, newEndTime.day, occEnd.hour, newEndTime.minute);
    return newEndTime;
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
    List<Widget> basic = [];
    basic.add(SubjectForm(subject: _subject, onChanged: _onChanged,));
    bool last = false;
    for (int i = 0; i < _subject.occurrences.length; i++) {
      if(_newOccurrences == _hiddenOccurrences && (i + 1) == _existingOccurrences)
        last = true;
      basic.add(OccurrenceForm(
        occurrence: _subject.occurrences[i],
        onSaved: _saveOccurrences,
        onChanged: _onChanged,
        onDeleted: _onDeleted,
        onAdded: _addOccurrence,
        last: last,
      ));
    }
    for(int i = 0; i < (_newOccurrences - _hiddenOccurrences); i++) {
      if(i + 1 == (_newOccurrences - _hiddenOccurrences))
        last = true;
      basic.add(OccurrenceForm(
        timeSlotStartDate: _timeSlotStartDate,
        onSaved: _saveOccurrences,
        onChanged: _onChanged,
        onDeleted: _onDeleted,
        onAdded: _addOccurrence,
        last: last,));
    }
    if(_newOccurrences == _hiddenOccurrences && _existingOccurrences == 0)
      basic.add(_getAddButton());
    return basic;
  }

  Widget _getAddButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, right: 16.0),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                  spreadRadius: 0,
                )
              ]
          ),
          child: IconButton(
              icon: Icon(Icons.add, color: Theme.of(context).primaryColor, ),
              onPressed: _addOccurrence
          ),
        ),
      ),
    );
  }

  Widget _getFAB() {
    return FloatingActionButton(
      child: Icon(Icons.save, color: Colors.white,),
      tooltip: "Fach speichern",
      onPressed: _saveSubject,
      backgroundColor: Theme.of(context).primaryColor,
    );
  }
}
