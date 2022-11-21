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
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SubjectForm extends StatefulWidget {
  final Subject subject;
  final Function(String) onChanged;

  const SubjectForm({Key key, this.subject, this.onChanged}) : super(key: key);

  @override
  _SubjectFormState createState() => _SubjectFormState();
}

class _SubjectFormState extends State<SubjectForm> {
  AppLocalizations _loc;

  // @formatter:off
  static var defaultColors = [
    Colors.red,
    Colors.pink,
    Colors.purple,
    Colors.deepPurple,
    Colors.indigo,
    Colors.blue,
    Colors.lightBlue,
    Colors.cyan,
    Colors.teal,
    Colors.green,
    Colors.lightGreen,
    Colors.lime,
    Colors.yellow,
    Colors.amber,
    Colors.orange,
    Colors.deepOrange,
    Colors.brown,
    Colors.grey,
    Colors.blueGrey,
    Colors.black,
  ].map((e) => Color(e.value)).toList();

  // @formatter:on
  static const BACKGROUND_COLOR = Color.fromRGBO(189, 189, 189, 1);
  static const TEXT_COLOR = Color.fromRGBO(115, 115, 115, 1);
  static const BORDER_RADIUS = 8.0;
  static const TEXT_FIELD_HEIGHT = 48.0;
  static const FONT_SIZE_FILTER = 16.0;
  final List<Color> _usedColors = [];
  Color _selectedColor;
  bool _error = false;
  Subject _subject;
  final List<Professor> _professors = [];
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

    _setUsedAndShownColors();
    _loadProfessors();

