import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/meta/meta_bloc.dart';
import 'package:oth_app/blocs/meta/meta_state.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/filter.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/widgets/roomfinder/multiselect_dialog.dart';

import '../loading_indicator.dart';

class FreeRoomsFilter extends StatefulWidget {
  //get from api roomtype and equipments as String

  const FreeRoomsFilter();

  @override
  _FreeRoomsFilter createState() => _FreeRoomsFilter();
}

class _FreeRoomsFilter extends State<FreeRoomsFilter> {
  //todo
  List<String> _roomTypeFilter = [
    'Keine Auswahl',
    'Hörsaal',
    'ZIP-Pool',
    'Labor'
  ];
  List<Equipment> _equipmentFilter = []; /*
    Equipment(1, 'Keine Auswahl', "Info"),
    Equipment(2, 'Beamer', "Info"),
    Equipment(3, 'Drucker', "Info") ];*/

  DateTime selectedDate = DateTime.now();
  bool _isDateSelected = false;
  TimeOfDay selectedStartTime = TimeOfDay.now();
  bool _isStartTimeSelected = false;
  TimeOfDay selectedEndTime = TimeOfDay.now();
  bool _isEndTimeSelected = false;
  String dropDownRoomTypeValue;
  String dropDownEquipmentValue;
  List<MultiSelectDialogItem<int>> multiItem = List();
  Set<int> multiSelectedEqKey = Set();
  List<Equipment> multiSelectedEqValues = new List();
  Set<int> multiSelectedRoomTypeKey = Set();
  List<String> multiSelectedRoomTypeValues = new List();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder(
      bloc: BlocProvider.of<MetaDataBloc>(context),
      builder: (BuildContext context, MetaDataState state) {
        if (state is MetaDataUninitialized)
          return _getLoadingContent();
        else if (state is MetaDataLoading)
          return _getLoadingContent();
        else if (state is MetaDataLoaded) {
          this._equipmentFilter = state.metaData.equipments;
          // Todo: Comment in, when backend updated so the roomTypes are sent as part of the meta data by it
          //this._roomTypeFilter = state.metaData.roomTypes;
          return _getLoadedContent();
        }
        else if (state is MetaDataLoadingError)
          return _getErrorContent();
        else
          return _getErrorContent();
      },

    );
  }


  Widget _getLoadingContent() => Center(child: LoadingIndicator(context).get());

  Widget _getErrorContent() => Padding(
    padding: const EdgeInsets.all(16),
    child: Text("Ups! Es ist leider ein Fehler aufgetreten.\n Bitte starte die App neu und versuche es später nochmal."),
  );

  Widget _getLoadedContent() {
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
                  //_dropDownRoomType(),
                  //_dropDownEquipment(),
                  _multiSelectRoomType(),
                  _multiSelectEquipment()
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

  Widget _multiSelectEquipment() {
    return GestureDetector(
        onTap: () {
          _showMultiSelectEq(context, _equipmentFilter, "Ausstattung");
        },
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
                  child: multiSelectedEqValues.length > 0
                      ? Text(
                          multiSelectedEqValues.length > 1
                              ? multiSelectedEqValues.sublist(0, 2).map((eq) => eq.name).join(", ") + "..."
                              : multiSelectedEqValues[0].name,
                          textAlign: TextAlign.left)
                      : Text("Ausstattung",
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

  Widget _multiSelectRoomType() {
    return GestureDetector(
        onTap: () {
          _showMultiSelectRoomType(context, _roomTypeFilter, "Raumart");
        },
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
                  child: multiSelectedRoomTypeValues.length > 0
                      ? Text(
                          multiSelectedRoomTypeValues.length > 1
                              ? multiSelectedRoomTypeValues
                                  .sublist(0, 2)
                                  .join(", ") + "..."
                              : multiSelectedRoomTypeValues[0],
                          textAlign: TextAlign.left)
                      : Text("Raumart",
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

  Future<void> _showMultiSelectEq(BuildContext context,
      List<Equipment> multiSelectItems, String title) async {
    multiSelectedEqValues = [];
    multiItem = [];
    populateMultiselectEq(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectDialog(
          items: items,
          initialSelectedValues: multiSelectedEqKey,
          title: title,
        );
      },
    );

    if (selectedValues.isNotEmpty) {
      multiSelectedEqKey = selectedValues;
      setState(() {
        multiSelectedEqValues =
            getMultiSelectEqValueFromKey(multiSelectedEqKey, _equipmentFilter);
      });
    } else {
      setState(() {
        multiSelectedEqKey = Set<int>();
        multiSelectedEqValues = [];
      });
    }
  }

  Future<void> _showMultiSelectRoomType(BuildContext context,
      List<dynamic> multiSelectItems, String title) async {
    multiSelectedRoomTypeValues = [];
    multiItem = [];
    populateMultiselect(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (BuildContext context) {
        return MultiSelectDialog(
          items: items,
          initialSelectedValues: multiSelectedRoomTypeKey,
          title: title,
        );
      },
    );

    if (selectedValues.isNotEmpty) {
      multiSelectedRoomTypeKey = selectedValues;
      setState(() {
        multiSelectedRoomTypeValues = getMultiSelectValueFromKey(
            multiSelectedRoomTypeKey, _roomTypeFilter);
      });
    } else if (selectedValues.isEmpty) {
      setState(() {
        multiSelectedRoomTypeKey = Set<int>();
        multiSelectedRoomTypeValues = [];
      });
    }
  }

  void populateMultiselect(List<dynamic> multiSelectItems) {
    for (int v = 1; v < multiSelectItems.length; v++) {
      multiItem.add(MultiSelectDialogItem(v, multiSelectItems[v]));
    }
  }

  void populateMultiselectEq(List<Equipment> multiSelectItems) {
    for (int v = 1; v < multiSelectItems.length; v++) {
      multiItem.add(MultiSelectDialogItem(v, multiSelectItems[v].name));
    }
  }

  List<Equipment> getMultiSelectEqValueFromKey(Set selection, List<Equipment> eq){
    List<Equipment> selectedMultiList = new List();
    if (selection != null) {
      for (int x in selection.toList()) {
        selectedMultiList.add(eq[x]);
      }
    }
    return selectedMultiList;
  }

  List<String> getMultiSelectValueFromKey(Set selection, List<dynamic> multiItems) {
    List<String> selectedMultiList = new List();
    if (selection != null) {
      for (int x in selection.toList()) {
        selectedMultiList.add(multiItems[x].toString());
      }
    }
    return selectedMultiList;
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

 /* Widget _dropDownEquipment() {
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
  }*/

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
                      ? Text(selectedStartTime.hour.toString() +":"+selectedStartTime.minute.toString()+" Uhr",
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
                      ? Text(selectedEndTime.hour.toString() +":"+selectedEndTime.minute.toString()+" Uhr",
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
        onTap: () => _getSearchedRooms(),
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
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(new Duration(days: 6)),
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

  //todo
  void _getSearchedRooms() {
    BlocProvider.of<RoomFinderBloc>(context).add(UpdateRoomFinder(
      //todo
      date: selectedDate,
      times: RoomTime(selectedStartTime.toString(), selectedEndTime.toString()),
      equipment: multiSelectedEqValues,
      roomType: multiSelectedRoomTypeValues
    ));
  }

  void returnFilter() {
    Filter selectedFilterOption = new Filter();
    //selectedFilterOption.roomType = dropDownRoomTypeValue;
    //selectedFilterOption.equipment = dropDownEquipmentValue;
    selectedFilterOption.date = selectedDate;
    selectedFilterOption.times.start = selectedStartTime.toString();
    selectedFilterOption.times.end = selectedEndTime.toString();
  }
}
