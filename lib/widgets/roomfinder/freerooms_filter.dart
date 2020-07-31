import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FreeRoomsFilter extends StatefulWidget {
  List<String> _roomTypeFilter;
  String _selectedRoomType;
  List<String> _equipmentFilter;
  String _selectedEquipment;

  FreeRoomsFilter();

  @override
  _FreeRoomsFilter createState() => _FreeRoomsFilter();
}

class _FreeRoomsFilter extends State<FreeRoomsFilter> {


  @override
  Widget build(BuildContext context) {
    widget._roomTypeFilter = ['Hörsaal', 'ZIP-Pool', 'Labor'];
    widget._equipmentFilter = ['Beamer', 'Drucker'];

    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 15.0, right: 15.0),
      child: Container( //stylen, abgerundeten Rand & Farbe siehe https://medium.com/jlouage/flutter-boxdecoration-cheat-sheet-72cedaa1ba20
          decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8)
          ),
          height: 200,
          child: Column(
            children: <Widget>[
              Row( //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                children: <Widget>[
                  _dropDown(widget._roomTypeFilter),
                  _dropDown(widget._equipmentFilter),
                ],
              ),
            ],
          )
      ),
    );
  }

  Widget _dropDown(List<String> _filterItems) {
    String dropdownValue;
    return Padding(
        padding: const EdgeInsets.only(top: 15, left: 15.0, right: 15.0),
        child: Container(
            width: 150.0,
            height: 35,
            decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8)),
            child: DropdownButtonHideUnderline(
              child: DropdownButton(
                value: dropdownValue,
                icon: Padding(
                  padding: const EdgeInsets.only(left: 8.0, right: 2.0),
                  child: Icon(Icons.keyboard_arrow_down),
                ),
                iconSize: 30,
                elevation: 16,
                style: TextStyle(color: Colors.black12),
                onChanged: (String newValue) {
                  setState(() {
                    dropdownValue = newValue;
                  });
                },
                items:
                _filterItems.map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
              ),
            )
        )
    );
  }

  void _countRooms() {
    //todo
  }
}
