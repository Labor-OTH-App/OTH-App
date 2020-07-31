import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FreeRoomsDropDownFilter extends StatefulWidget {
  String _startvalue;
  List<String> _filterItems;
  String dropdownValue;

  FreeRoomsDropDownFilter(this._startvalue, this._filterItems);

  @override
  _FreeRoomsFilter createState() => _FreeRoomsFilter();
}

class _FreeRoomsFilter extends State<FreeRoomsDropDownFilter> {


  @override
  Widget build(BuildContext context) {

    return Container(
        width: 170.0,
        height: 35,
        decoration: BoxDecoration(
            color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
            hint: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                widget._startvalue,
                style: TextStyle(color: Colors.grey),
              ),
            ),
            value: widget.dropdownValue,
            icon: Padding(
              padding: const EdgeInsets.only(left: 8.0, right: 2.0),
              child: Icon(Icons.keyboard_arrow_down),
            ),
            iconSize: 30,
            elevation: 16,
            style: TextStyle(color: Colors.black12),
            onChanged: (String newValue) {
              setState(() {
                //FocusScope.of(context).unfocus();
                widget.dropdownValue = newValue;
              });
            },
            items: widget._filterItems.map((String value) {
              return DropdownMenuItem(
                value: value,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    value,
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              );
            }).toList(),
          ),
        )
    );
  }



  void _countRooms() {
    //todo
  }
}
