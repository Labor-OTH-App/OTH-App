import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/models/roomfinder/filter.dart';

class FreeRoomsFilter extends StatefulWidget {
  Filter selectedFilder;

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
  bool _isDateSelected = false;
  TimeOfDay selectedStartTime = TimeOfDay.now();
  bool _isStartTimeSelected = false;
  TimeOfDay selectedEndTime = TimeOfDay.now();
  bool _isEndTimeSelected = false;
  String dropDownRoomTypeValue;
  String dropDownEquipmentValue;

  @override
  Widget build(BuildContext context) {
    //suchfunktion nach suchbutton mit den eigenschaften der filterauswahl roomsliste (speicherung in der searchedRooms)
    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 15.0, right: 16.0),
      child: Container(
        decoration: BoxDecoration(
            color: Colors.grey, borderRadius: BorderRadius.circular(8)),
        height: 160,
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _dropDownRoomType(),
                  _dropDownEquipment(),
                ],
              ),
              Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[_datePickerButton(), _timePicker()],
              ),
              Spacer(),
              Row(
                //3 Rows mit Textfield zb, siehe hierzu Phillip widgets/timetable/subjectform
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[_searchButton()],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dropDownRoomType() {
    return Container(
        width: 170.0,
        height: 35,
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(8)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
            hint: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Raumart",
                style: TextStyle(color: Colors.grey),
              ),
            ),
            value: dropDownRoomTypeValue,
            icon: Padding(
              padding: const EdgeInsets.only(right: 2.0),
              child: Icon(Icons.keyboard_arrow_down),
            ),
            iconSize: 30,
            elevation: 5,
            style: TextStyle(color: Colors.black),
            onChanged: (String newValue) {
              setState(() {
                dropDownRoomTypeValue = newValue;
              });
            },
            items: _roomTypeFilter.map((String value) {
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
        ));
  }

  Widget _dropDownEquipment() {
    return Container(
        width: 170.0,
        height: 35,
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(8)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton(
            hint: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Ausstattung",
                style: TextStyle(color: Colors.grey),
              ),
            ),
            value: dropDownEquipmentValue,
            icon: Padding(
              padding: const EdgeInsets.only(right: 2.0),
              child: Icon(Icons.keyboard_arrow_down),
            ),
            iconSize: 30,
            elevation: 5,
            style: TextStyle(color: Colors.black),
            onChanged: (String newValue) {
              setState(() {
                dropDownEquipmentValue = newValue;
              });
            },
            items: _equipmentFilter.map((String value) {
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
        ));
  }

  Widget _datePickerButton() {
    return GestureDetector(
        onTap: () => _selectDate(context),
        child: Container(
            width: 170.0,
            height: 35,
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: _isDateSelected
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

  Widget _timePicker() {
    return Container(
      width: 170.0,
      height: 35,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          GestureDetector(
            onTap: () => _selectStartTime(context),
            child: Container(
                width: 80.0,
                height: 35,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 10),
                  child: _isStartTimeSelected
                      ? Text(selectedStartTime.format(context),
                          textAlign: TextAlign.left)
                      : Text("Beginn",
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.left),
                )),
          ),
          GestureDetector(
            onTap: () => _selectEndTime(context),
            child: Container(
                width: 80.0,
                height: 35,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8)),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, top: 10),
                  child: _isEndTimeSelected
                      ? Text(selectedEndTime.format(context),
                          textAlign: TextAlign.left)
                      : Text("Ende",
                          style: TextStyle(color: Colors.grey),
                          textAlign: TextAlign.left),
                )),
          )
        ],
      ),
    );
  }

  Widget _searchButton() {
    return GestureDetector(
        onTap: () => _searchFilter(),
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

  Future<void> _selectDate(BuildContext context) async {
    final DateTime date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2015, 8),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark(), // This will change to light theme.
          child: child,
        );
      },
    );
    if (date != null && date != selectedDate)
      setState(() {
        selectedDate = date;
        _isDateSelected = true;
      });
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final TimeOfDay time = await showTimePicker(
        context: context,
        initialTime: selectedStartTime,
        builder: (BuildContext context, Widget child) {
          return Theme(
            data: ThemeData.dark(),
            child: MediaQuery(
              data:
                  MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: child,
            ),
          );
        });
    if (time != null)
      setState(() {
        selectedStartTime = time;
        _isStartTimeSelected = true;
      });
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final TimeOfDay time = await showTimePicker(
        context: context,
        initialTime: selectedEndTime,
        builder: (BuildContext context, Widget child) {
          return Theme(
            data: ThemeData.dark(),
            child: MediaQuery(
              data:
                  MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: child,
            ),
          );
        });
    if (time != null)
      setState(() {
        selectedEndTime = time;
        _isEndTimeSelected = true;
      });
  }

  //search function -> if search give back searchresultlist
  //todo
  void _searchFilter(){

  }

  void returnFilter() {
    Filter selectedFilterOption = new Filter();
    selectedFilterOption.roomType = dropDownRoomTypeValue;
    selectedFilterOption.equipment = dropDownEquipmentValue;
    selectedFilterOption.date = selectedDate;
    selectedFilterOption.times.start = new DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedStartTime.hour,
        selectedStartTime.minute);
    selectedFilterOption.times.end = new DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedEndTime.hour,
        selectedEndTime.minute);
  }

}
