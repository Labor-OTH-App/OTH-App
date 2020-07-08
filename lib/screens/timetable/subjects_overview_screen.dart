import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_bloc.dart';
import 'package:oth_app/blocs/timetable/timetable_state.dart';
import 'package:oth_app/models/timetable/subject.dart';
import 'package:oth_app/screens/timetable/add_subject_screen.dart';
import 'package:oth_app/widgets/timetable/delete_subject_dialog.dart';

class SubjectsOverviewScreen extends StatefulWidget {
  static const routeName = '/subjects-overview-screen';

  @override
  _SubjectsOverviewScreenState createState() => _SubjectsOverviewScreenState();
}

class _SubjectsOverviewScreenState extends State<SubjectsOverviewScreen> {

  static const SUBJECT_TILE_COLOR = Color.fromRGBO(242, 242, 242, 1);
  static const SUBJECT_TILE_HEIGHT = 80.0;
  static const SUBJECT_TILE_BORDER_RADIUS = 8.0;
  static const NAME_FONT_SIZE = 18.0;
  static const PROF_FONT_SIZE = 15.0;
  static const COLOR_CONTAINER_WIDTH = 14.0;
  static const DELETE_BUTTON_CONTAINER_WIDTH = 60.0;
  static const DELETE_BUTTON_WIDTH = DELETE_BUTTON_CONTAINER_WIDTH - 20;
  List<Subject> _subjects;

  void _editSubject(Subject subject) {
    Navigator.of(context).pushNamed(AddSubjectScreen.routeName, arguments: subject);
  }

  void _addSubject() {
    Navigator.of(context).pushNamed(AddSubjectScreen.routeName);
  }

  void _deleteSubject(Subject subject) async {
    showDialog(
        context: context,
        builder: (BuildContext ctx) {
          return DeleteSubjectDialog(subject: subject);
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
        child: _buildSubjects(),
      ),
      floatingActionButton: _getFAB(),
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      title: const Center(child: Text('Fächer')),
    );
  }

  Widget _buildSubjects() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0.0),
      child: BlocBuilder<TimetableBloc, TimetableState>(
          bloc: BlocProvider.of<TimetableBloc>(context),
          builder: (BuildContext context, TimetableState state) {
            if(state is TimetableLoading) {
              return _buildTimetableLoadingState();
            } else if(state is TimetableLoaded) {
              _subjects = state.subjects;
              return _buildTimetableLoadedState();
            }
            return _buildDefaultErrorState();
          }
      ),
    );
  }

  Widget _buildTimetableLoadingState() {
    return Container();
  }

  Widget _buildTimetableLoadedState() {
    return ListView.builder(
      itemCount: _subjects.length,
      itemBuilder: (context, index) {
        return _subjectListTile(_subjects[index]);
      }
    );
  }

  Widget _subjectListTile(Subject subject) {
    return InkWell(
      onTap: () => _editSubject(subject),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Container(
          height: SUBJECT_TILE_HEIGHT,
          decoration: BoxDecoration(
            color: SUBJECT_TILE_COLOR,
            borderRadius: const BorderRadius.all(Radius.circular(SUBJECT_TILE_BORDER_RADIUS)),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 2,
                spreadRadius: 0,
              )
            ]
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: COLOR_CONTAINER_WIDTH,
                    decoration: BoxDecoration(
                      border: Border.all(
                          color: subject.color,
                          width: COLOR_CONTAINER_WIDTH / 2,
                          style: BorderStyle.solid
                      ),
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(SUBJECT_TILE_BORDER_RADIUS),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      width: MediaQuery.of(context).size.width - COLOR_CONTAINER_WIDTH - DELETE_BUTTON_CONTAINER_WIDTH - 48.0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(subject.name, style: TextStyle(fontSize: NAME_FONT_SIZE),),
                          Text(subject.professor, style: TextStyle(fontSize: PROF_FONT_SIZE),),
                        ],
                      ),
                    ),
                  )
                ],
              ),
              InkWell(
                onTap: () => _deleteSubject(subject),
                child: Container(
                  width: DELETE_BUTTON_CONTAINER_WIDTH,
                  child: Center(
                    child: Container(
                      height: DELETE_BUTTON_WIDTH,
                      width: DELETE_BUTTON_WIDTH,
                      decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(Radius.circular(DELETE_BUTTON_WIDTH / 2)),
                          color: Colors.white
                      ),
                      child: Center(child: Icon(Icons.delete, color: Theme.of(context).primaryColor,))
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultErrorState() {
    return Center(
      child: Text("Error"),
    );
  }

  Widget _getFAB() {
    return FloatingActionButton(
      onPressed: _addSubject,
      child: Icon(
        Icons.add,
        color: Colors.white,
      ),
      backgroundColor: Theme.of(context).primaryColor,
    );
  }
}
