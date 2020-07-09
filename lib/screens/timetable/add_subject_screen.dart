import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/models/timetable/timetable_occurrence.dart';
import 'package:oth_app/widgets/timetable/occurrence_form.dart';
import 'package:uuid/uuid.dart';

class AddSubjectScreen extends StatefulWidget {
  static const routeName = '/add-subject-screen';

  @override
  _AddSubjectScreenState createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {

  final _formKey = GlobalKey<FormState>();
  Subject _subject;
  Color _selectedColor;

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

  void _selectColor(Color color) {
    setState(() {
      _selectedColor = color;
    });
  }

  String _validateName(String name) {
    if(name == null || name == "") {
      return "Du musst den Namen der Veranstaltung angeben.";
    }
    return null;
  }

  void _saveName(String name) {
    _subject.name = name;
  }

  String _validateShortName(String shortName) {
    if(shortName == null || shortName == "") {
      return "Du musst ein Kürzel angeben.";
    }
    return null;
  }

  void _saveShortName(String shortName) {
    _subject.shortName = shortName;
  }

  String _validateProfessor(String professor) {
    if(professor == null || professor == "") {
      return "Du musst einen Professor angeben.";
    }
    return null;
  }

  void _saveProfessor(String professor) {
    _subject.professor = professor;
  }

  void _saveGeneralNote(String note) {
    _subject.generalNote = note;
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
        _subject.color = _selectedColor;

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
    widgets.add(_getSubjectForm());
    widgets.add(Text("Vorkommen", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),));
    for (Occurrence occurrence in _subject.occurrences) {
      widgets.add(OccurrenceForm(occurrence: occurrence,));
    }
    widgets.add(_getAddOccurrenceButton());
    return widgets;
  }

  Widget _getSubjectForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Allgemeine Infos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: MediaQuery.of(context).size.width - 132,
              child: TextFormField(
                decoration: InputDecoration(
                  hintText: "Name",
                  labelText: "Name der Veranstaltung"
                ),
                initialValue: _subject.name,
                validator: _validateName,
                onSaved: _saveName,
              ),
            ),
            Container(
              width: 80,
              child: TextFormField(
                decoration: InputDecoration(
                    hintText: "Kürzel",
                    labelText: "Kürzel"
                ),
                initialValue: _subject.shortName,
                validator: _validateShortName,
                onSaved: _saveShortName,
              ),
            )
          ],
        ),
        TextFormField(
          decoration: InputDecoration(
              hintText: "Professor",
              labelText: "Name des Professors"
          ),
          initialValue: _subject.professor,
          validator: _validateProfessor,
          onSaved: _saveProfessor,
        ),
        TextFormField(
          decoration: InputDecoration(
              hintText: "Notiz",
              labelText: "Allgemeine Notiz",
          ),
          initialValue: _subject.generalNote,
          maxLines: null,
          keyboardType: TextInputType.multiline,
          onSaved: _saveGeneralNote,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 6.0),
                child: Text("Farbe", style: TextStyle(fontSize: 16),),
              ),
              Row(
                children: [
                  // TODO: change colors to faculty colors
                  _getColorContainer(Colors.blue),
                  _getColorContainer(Colors.red),
                  _getColorContainer(Colors.black),
                  _getColorContainer(Colors.brown),
                  _getColorContainer(Colors.yellow),
                  _getColorContainer(Colors.green),
                  _getColorContainer(Colors.deepPurple),
                ],
              )
            ],
          ),
        )
      ],
    );
  }

  Widget _getColorContainer(Color color) {
    double size = (MediaQuery.of(context).size.width - 32) / 7;
    return InkWell(
      onTap: () => _selectColor(color),
      child: Container(
        width: size,
        height: size,
        child: Center(
          child: Container(
            width: size - 10,
            height: size - 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.all(Radius.circular((size - 10) / 2)),
              border: color == _selectedColor ? Border.all(
                  color: Colors.black,
                  width: 2.0
              ) : const Border()
            ),
          ),
        ),
      ),
    );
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
    return FloatingActionButton.extended(
      label: Text("Speichern", style: TextStyle(color: Colors.white),),
      icon: Icon(Icons.save, color: Colors.white,),
      onPressed: _saveSubject,
      backgroundColor: Theme.of(context).primaryColor,
    );
  }
}