    _subject = widget.subject;
    if (_subject.color != null) {
      _selectedColor = _subject.color;
    }
    _professorController = TextEditingController(text: _subject.professor);
    _nameController = TextEditingController(text: _subject.name);
    _shortNameController = TextEditingController(text: _subject.shortName);
  }

  void _changeFieldFocus(
      BuildContext context, FocusNode currentFocus, FocusNode nextFocus) {
    currentFocus.unfocus();
    FocusScope.of(context).requestFocus(nextFocus);
  }

  Future _setUsedAndShownColors() async {
    List<Subject> subjects = await TimetableStore.instance.getAll();
    for (Subject s in subjects) {
      _usedColors.add(s.color);
    }
    _selectedColor ??= defaultColors.firstWhere(
        (element) => !_usedColors.contains(element),
        orElse: () => defaultColors.first);

    setState(() {});
  }

  Future _loadProfessors() async {
    List<Faculty> faculties = await FacultyStore.instance.getAll();
    for (Faculty faculty in faculties) {
      if (faculty.professors != null && faculty.professors.isNotEmpty) {
        _professors.addAll(faculty.professors);
      }
    }
    _professors
        .sort((prof1, prof2) => prof1.longName.compareTo(prof2.longName));
  }

  List<String> _getProfSuggestions(String query) {
    List<String> matches = List.empty(growable: true);
    for (Professor prof in _professors) {
      if ((prof.foreName + prof.longName).length > 8) {
        matches.add("${prof.longName} ${prof.foreName}");
      }
    }

    matches.retainWhere((s) => s.toLowerCase().contains(query.toLowerCase()));
    return matches;
  }

  List<Lecture> _getNameSuggestions(String query) {
    List<Lecture> lectureNames = [];
    for (Lecture l in _lectures) {
      if (l.name.toLowerCase().contains(query.toLowerCase()) ||
          l.shortName.toLowerCase().contains(query.toLowerCase())) {
        lectureNames.add(l);
      }
    }
    lectureNames
        .sort((lecture1, lecture2) => lecture1.name.compareTo(lecture2.name));
    return lectureNames;
  }

  InputDecoration _getInputDecoration(String hintText) {
    return InputDecoration(
      hintText: hintText,
      errorMaxLines: 1,
      errorText: "Null",
      errorStyle: const TextStyle(fontSize: 0, color: Colors.transparent),
      contentPadding: hintText == _loc.timetable_subject_form_informations
          ? const EdgeInsets.only(left: 5.0, top: 0, bottom: 6.0)
          : const EdgeInsets.only(left: 5.0, top: 0, right: 4.0),
      border: InputBorder.none,
      hintStyle: TextStyle(
          color: hintText == _loc.timetable_subject_form_informations
              ? TEXT_COLOR
              : _error
                  ? Colors.red.shade700
                  : TEXT_COLOR),
    );
  }

  BoxDecoration _getBoxDecoration() {
    return const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(BORDER_RADIUS)));
  }

  void _selectColor(Color color) {
    if (_selectedColor != color) widget.onChanged("_");
    setState(() {
      _selectedColor = color;
    });
  }

  String _validateName(String name) {
    if (name == null || name == "") {
      setState(() {
        _error = true;
      });
      return _loc.timetable_subject_form_validate_name;
    }
    return null;
  }

  void _saveName(String name) {
    _subject.name = name;
  }

  String _validateShortName(String shortName) {
    if (shortName == null || shortName == "") {
      setState(() {
        _error = true;
      });
      return _loc.timetable_subject_form_validate_short_name;
    }
    return null;
  }

  void _saveShortName(String shortName) {
    _subject.shortName = shortName;
  }

  String _validateProfessorAndColor(String professor) {
    if (professor == null || professor == "") {
      setState(() {
        _error = true;
      });
      return _loc.timetable_subject_form_validate_professor_and_color;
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
    _loc = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(right: 16.0),
      child: Container(
        decoration: const BoxDecoration(
            color: BACKGROUND_COLOR,
            borderRadius: BorderRadius.all(Radius.circular(BORDER_RADIUS)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 2,
                spreadRadius: 0,
              )
            ]),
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
            child: Text(
              _loc.timetable_subject_form_general_infos,
              style: const TextStyle(
                  fontSize: FONT_SIZE_FILTER, fontWeight: FontWeight.w500),
            ),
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
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _getProfessorField(),
                _getColorField(),
              ],
            ),
          ),
          _getInfoField(),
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
            if (state is LectureLoading) {
              return _buildDefaultTextFormField();
            } else if (state is LectureLoaded) {
              _lectures = state.lectures;
              return _buildTypeAheadFormField();
            }
            return _buildDefaultTextFormField();
          }),
    );
  }

  Widget _buildDefaultTextFormField() {
    return TextFormField(
      decoration: _getInputDecoration(_loc.timetable_subject_form_name),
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
        decoration: _getInputDecoration(_loc.timetable_subject_form_name),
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
        _loc.timetable_subject_form_no_recommendations,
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
        decoration:
            _getInputDecoration(_loc.timetable_subject_form_abbreviation),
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
        width: MediaQuery.of(context).size.width - 132,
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
            decoration:
                _getInputDecoration(_loc.timetable_subject_form_professor),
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
          decoration:
              _getInputDecoration(_loc.timetable_subject_form_informations),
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
    return SizedBox(
      width: 75,
      height: TEXT_FIELD_HEIGHT,
      child: TextButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text(_loc.timetable_subject_color_select),
                  content: SingleChildScrollView(
                    child: BlockPicker(
                      pickerColor: _selectedColor,
                      onColorChanged: (color) {
                        _selectColor(color);
                        Navigator.of(context, rootNavigator: true)
                            .pop('dialog');
                      },
                      availableColors: defaultColors,
                    ),
                  ),
                );
              },
            );
          },
          child: Text(_loc.timetable_subject_color,
              style: TextStyle(
                  color: _selectedColor == null ||
                          useWhiteForeground(_selectedColor)
                      ? const Color(0xffffffff)
                      : const Color(0xff000000))),
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(BORDER_RADIUS),
            ),
            backgroundColor: _selectedColor,
          )),
    );
  }
}
