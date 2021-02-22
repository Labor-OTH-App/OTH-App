import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:oth_app/blocs/lecture/lecture_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/meta/professor.dart';
import 'package:oth_app/models/timetable/lecture.dart';
import 'package:oth_app/models/timetable/subject.dart';

class SubjectForm extends StatefulWidget {
  final Subject subject;
  final Function(String) onChanged;

  SubjectForm({this.subject, this.onChanged});

  @override
  _SubjectFormState createState() => _SubjectFormState();
}

class _SubjectFormState extends State<SubjectForm> {

  static const DEFAULT_COLORS = [Color(0xffCCCC99), Color(0xffF0D700), Color(0xffF37623),
    Color(0xffD13D3D), Color(0xff660066), Color(0xff45A9A9), Color(0xff006633), Color(0xff4A78D3)];
  static const BACKGROUND_COLOR = Color.fromRGBO(189, 189, 189, 1);
  static const TEXT_COLOR = Color.fromRGBO(115, 115, 115, 1);
  static const BORDER_RADIUS = 8.0;
  static const TEXT_FIELD_HEIGHT = 48.0;
  static const FONT_SIZE_FILTER = 16.0;
  List<Color> _colors = [Color(0xffc280fc), Color(0xff1efc30), Color(0xff1eedfc), Color(0xff011bbf),
    Color(0xfffc1bf4), Color(0xfff26063), Color(0xfff2ab60), Color(0xffbab57e),
    Color(0xff8c6523), Color(0xffc0ef62), Color(0xff62ef96), Color(0xff84443e)];
  List<Color> _usedColors = [];
  List<Color> _shownColors = [];
  Color _selectedColor;
  bool _colorNotSet = false;
  bool _error = false;
  Subject _subject;
  List<Professor> _professors = [];
  List<Lecture> _lectures = [];
  TextEditingController _professorController;
  TextEditingController _nameController;
  TextEditingController _shortNameController;
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _shortNameFocus = FocusNode();
  final FocusNode _professorFocus = FocusNode();
  final FocusNode _informationFocus = FocusNode();

  @override
  void initState() {
    super.initState();

    _loadColors();
    _loadProfessors();

    _subject = widget.subject;
    if(_subject.color != null)
      _selectedColor = _subject.color;

    _professorController = TextEditingController(text: _subject.professor);
    _nameController = TextEditingController(text: _subject.name);
    _shortNameController = TextEditingController(text: _subject.shortName);
  }

  void _changeFieldFocus(BuildContext context, FocusNode currentFocus, FocusNode nextFocus) {
    currentFocus.unfocus();
    FocusScope.of(context).requestFocus(nextFocus);
  }

  Future _loadColors() async {
    await _setFacultyColors();

    await _setUsedAndShownColors();
  }

  Future _setFacultyColors() async {
    List<Faculty> faculties = await FacultyStore.instance.getAll();
    for(Faculty f in faculties) {
      if(f.color != null)
        _colors.add(f.color);
    }
  }

  Future _setUsedAndShownColors() async {
    List<Subject> subjects = await TimetableStore.instance.getAll();
    for(Subject s in subjects) {
      _usedColors.add(s.color);
    }

    _setShownColors();

    setState(() {});
  }

  void _setShownColors() {
    if(_colors.length > 12) {
      for(Color c in _usedColors) {
        _colors.removeWhere((element) => element == c);
      }
      _colors.shuffle();

      _subject = widget.subject;
      if(_subject.color != null) {
        _selectedColor = _subject.color;
        _shownColors.add(_selectedColor);
        _shownColors.addAll(_colors.sublist(0, 7));
      } else {
        _shownColors = _colors.sublist(0, 7);
      }
    }
  }

  Future _loadProfessors() async {
    List<Faculty> faculties = await FacultyStore.instance.getAll();
    for(Faculty faculty in faculties) {
      if(faculty.professors != null && faculty.professors.length != 0)
        _professors.addAll(faculty.professors);
    }
    _professors.sort((prof1, prof2) => prof1.longName.compareTo(prof2.longName));
  }
  
  List<String> _getProfSuggestions(String query) {
    List<String> matches = List();
    for (Professor prof in _professors) {
      if((prof.foreName + prof.longName).length > 8)
        matches.add("${prof.longName} ${prof.foreName}");
    }

    matches.retainWhere((s) => s.toLowerCase().contains(query.toLowerCase()));
    return matches;
  }

