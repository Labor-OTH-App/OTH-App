import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_file.dart';
import 'package:intl/intl.dart';

import 'freerooms_dropdown_filter_widget.dart';

class FreeRoomsFilter extends StatefulWidget {
  FreeRoomsFilter();

  @override
  _FreeRoomsFilter createState() => _FreeRoomsFilter();
}

class _FreeRoomsFilter extends State<FreeRoomsFilter> {
  List<String> _roomTypeFilter = [
    'Keine Auswahl',
    'Hörsaal',
    'ZIP-Pool',
    'Labor'
  ];
  List<String> _equipmentFilter = ['Keine Auswahl', 'Beamer', 'Drucker'];
  DateTime selectedDate = DateTime.now();
  bool _isSelectedDate = false;
  DateFormat _dateFormat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 15.0, right: 15.0),
      child: Container(
        //stylen, abgerundeten Rand & Farbe siehe https://medium.com/jlouage/flutter-boxdecoration-cheat-sheet-72cedaa1ba20
        decoration: BoxDecoration(
            color: Colors.black26, borderRadius: BorderRadius.circular(8)),
        height: 150,
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  FreeRoomsDropDownFilter("Raumart", _roomTypeFilter),
                  FreeRoomsDropDownFilter("Ausstattung", _equipmentFilter)
                ],
              ),
              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _datePickerButton(),
                  _textFormField()
                  //_dropDown("Ende", _equipmentFilter)
                ],
              ),
              Spacer(),
              Row(
                //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _searchButton()
                  //_flatButton()
                  //_dropDown("Suche", _roomTypeFilter),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _datePickerButton() {
    return GestureDetector(
        onTap: () => _selectDate(context),
        child: Container(
            width: 170.0,
            height: 35,
            decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: _isSelectedDate
                      ? Text(
                          DateFormat("dd.MM.yyyy")
                              .format(selectedDate)
                              .toString(),
                          textAlign: TextAlign.left)
                      : Text("Tag",
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.left),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 2.0),
                  child: Icon(Icons.keyboard_arrow_down,
                      size: 30, color: Colors.black54),
                ),
              ],
            )));
  }

  Widget _searchButton() {
    return GestureDetector(
        onTap: () {},
        child: Container(
            width: 130.0,
            height: 30,
            decoration: BoxDecoration(
                color: Colors.black, borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(left: 15.0),
                  child: Text("SUCHEN",
                      style: TextStyle(color: Colors.white, fontSize: 18.0),
                      textAlign: TextAlign.left),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: Icon(Icons.search, size: 20, color: Colors.white),
                ),
              ],
            )));
  }

  Widget _textFormField() {
    return Container(
      width: 170.0,
      height: 35,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Container(
              width: 80.0,
              height: 35,
              decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: TextFormField(
                  decoration: const InputDecoration(
                      labelText: 'Beginn',
                      labelStyle:
                          TextStyle(fontSize: 15.0, color: Colors.grey)),
                ),
              )),
          Container(
              width: 80.0,
              height: 35,
              decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: TextFormField(
                  decoration: const InputDecoration(
                      labelText: 'Ende',
                      labelStyle:
                      TextStyle(fontSize: 15.0, color: Colors.grey)),
                ),
              ))
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime picked = await showDatePicker(
        context: context,
        initialDate: selectedDate,
        firstDate: DateTime(2015, 8),
        lastDate: DateTime(2101));
    if (picked != null && picked != selectedDate)
      setState(() {
        selectedDate = picked;
        _isSelectedDate = true;
      });
  }
}
