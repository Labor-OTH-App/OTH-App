import 'package:flutter/material.dart';
import 'package:oth_app/models/timetable/occurrence.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/widgets/timetable/occurrence_form.dart';

class AddSubjectScreen extends StatefulWidget {
  static const routeName = '/add-subject-screen';

  @override
  _AddSubjectScreenState createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {

  final _formKey = GlobalKey<FormState>();
  Subject _subject;
  Color _selectedColor;
  int _newOccurrenceCounter = 1;


  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _subject = ModalRoute.of(context).settings.arguments;
  }

  bool _newSubject() {
    return _subject == null;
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

  String _validateShortName(String shortName) {
    if(shortName == null || shortName == "") {
      return "Du musst ein Kürzel angeben.";
    }
    return null;
  }

  String _validateProfessor(String professor) {
    if(professor == null || professor == "") {
      return "Du musst einen Professor angeben.";
    }
    return null;
  }

  void _addOccurrence() {
   setState(() {
     _newOccurrenceCounter++;
   });
  }

  void _saveSubject() {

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
    return Form(
      key: _formKey,
      child: ListView(
        children: _getListView(),
      ),
    );
  }

  List<Widget> _getListView() {
    List<Widget> widgets = [];
    widgets.add(_getSubjectForm());
    widgets.add(Text("Vorkommen", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),));
    if(!_newSubject()) {
      for (Occurrence occurrence in _subject.occurrences) {
        widgets.add(OccurrenceForm(occurrence: occurrence,));
      }
    } else {
      for (int i = 0; i < _newOccurrenceCounter; i++) {
        widgets.add(OccurrenceForm());
      }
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
                initialValue: _newSubject() ? null : _subject.name,
                validator: _validateName,
              ),
            ),
            Container(
              width: 80,
              child: TextFormField(
                decoration: InputDecoration(
                    hintText: "Kürzel",
                    labelText: "Kürzel"
                ),
                initialValue: _newSubject() ? null : _subject.shortName,
                validator: _validateShortName,
              ),
            )
          ],
        ),
        TextFormField(
          decoration: InputDecoration(
              hintText: "Professor",
              labelText: "Name des Professors"
          ),
          initialValue: _newSubject() ? null : _subject.professor,
          validator: _validateProfessor,
        ),
        TextFormField(
          decoration: InputDecoration(
              hintText: "Notiz",
              labelText: "Allgemeine Notiz",
          ),
          initialValue: _newSubject() ? null : _subject.generalNote,
          maxLines: null,
          keyboardType: TextInputType.multiline,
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
