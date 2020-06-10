import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/faculties/faculty_bloc.dart';
import 'package:oth_app/blocs/faculties/faculty_event.dart';

class DataHelper {
  static void initBlocs(BuildContext context) async {
    _initFaculties(context);
  }

  static void _initFaculties(BuildContext context) {
    FacultyBloc facultyBloc = BlocProvider.of<FacultyBloc>(context);
    facultyBloc.add(InitFaculties());
  }
}