  List<Lecture> _getNameSuggestions(String query) {
    List<Lecture> lectureNames = [];
    for(Lecture l in _lectures) {
      if(l.name.toLowerCase().contains(query.toLowerCase()) || l.shortName.toLowerCase().contains(query.toLowerCase()))
        lectureNames.add(l);
    }
    lectureNames.sort((lecture1, lecture2) => lecture1.name.compareTo(lecture2.name));
    return lectureNames;
  }

  InputDecoration _getInputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      errorMaxLines: 1,
      errorText: "Null",
      errorStyle: TextStyle(fontSize: 0, color: Colors.transparent),
      contentPadding: hintText == "Informationen (optional)" ? const EdgeInsets.only(left: 5.0, top: 0, bottom: 6.0) : const EdgeInsets.only(left: 5.0, top: 0, right: 4.0),
      border: InputBorder.none,
      hintStyle: TextStyle(color: hintText == "Informationen (optional)" ? TEXT_COLOR : _error ? Colors.red.shade700 : TEXT_COLOR),
    );
  }

  BoxDecoration _getBoxDecoration() {
    return BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(BORDER_RADIUS))
    );
  }

  void _selectColor(Color color) {
    if(_selectedColor != color)
      widget.onChanged("_");
    setState(() {
      _selectedColor = color;
    });
  }

  String _validateName(String name) {
    if(name == null || name == "") {
      setState(() {
        _error = true;
      });
      return "Du musst den Namen der Veranstaltung angeben.";
    }
    return null;
  }

  void _saveName(String name) {
    _subject.name = name;
  }

  String _validateShortName(String shortName) {
    if(shortName == null || shortName == "") {
      setState(() {
        _error = true;
      });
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
    } else {
      setState(() {
        _colorNotSet = false;
      });
    }
    if(professor == null || professor == "") {
      setState(() {
        _error = true;
      });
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
    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Container(
        decoration: BoxDecoration(
            color: BACKGROUND_COLOR,
            borderRadius: const BorderRadius.all(Radius.circular(BORDER_RADIUS)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 2,
                spreadRadius: 0,
              )
            ]
        ),
        child: _getSubjectFormFields(),
      ),
    );
  }

  Widget _getSubjectFormFields() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4.0, top: 4.0, bottom: 4.0),
            child: Text("Allgemeine Infos", style: TextStyle(fontSize: FONT_SIZE_FILTER, fontWeight: FontWeight.w500),),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _getNameField(),
                _getShortNameField(),
              ],
            ),
          ),
          _getProfessorField(),
          _getInfoField(),
          _getColorField()
        ],
      ),
    );
  }

  Widget _getNameField() {
    return Container(
      width: MediaQuery.of(context).size.width - 132,
      height: TEXT_FIELD_HEIGHT,
      decoration: _getBoxDecoration(),
      child: BlocBuilder<LectureBloc, LectureState>(
          bloc: BlocProvider.of<LectureBloc>(context),
          builder: (BuildContext context, LectureState state) {
            if(state is LectureLoading) {
              return _buildDefaultTextFormField();
            } else if(state is LectureLoaded) {
              _lectures = state.lectures;
              return _buildTypeAheadFormField();
            }
            return _buildDefaultTextFormField();
          }
      ),
    );
  }

  Widget _buildDefaultTextFormField() {
    return TextFormField(
      decoration: _getInputDecoration("Name"),
      initialValue: _subject.name,
      focusNode: _nameFocus,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) {
        _changeFieldFocus(context, _nameFocus, _shortNameFocus);
      },
      validator: _validateName,
      onChanged: widget.onChanged,
      onSaved: _saveName,
    );
  }

  Widget _buildTypeAheadFormField() {
    return TypeAheadFormField<Lecture>(
      itemBuilder: (context, suggestion) {
        return ListTile(
          title: Text(suggestion.name),
        );
      },
      suggestionsCallback: _getNameSuggestions,
      noItemsFoundBuilder: _getNoItemsFoundWidget,
      onSuggestionSelected: (suggestion) {
        _nameController.text = suggestion.name;
        _shortNameController.text = suggestion.shortName;
        _changeFieldFocus(context, _nameFocus, _professorFocus);
      },
      textFieldConfiguration: TextFieldConfiguration(
          decoration: _getInputDecoration("Name"),
          onChanged: (text) {
            widget.onChanged(text);
          },
          controller: _nameController,
          focusNode: _nameFocus,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            _changeFieldFocus(context, _nameFocus, _shortNameFocus);
          },
      ),
      validator: _validateName,
      onSaved: _saveName,
    );
  }

  Widget _getNoItemsFoundWidget(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Text(
        "Keine Vorschläge gefunden...",
        style: TextStyle(
            color: Theme.of(context).disabledColor, fontSize: FONT_SIZE_FILTER),
      ),
    );
  }

  Widget _getShortNameField() {
    return Container(
      width: 75,
      height: TEXT_FIELD_HEIGHT,
      decoration: _getBoxDecoration(),
      child: TextFormField(
        decoration: _getInputDecoration("Kürzel"),
        controller: _shortNameController,
        focusNode: _shortNameFocus,
        textInputAction: TextInputAction.next,
        onFieldSubmitted: (_) {
          _changeFieldFocus(context, _shortNameFocus, _professorFocus);
        },
        validator: _validateShortName,
        onChanged: widget.onChanged,
        onSaved: _saveShortName,
      ),
    );
  }

  Widget _getProfessorField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        height: TEXT_FIELD_HEIGHT,
        decoration: _getBoxDecoration(),
        child: TypeAheadFormField(
          itemBuilder: (context, suggestion) {
            return ListTile(
              title: Text(suggestion),
            );
          },
          suggestionsCallback: _getProfSuggestions,
          noItemsFoundBuilder: _getNoItemsFoundWidget,
          onSuggestionSelected: (suggestion) {
            _professorController.text = suggestion;
            _changeFieldFocus(context, _professorFocus, _informationFocus);
          },
          textFieldConfiguration: TextFieldConfiguration(
              decoration: _getInputDecoration("Professor"),
              onChanged: (text) {
                widget.onChanged(text);
              },
              controller: _professorController,
              focusNode: _professorFocus,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) {
                _changeFieldFocus(context, _professorFocus, _informationFocus);
              },
          ),
          validator: _validateProfessorAndColor,
          onSaved: _saveProfessor,
        ),
      ),
    );
  }

  Widget _getInfoField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        height: TEXT_FIELD_HEIGHT * 2,
        decoration: _getBoxDecoration(),
        child: TextFormField(
          decoration: _getInputDecoration("Informationen (optional)"),
          initialValue: _subject.generalNote,
          focusNode: _informationFocus,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) {
            _changeFieldFocus(context, _informationFocus, FocusNode());
          },
          maxLines: null,
          keyboardType: TextInputType.multiline,
          onChanged: widget.onChanged,
          onSaved: _saveGeneralNote,
        ),
      ),
    );
  }

  Widget _getColorField() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        height: TEXT_FIELD_HEIGHT * 1.3,
        decoration: _getBoxDecoration(),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _getColors(context),
        ),
      ),
    );
  }

  List<Widget> _getColors(BuildContext context) {
    List<Widget> colorWidgets = [
      Padding(
        padding: const EdgeInsets.only(left: 5.0, right: 0.0),
        child: Text("Farbe", style: TextStyle(fontSize: FONT_SIZE_FILTER, color: _colorNotSet ? Colors.red.shade700 : TEXT_COLOR),),
      )
    ];
    if(_shownColors.length > 0) {
      for(Color c in _shownColors) {
        colorWidgets.add(_getColorContainer(c, context));
      }
    } else {
      for(Color c in DEFAULT_COLORS) {
        colorWidgets.add(_getColorContainer(c, context));
      }
    }
    return colorWidgets;
  }

  Widget _getColorContainer(Color color, BuildContext context) {
    double size;
    if(color == _selectedColor)
      size = TEXT_FIELD_HEIGHT;
    else
      size = TEXT_FIELD_HEIGHT - 4;
    return InkWell(
      onTap: () => _selectColor(color),
      child: Center(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.all(Radius.circular(size / 2)),
              border: color == _selectedColor ? Border.all(
                  color: TEXT_COLOR,
                  width: 2.0
              ) : const Border()
          ),
        ),
      ),
    );
  }
}
