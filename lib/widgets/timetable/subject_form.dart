import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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

  const SubjectForm({Key key, this.subject, this.onChanged}) : super(key: key);

  @override
  State<SubjectForm> createState() => _SubjectFormState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Subject>('subject', subject))
      ..add(
        ObjectFlagProperty<Function(String p1)>.has('onChanged', onChanged),
      );
  }
}

class _SubjectFormState extends State<SubjectForm> {
  AppLocalizations _loc;

  // @formatter:off
  static List<Color> defaultColors = [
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
  static const backgroundColor = Color.fromRGBO(189, 189, 189, 1);
  static const textColor = Color.fromRGBO(115, 115, 115, 1);
  static const borderRadius = 8.0;
  static const textFieldHeight = 48.0;
  static const foodSizeFilter = 16.0;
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

    unawaited(_setUsedAndShownColors());
    unawaited(_loadProfessors());

    _subject = widget.subject;
    if (_subject.color != null) {
      _selectedColor = _subject.color;
    }
    _professorController = TextEditingController(text: _subject.professor);
    _nameController = TextEditingController(text: _subject.name);
    _shortNameController = TextEditingController(text: _subject.shortName);
  }

  void _changeFieldFocus(
    BuildContext context,
    FocusNode currentFocus,
    FocusNode nextFocus,
  ) {
    currentFocus.unfocus();
    FocusScope.of(context).requestFocus(nextFocus);
  }

  Future<void> _setUsedAndShownColors() async {
    final List<Subject> subjects = await TimetableStore.instance.getAll();
    for (final Subject s in subjects) {
      _usedColors.add(s.color);
    }
    _selectedColor ??= defaultColors.firstWhere(
      (element) => !_usedColors.contains(element),
      orElse: () => defaultColors.first,
    );

    setState(() {});
  }

  Future<void> _loadProfessors() async {
    final List<Faculty> faculties = await FacultyStore.instance.getAll();
    for (final Faculty faculty in faculties) {
      if (faculty.professors != null && faculty.professors.isNotEmpty) {
        _professors.addAll(faculty.professors);
      }
    }
    _professors
        .sort((prof1, prof2) => prof1.longName.compareTo(prof2.longName));
  }

  List<String> _getProfSuggestions(String query) {
    final List<String> matches = List.empty(growable: true);
    for (final Professor prof in _professors) {
      if ((prof.foreName + prof.longName).length > 8) {
        matches.add('${prof.longName} ${prof.foreName}');
      }
    }

    matches.retainWhere((s) => s.toLowerCase().contains(query.toLowerCase()));
    return matches;
  }

  List<Lecture> _getNameSuggestions(String query) {
    final List<Lecture> lectureNames = [];
    for (final Lecture l in _lectures) {
      if (l.name.toLowerCase().contains(query.toLowerCase()) ||
          l.shortName.toLowerCase().contains(query.toLowerCase())) {
        lectureNames.add(l);
      }
    }
    lectureNames
        .sort((lecture1, lecture2) => lecture1.name.compareTo(lecture2.name));
    return lectureNames;
  }

  InputDecoration _getInputDecoration(String hintText) => InputDecoration(
        hintText: hintText,
        errorMaxLines: 1,
        errorText: 'Null',
        errorStyle: const TextStyle(fontSize: 0, color: Colors.transparent),
        contentPadding: hintText == _loc.timetable_subject_form_informations
            ? const EdgeInsets.only(left: 5, bottom: 6)
            : const EdgeInsets.only(left: 5, right: 4),
        border: InputBorder.none,
        hintStyle: TextStyle(
          color: hintText == _loc.timetable_subject_form_informations
              ? textColor
              : _error
                  ? Colors.red.shade700
                  : textColor,
        ),
      );

