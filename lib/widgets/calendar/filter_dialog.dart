import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/events/events_bloc.dart';
import 'package:oth_app/blocs/events/events_event.dart';
import 'package:oth_app/providers/filter_provider.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

class FilterDialog extends StatefulWidget {
  final DateTime selectedDate;

  FilterDialog({@required this.selectedDate});

  @override
  _FilterDialogState createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {

  List<bool> _values;

  @override
  Widget build(BuildContext context) {
    final filterProvider = Provider.of<FilterProvider>(context);
    return AlertDialog(
      title: const Text('Filtern nach Kategorien'),
      content: FutureBuilder(
        future: filterProvider.loadStoredFilterValues(),
        builder: (context, snapshot) {
          if(snapshot.connectionState == ConnectionState.done) {
            _values = filterProvider.filterValues;
            return FilterList(
              categories: filterProvider.categories,
              values: filterProvider.filterValues,
              onValuesChanged: (values) {
                _values = values;
              },
            );
          }
          else {
            return Center(child: LoadingIndicator(context).get(),);
          }
        },
      ),
      actions: <Widget>[
        FlatButton(
          child: Text('Abbrechen', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () => Navigator.of(context).pop(),
        ),
        FlatButton(
          child: Text('Ok', style: TextStyle(color: Theme.of(context).primaryColor),),
          onPressed: () {
            filterProvider.storeSelectedFilters(_values);
            BlocProvider.of<EventsBloc>(context).add(LoadEventsOfMonth(DateTime(widget.selectedDate.year, widget.selectedDate.month, 1)));
            Navigator.of(context).pop();
          },
        )
      ],
    );
  }
}

class FilterList extends StatefulWidget {
  final List<String> categories;
  final List<bool> values;
  final Function(List<bool>) onValuesChanged;

  FilterList({@required this.categories, @required this.values, @required this.onValuesChanged});

  @override
  _FilterListState createState() => _FilterListState();
}

class _FilterListState extends State<FilterList> {

  List<bool> _values;
  List<String> _categories;


  @override
  void initState() {
    super.initState();
    _categories = widget.categories;
    _values = widget.values;
  }

  void _handleAllSelected(bool allSelected) {
    if(allSelected) {
      for(int i = 0; i < _values.length; i++) {
        setState(() {
          _values[i] = true;
        });
      }
    } else {
      for(int i = 0; i < _values.length; i++) {
        setState(() {
          _values[i] = false;
        });
      }
    }
    widget.onValuesChanged(_values);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.9,
      height: MediaQuery.of(context).size.height * 0.9,
      child: ListView.builder(
        shrinkWrap: true,
        primary: true,
        itemCount: _categories.length + 1,
        itemBuilder: (context, index) {
          if(index == 0) {
            return CheckboxListTile(
              activeColor: Theme.of(context).primaryColor,
              value: _values.every((value) {
                return value == true;
              }),
              onChanged: (allSelected) => _handleAllSelected(allSelected),
              title: const Text('Alle auswählen'),
            );
          } else {
            return CheckboxListTile(
              activeColor: Theme
                  .of(context)
                  .primaryColor,
              value: _values[index - 1],
              onChanged: (changedValue) {
                setState(() {
                  _values[index - 1] = changedValue;
                  widget.onValuesChanged(_values);
                });
              },
              title: Text(_categories[index - 1]),
            );
          }
        },
      ),
    );
  }
}

