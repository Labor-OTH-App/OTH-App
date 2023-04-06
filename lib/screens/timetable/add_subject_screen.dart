import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_event.dart';
import 'package:oth_app/data/timetable_store.dart';
import 'package:oth_app/helpers/calendar/date_helper.dart';
import 'package:oth_app/helpers/notifications_helper.dart';
import 'package:oth_app/helpers/timetable/timetable_date_helper.dart';
import 'package:oth_app/helpers/timetable/timetable_timechange_helper.dart';
import 'package:oth_app/logger/logger.dart';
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
  const AddSubjectScreen({Key key}) : super(key: key);

  static const routeName = '/add-subject-screen';

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  final _formKey = GlobalKey<FormState>();

  AppLocalizations _loc;
  Subject _subject;
  int _newOccurrences;
  int _hiddenOccurrences = 0;
  bool _changed = false;
  int _existingOccurrences = 0;
  DateTime _timeSlotStartDate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final AddSubjectScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;
    if (arguments != null) {
      _timeSlotStartDate ??= arguments.timeSlotStartDate;
      _subject ??= arguments.subject;
    }
    if (_subject == null) {
      _subject = Subject(
        id: const Uuid().v1(),
        name: '',
        shortName: '',
        professor: '',
        generalNote: '',
        occurrences: <Occurrence>[],
      );
      _newOccurrences = 1;
    } else {
      _existingOccurrences = _subject.occurrences.length;
      _newOccurrences = 0;
    }
  }

  Future<bool> _onWillPop() async {
    if (_changed ||
        (_existingOccurrences != _subject.occurrences.length &&
            _subject.occurrences.isNotEmpty)) {
      return _showNotSavedDialog();
    } else {
      for (final occ in _subject.occurrences) {
        occ.isDeleted = false;
      }
      return true;
    }
  }

  Future<bool> _showNotSavedDialog() async => showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(_loc.timetable_add_subject_dialog_not_saved_title),
          content: Text(_loc.timetable_add_subject_dialog_not_saved_content),
          actions: <Widget>[
            TextButton(
              child: Text(
                _loc.timetable_add_subject_dialog_not_saved_cancel,
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            TextButton(
              child: Text(
                _loc.timetable_add_subject_dialog_not_saved_leave,
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
              onPressed: () {
                for (final occ in _subject.occurrences) {
                  occ.isDeleted = false;
                }
                Navigator.of(context).pop(true);
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            )
          ],
        ),
      );

  void _addOccurrence() {
    setState(() {
      _newOccurrences++;
    });
  }

  void _saveOccurrences(Occurrence occ, bool deleted) {
    final index =
        _subject.occurrences.indexWhere((element) => element.id == occ.id);
    if (index != -1) {
      if (deleted) {
        _subject.occurrences.removeAt(index);
      } else {
        _subject.occurrences[index] = occ;
      }
    } else if (!deleted) {
      _subject.occurrences.add(occ);
    }
  }

  void _onChanged(String _) {
    _changed = true;
  }

  void _onDeleted(Occurrence occurrence, bool last) {
    final index = _subject.occurrences
        .indexWhere((element) => element.id == occurrence.id);
    if (index != -1) {
      if (last) {
        setState(() {
          _existingOccurrences--;
        });
      } else {
        _existingOccurrences--;
      }
      _subject.occurrences[index].isDeleted = true;
    } else if (index == -1) {
      if (last) {
        setState(() {
          _hiddenOccurrences++;
        });
      } else {
        _hiddenOccurrences++;
      }
    }
  }

  Future<void> _saveSubject() async {
    if (_formKey.currentState.validate()) {
      _formKey.currentState.save();

      if (_subject.color == null) {
        unawaited(_showMissingInformationDialog());
        return;
      }

      if (getWeekDayIndexFromDate(context, _subject.occurrences[0].startTime) ==
          Day.sunday.index) {
        unawaited(_showNoSundaysDialog());
        return;
      }

      if (_newOccurrences + _existingOccurrences - _hiddenOccurrences < 1) {
        unawaited(_showMissingOccurrenceDialog());
        return;
      }

      // check if subject already exists
      final editMode = await TimetableStore.instance.get(_subject.id) != null;

      await _saveTimetableOccurrences();

      await TimetableStore.instance.update(_subject);

      if (mounted) {
        BlocProvider.of<TimetableBloc>(context).add(UpdateTimetable());
        // if we are editing we can pop TimeTableOccurrence dialog
        // so we are back in calendar after saving
        if (editMode) {
          Navigator.of(context).pop();
        }
        Navigator.of(context).pop();
      }
    } else {
      unawaited(_showMissingInformationDialog());
    }
  }

  Future<void> _showMissingOccurrenceDialog() async => _showMissingDialog(
        _loc.timetable_add_subject_dialog_missing_occurrence_title,
        _loc.timetable_add_subject_dialog_missing_occurrence_content,
      );

  Future<void> _showMissingInformationDialog() async => _showMissingDialog(
        _loc.timetable_add_subject_dialog_missing_informations_title,
        _loc.timetable_add_subject_dialog_missing_informations_content,
      );

  Future<void> _showNoSundaysDialog() async => _showMissingDialog(
        _loc.timetable_add_subject_dialog_missing_informations_title,
        _loc.timetable_occurrence_form_validate_day_not_sundays,
      );

  Future<void> _showMissingDialog(String title, String content) async =>
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: <Widget>[
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text(
                _loc.timetable_add_subject_dialog_missing_okay,
                style: TextStyle(color: Theme.of(context).primaryColor),
              ),
            )
          ],
        ),
      );

  Future<void> _saveTimetableOccurrences() async {
    final originalSubject = await TimetableStore.instance.get(_subject.id);

    // Delete notifications
    if (originalSubject != null) {
      for (final occ in _subject.occurrences) {
        final origOcc = originalSubject.occurrences
            .firstWhere((origOcc) => origOcc.id == occ.id, orElse: () => null);
        if (origOcc != null && origOcc.reminder) {
          if (occ.reminder || _changed || occ.isDeleted) {
            for (final ttOcc in occ.timetableOccurrences) {
              await flutterLocalNotificationsPlugin.cancel(ttOcc.id.hashCode);
            }
          }
        }
      }
    }

    // Remove deleted Occurrences
    _subject.occurrences =
        _subject.occurrences.where((occ) => !(occ.isDeleted ?? false)).toList();

    // Save Timetable Occurrences
    for (final occ in _subject.occurrences) {
      await _createTimetableOccurrences(occ);
    }
  }

  Future<void> _createTimetableOccurrences(Occurrence newOcc) async {
    final currentPeriod = await getCurrentPeriod();

    var repeatingDays = 0;

    switch (newOcc.repetition) {
      case Repetition.once:
        repeatingDays = 0;
        break;

      case Repetition.weekly:
        // Repetition starts at the beginning of the semester
        final weeksFromSemStartInDays = (-1) *
            ((newOcc.startTime.difference(currentPeriod.start).inDays ~/ 7) *
                7);
        newOcc.startTime =
            changeDaysSecure(newOcc.startTime, weeksFromSemStartInDays);
        newOcc.endTime =
            changeDaysSecure(newOcc.endTime, weeksFromSemStartInDays);

        repeatingDays = 7;
        break;
        break;

      case Repetition.twoWeekly:
        repeatingDays = 14;
        break;

      case Repetition.fourWeekly:
        repeatingDays = 28;
        break;
    }

    await addTimetableOccurrences(repeatingDays, newOcc, currentPeriod);
  }

  Future<SemesterPeriod> getCurrentPeriod() async {
    final state = BlocProvider.of<MetaDataBloc>(context).state;
    List<SemesterPeriod> periods;
    if (state is MetaDataLoaded) {
      periods = state.metaData.semesterPeriods;
    } else {
      final loading = LoadingIndicator(context);
      unawaited(loading.show(context));
      try {
        periods = (await MetaDataService().getMetaData()).semesterPeriods;
      } on Exception catch (error, stacktrace) {
        AppLogger.e('Error while getting current period.', error, stacktrace);

        // Display Error SnackBar
        final errorSnackBar = SnackBar(
          content: Text(_loc.timetable_add_subject_error),
          duration: const Duration(seconds: 10),
        );
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(errorSnackBar);
      } finally {
        loading.hide();
      }
    }

    return periods.firstWhere(
      (period) =>
          period.start.isBefore(DateTime.now()) &&
          period.end.isAfter(DateTime.now()),
    );
  }

  Future<void> addTimetableOccurrences(
    int repeatingDays,
    Occurrence newOcc,
    SemesterPeriod currentPeriod,
  ) async {
    newOcc.timetableOccurrences = <TimetableOccurrence>[];
    var i = 0;
    do {
      final newTtOcc = TimetableOccurrence(
        id: const Uuid().v1(),
        room: newOcc.room,
        name: _subject.name,
        shortName: _subject.shortName,
        exercise: newOcc.exercise,
        professor: _subject.professor,
        startTime: changeDaysSecure(newOcc.startTime, i * repeatingDays),
        endTime: changeDaysSecure(newOcc.endTime, i * repeatingDays),
      );

      newOcc.timetableOccurrences.add(newTtOcc);
      if (newOcc.reminder) {
        await scheduleTimetableOccurrenceNotification(_subject, newTtOcc);
      }

      i++;
    } while (changeDaysSecure(newOcc.endTime, i * repeatingDays)
            .isBefore(currentPeriod.end) &&
        repeatingDays > 0);
  }

  Widget _buildAppBar() => AppBar(
        title: Text(_loc.timetable_add_subject_title.toUpperCase()),
        centerTitle: true,
      );

  Widget _buildForm() => WillPopScope(
        onWillPop: _onWillPop,
        child: Form(
          key: _formKey,
          child: ListView(
            children: _getListView(),
          ),
        ),
      );

  List<Widget> _getListView() {
    final basic = <Widget>[
      SubjectForm(
        subject: _subject,
        onChanged: _onChanged,
      )
    ];

    var last = false;

    for (var i = 0; i < _subject.occurrences.length; i++) {
      if (_newOccurrences == _hiddenOccurrences &&
          (i + 1) == _existingOccurrences) {
        last = true;
      }

      basic.add(
        OccurrenceForm(
          occurrence: _subject.occurrences[i],
          onSaved: _saveOccurrences,
          onChanged: _onChanged,
          onDeleted: _onDeleted,
          onAdded: _addOccurrence,
          last: last,
        ),
      );
    }

    for (var i = 0; i < (_newOccurrences - _hiddenOccurrences); i++) {
      if (i + 1 == (_newOccurrences - _hiddenOccurrences)) {
        last = true;
      }
      basic.add(
        OccurrenceForm(
          timeSlotStartDate: _timeSlotStartDate,
          onSaved: _saveOccurrences,
          onChanged: _onChanged,
          onDeleted: _onDeleted,
          onAdded: _addOccurrence,
          last: last,
        ),
      );
    }

    if (_newOccurrences == _hiddenOccurrences && _existingOccurrences == 0) {
      basic.add(_getAddButton());
    }

    return basic;
  }

  Widget _getAddButton() => Padding(
        padding: const EdgeInsets.only(top: 16, right: 16),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 56,
            width: 56,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(28)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 2,
                )
              ],
            ),
            child: IconButton(
              icon: Icon(
                Icons.add,
                color: Theme.of(context).primaryColor,
              ),
              onPressed: _addOccurrence,
            ),
          ),
        ),
      );

  Widget _getFAB() => FloatingActionButton(
        tooltip: _loc.timetable_add_subject_fab_tooltip,
        onPressed: _saveSubject,
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(
          Icons.save,
          color: Colors.white,
        ),
      );

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 0, 0),
        child: _buildForm(),
      ),
      floatingActionButton: _getFAB(),
    );
  }
}
