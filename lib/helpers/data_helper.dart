import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/data/data_bloc.dart';
import 'package:oth_app/blocs/data/data_event.dart';

class DataHelper {
  static void initBlocs(BuildContext context) async {
    _initData(context);
  }

  static void _initData(BuildContext context) {
    DataBloc dataBloc = BlocProvider.of<DataBloc>(context);
    dataBloc.add(InitData());
  }
}