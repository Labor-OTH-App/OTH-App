import 'package:flutter/material.dart';
import 'package:oth_app/providers/filter_provider.dart';
import 'package:provider/provider.dart';

class FilterDialog extends StatefulWidget {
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
              onValueChange: (values) {
                _values = values;
              },
            );
          }
          else {
            return Center(child: CircularProgressIndicator(),);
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
  final Function(List<bool>) onValueChange;

  FilterList({@required this.categories, @required this.values, @required this.onValueChange});

  @override
  _FilterListState createState() => _FilterListState();
}

class _FilterListState extends State<FilterList> {

  List<bool> _values;
  List<String> _categories;


  @override
  void initState() {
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
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        CheckboxListTile(
          activeColor: Theme.of(context).primaryColor,
          value: _values.every((value) {
            return value == true;
          }),
          onChanged: (allSelected) => _handleAllSelected(allSelected),
          title: const Text('Alle auswählen'),
        ),
        ListView.builder(
          shrinkWrap: true,
          itemBuilder: (context, index) {
            return CheckboxListTile(
              activeColor: Theme.of(context).primaryColor,
              value: _values[index],
              onChanged: (changedValue) {
                setState(() {
                  _values[index] = changedValue;
                  widget.onValueChange(_values);
                });
              },
              title: Text(_categories[index]),
            );
          },
          itemCount: _categories.length,
        ),
      ],
    );
  }
}

