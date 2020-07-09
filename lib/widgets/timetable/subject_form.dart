import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_state.dart';
import 'package:oth_app/models/news_feed/faculty.dart';
import 'package:oth_app/models/timetable/subject.dart';

class SubjectForm extends StatefulWidget {
  final Subject subject;

  SubjectForm({this.subject});

  @override
  _SubjectFormState createState() => _SubjectFormState();
}

class _SubjectFormState extends State<SubjectForm> {

  static const DEFAULT_COLORS = [Color(0xCCCC99), Color(0xF0D700), Color(0xF37623), Color(0xD13D3D), Color(0x660066), Color(0x45A9A9), Color(0x006633), Color(0x4A78D3)];
  Color _selectedColor;
  bool _colorNotSet = false;
  Subject _subject;

  @override
  void initState() {
    super.initState();

    _subject = widget.subject;
    if(_subject.color != null)
      _selectedColor = _subject.color;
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

  String _validateProfessorAndColor(String professor) {
    if(_selectedColor == null) {
      setState(() {
        _colorNotSet = true;
      });
    }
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

    _subject.color = _selectedColor;
  }

  @override
  Widget build(BuildContext context) {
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
          validator: _validateProfessorAndColor,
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
                child: Text("Farbe", style: TextStyle(fontSize: 16, color: _colorNotSet ? Colors.red : Colors.black),),
              ),
              _getColors(context),
            ],
          ),
        )
      ],
    );
  }

  Widget _getColors(BuildContext context) {
    List<Widget> colorWidgets = [];
    DataBloc dataBloc = BlocProvider.of<DataBloc>(context);
    DataState currentState = dataBloc.state;
    if(currentState is DataLoaded) {
      for(Faculty f in currentState.faculties) {
        if(f.color != null)
          colorWidgets.add(_getColorContainer(f.color, context));
      }
    } else {
      for(Color c in DEFAULT_COLORS) {
        colorWidgets.add(_getColorContainer(c, context));
      }
    }
    return Row(
      children: colorWidgets,
    );
  }

  Widget _getColorContainer(Color color, BuildContext context) {
    double size = (MediaQuery.of(context).size.width - 32) / 8;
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
                    width: 3.0
                ) : const Border()
            ),
          ),
        ),
      ),
    );
  }
}
