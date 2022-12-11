import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/screens/timetable/add_subject_screen.dart';
import 'package:oth_app/widgets/timetable/subject_tile.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class SubjectsOverviewScreen extends StatefulWidget {
  static const routeName = '/subjects-overview-screen';

  const SubjectsOverviewScreen({Key key}) : super(key: key);

  @override
  _SubjectsOverviewScreenState createState() => _SubjectsOverviewScreenState();
}

class _SubjectsOverviewScreenState extends State<SubjectsOverviewScreen> {
  AppLocalizations _loc;
  List<Subject> _subjects;

  void _addSubject() {
    Navigator.of(context).pushNamed(AddSubjectScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
        child: _buildSubjects(),
      ),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      title: Text(_loc.timetable_subjects_overview_title.toUpperCase()),
      centerTitle: true,
      actions: <Widget>[
        _getFAB(),
      ],
    );
  }

  Widget _buildSubjects() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
      child: BlocBuilder<TimetableBloc, TimetableState>(
          bloc: BlocProvider.of<TimetableBloc>(context),
          builder: (BuildContext context, TimetableState state) {
            if (state is TimetableLoading) {
              return _buildTimetableLoadingState();
            } else if (state is TimetableLoaded) {
              _subjects = state.subjects;
              return _buildTimetableLoadedState();
            }
            return _buildDefaultErrorState();
          }),
    );
  }

  Widget _buildTimetableLoadingState() {
    return Container();
  }

  Widget _buildTimetableLoadedState() {
    return ListView.builder(
        itemCount: _subjects.length,
        itemBuilder: (context, index) {
          return SubjectTile(subject: _subjects[index]);
        });
  }

  Widget _buildDefaultErrorState() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(_loc.timetable_subjects_overview_error),
    );
  }

  Widget _getFAB() {
    return FloatingActionButton(
      onPressed: _addSubject,
      tooltip: _loc.timetable_subjects_overview_add_subject,
      child: const Icon(
        Icons.add,
        color: Colors.white,
      ),
      backgroundColor: Theme.of(context).primaryColor,
    );
  }
}