  BoxDecoration _getBoxDecoration() => const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
      );

  void _selectColor(Color color) {
    if (_selectedColor != color) {
      widget.onChanged('_');
    }
    setState(() {
      _selectedColor = color;
    });
  }

  String _validateName(String name) {
    if (name == null || name == '') {
      setState(() {
        _error = true;
      });
      return _loc.timetable_subject_form_validate_name;
    }
    return null;
  }

  String _validateShortName(String shortName) {
    if (shortName == null || shortName == '') {
      setState(() {
        _error = true;
      });
      return _loc.timetable_subject_form_validate_short_name;
    }
    return null;
  }

  String _validateProfessorAndColor(String professor) {
    if (professor == null || professor == '') {
      setState(() {
        _error = true;
      });
      return _loc.timetable_subject_form_validate_professor_and_color;
    }
    return null;
  }

  void _saveGeneralNote(String note) {
    _subject
      ..generalNote = note
      ..color = _selectedColor;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.all(Radius.circular(borderRadius)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 2,
            )
          ],
        ),
        child: _getSubjectFormFields(),
      ),
    );
  }

  Widget _getSubjectFormFields() => Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 4, bottom: 4),
              child: Text(
                _loc.timetable_subject_form_general_infos,
                style: const TextStyle(
                  fontSize: foodSizeFilter,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _getNameField(),
                  _getShortNameField(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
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

  Widget _getNameField() => Container(
        width: MediaQuery.of(context).size.width - 132,
        height: textFieldHeight,
        decoration: _getBoxDecoration(),
        child: BlocBuilder<LectureBloc, LectureState>(
          bloc: BlocProvider.of<LectureBloc>(context),
          builder: (context, state) {
            if (state is LectureLoading) {
              return _buildDefaultTextFormField();
            } else if (state is LectureLoaded) {
              _lectures = state.lectures;
              return _buildTypeAheadFormField();
            }
            return _buildDefaultTextFormField();
          },
        ),
      );

  Widget _buildDefaultTextFormField() => TextFormField(
        decoration: _getInputDecoration(_loc.timetable_subject_form_name),
        initialValue: _subject.name,
        focusNode: _nameFocus,
        textInputAction: TextInputAction.next,
        onFieldSubmitted: (_) {
          _changeFieldFocus(context, _nameFocus, _shortNameFocus);
        },
        validator: _validateName,
        onChanged: widget.onChanged,
        onSaved: (name) => _subject.name = name,
      );

  Widget _buildTypeAheadFormField() => TypeAheadFormField<Lecture>(
        itemBuilder: (context, suggestion) => ListTile(
          title: Text(suggestion.name),
        ),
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
        onSaved: (name) => _subject.name = name,
      );

  Widget _getNoItemsFoundWidget(BuildContext context) => Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          _loc.timetable_subject_form_no_recommendations,
          style: TextStyle(
            color: Theme.of(context).disabledColor,
            fontSize: foodSizeFilter,
          ),
        ),
      );

  Widget _getShortNameField() => Container(
        width: 75,
        height: textFieldHeight,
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
          onSaved: (shortName) => _subject.shortName = shortName,
        ),
      );

  Widget _getProfessorField() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          width: MediaQuery.of(context).size.width - 132,
          height: textFieldHeight,
          decoration: _getBoxDecoration(),
          child: TypeAheadFormField(
            itemBuilder: (context, suggestion) => ListTile(
              title: Text(suggestion),
            ),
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
            onSaved: (professor) => _subject.professor = professor,
          ),
        ),
      );

  Widget _getInfoField() => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Container(
          height: textFieldHeight * 2,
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

  Widget _getColorField() => SizedBox(
        width: 75,
        height: textFieldHeight,
        child: TextButton(
          onPressed: () async => showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(_loc.timetable_subject_color_select),
              content: SingleChildScrollView(
                child: BlockPicker(
                  pickerColor: _selectedColor,
                  onColorChanged: (color) {
                    _selectColor(color);
                    Navigator.of(context, rootNavigator: true).pop('dialog');
                  },
                  availableColors: defaultColors,
                ),
              ),
            ),
          ),
          style: TextButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            backgroundColor: _selectedColor,
          ),
          child: Text(
            _loc.timetable_subject_color,
            style: TextStyle(
              color:
                  _selectedColor == null || useWhiteForeground(_selectedColor)
                      ? const Color(0xffffffff)
                      : const Color(0xff000000),
            ),
          ),
        ),
      );
}
