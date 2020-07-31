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
  List<String> _roomTypeFilter = ['Keine Auswahl', 'Hörsaal', 'ZIP-Pool', 'Labor'];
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
                //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  FreeRoomsDropDownFilter("Raumart", _roomTypeFilter),
                  FreeRoomsDropDownFilter("Ausstattung", _equipmentFilter)
                ],
              ),
              Spacer(),
              Row(
                //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text("${selectedDate.toLocal()}".split(' ')[0]),
                  SizedBox(
                    height: 20.0,
                  ),
                  RaisedButton(
                    onPressed: () => _selectDate(context),
                    child: Text('Select date'),
                  ),
                  //_dropDown("Tag", _roomTypeFilter),
                  //_dropDown("Beginn", _equipmentFilter),
                  //_dropDown("Ende", _equipmentFilter)
                ],
              ),
              Spacer(),
              Row(
                //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _dateRaisedButton()
                  //_dropDown("Suche", _roomTypeFilter),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dateRaisedButton() {
    return Container(
        width: 170.0,
        height: 35,
        child: RaisedButton(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
          ),
          onPressed: () => _selectDate(context),
          color: Colors.grey[100],
          child: _isSelectedDate ? _rowDate() : Text("Tag",
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.left)
        )
    );
  }

  Widget _rowDate(){
    return Row(
      //mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(DateFormat("dd.MM.yyyy").format(selectedDate).toString(),
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.left),
        Icon(Icons.keyboard_arrow_down, size: 30),
      ],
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
