import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/faculties/faculty_bloc.dart';
import 'package:oth_app/blocs/faculties/faculty_event.dart';
import 'package:oth_app/blocs/faculties/faculty_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/models/faculty.dart';

class FacultyFilterDialog extends StatefulWidget {
  final VoidCallback onSaved;

  FacultyFilterDialog({@required this.onSaved});

  @override
  _FacultyFilterDialogState createState() => _FacultyFilterDialogState();
}

class _FacultyFilterDialogState extends State<FacultyFilterDialog> {

  List<Faculty> _faculties = [];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("News Feed Auswahl"),
      content: BlocBuilder(
        bloc: BlocProvider.of<FacultyBloc>(context),
        builder: (BuildContext context, FacultyState state) {
          if (state is FacultyUninitialized) {
            return _getLoadingContent();
          } else if (state is FacultiesLoading) {
            return _getLoadingContent();
          } else if (state is FacultiesLoaded) {
            for(Faculty f in state.faculties) {
              _faculties.add(Faculty.fromJson(f.toMap()));
            }
            return FacultyList(faculties: _faculties);
          } else if (state is FacultiesFailed) {
            return _getErrorContent();
          }

          return _getErrorContent();
        },
      ),
      actions: <Widget>[
        FlatButton(
          child: Text('Abbrechen', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        FlatButton(
          child: Text('Ok', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () async {
            if(_faculties.length > 0) {
              await FacultyStore.instance.update(_faculties, saveFeedSelection: false);
              widget.onSaved();
              BlocProvider.of<FacultyBloc>(context).add(UpdateFaculties());
            }
            Navigator.of(context).pop();
          },
        )
      ],
    );
  }
  Widget _getLoadingContent() {
    return Center(child: CircularProgressIndicator(),);
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text("Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal."),
    );
  }
}

class FacultyList extends StatefulWidget {
  final List<Faculty> faculties;

  FacultyList({@required this.faculties});

  @override
  _FacultyListState createState() => _FacultyListState();
}

class _FacultyListState extends State<FacultyList> {

  List<Faculty> _faculties;

  @override
  void initState() {
    super.initState();
    _faculties = widget.faculties;
  }

  void _handleAllSelected(bool allSelected) {
    if(allSelected) {
      for(int i = 0; i < _faculties.length; i++) {
        setState(() {
          _faculties[i].selectedInFeed = true;
        });
      }
    } else {
      for(int i = 0; i < _faculties.length; i++) {
        setState(() {
          _faculties[i].selectedInFeed = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.9,
      child: ListView.builder(
        shrinkWrap: true,
        primary: true,
        itemCount: _faculties.length + 1,
        itemBuilder: (context, index) {
          if(index == 0) {
            return CheckboxListTile(
              activeColor: Theme.of(context).primaryColor,
              value: _faculties.every((faculty) {
                return faculty.selectedInFeed == true;
              }),
              onChanged: (allSelected) => _handleAllSelected(allSelected),
              title: const Text('Alle auswählen'),
            );
          } else if(!["BAU", "ASG"].contains(_faculties[index - 1].identifier)) {
            return CheckboxListTile(
              activeColor: Theme
                  .of(context)
                  .primaryColor,
              value: _faculties[index - 1].selectedInFeed,
              onChanged: (changedValue) async {
                setState(() {
                  _faculties[index - 1].selectedInFeed = changedValue;
                });
              },
              title: Text(_faculties[index - 1].name),
            );
          } else {
            return CheckboxListTile(
              activeColor: Theme
                  .of(context)
                  .primaryColor,
              value: _faculties[index - 1].selectedInFeed,
              title: Text(_faculties[index - 1].name),
            );
          }
        },
      ),
    );
  }
}

