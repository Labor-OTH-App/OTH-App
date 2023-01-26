import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/nearestroomfinder_event.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_bloc.dart';
import 'package:oth_app/blocs/roomfinder/roomfinder_event.dart';
import 'package:oth_app/helpers/roomfinder/roomfinder_helper.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/widgets/multiselect_dialog.dart';

class FreeRoomsFilter extends StatefulWidget {
  const FreeRoomsFilter({
    Key key,
    this.equipmentFilter,
    this.roomTypeFilter,
    this.onSearchClicked,
  }) : super(key: key);

  final List<String> roomTypeFilter;
  final List<Equipment> equipmentFilter;
  final VoidCallback onSearchClicked;

  @override
  State<FreeRoomsFilter> createState() => _FreeRoomsFilter();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('roomTypeFilter', roomTypeFilter))
      ..add(IterableProperty<Equipment>('equipmentFilter', equipmentFilter))
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onSearchClicked',
          onSearchClicked,
        ),
      );
  }
}

class _FreeRoomsFilter extends State<FreeRoomsFilter> {
  AppLocalizations _loc;
  DateTime selectedDate = DateTime.now();
  bool _isDateSelected = false;
  TimeOfDay selectedStartTime = TimeOfDay.now();
  bool _isStartTimeSelected = false;
  TimeOfDay selectedEndTime = TimeOfDay.now();
  bool _isEndTimeSelected = false;
  String dropDownRoomTypeValue;
  String dropDownEquipmentValue;
  List<MultiSelectDialogItem<int>> multiItem = [];
  Set<int> multiSelectedEqKey = {};
  List<Equipment> multiSelectedEqValues = [];
  Set<int> multiSelectedRoomTypeKey = {};
  List<String> multiSelectedRoomTypeValues = [];
  MediaQueryData queryData;

  String buildingLetter;

  static const int openingHour = 8;
  static const int closingHour = 20;
  static const foodSizeFilter = 16.0;
  static const fieldHeightFilter = 48.0;
  static const customGreyFiltertext = Color.fromRGBO(115, 115, 115, 1);

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);
    queryData = MediaQuery.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 10, left: 15, right: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey,
          borderRadius: BorderRadius.circular(8),
        ),
        height: 200,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _multiSelectRoomType(),
                  _multiSelectEquipment()
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[_datePickerButton(), _timePicker()],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  _buildFilterButton(
                    text: _loc.freerooms_filter_search,
                    icon:
                        const Icon(Icons.search, size: 20, color: Colors.white),
                    onTap: _getSearchedRooms,
                  ),
                  const Spacer(),
                  _deleteButton(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _multiSelectRoomType() => GestureDetector(
        onTap: () async => _showMultiSelectRoomType(
          context,
          widget.roomTypeFilter,
          _loc.freerooms_filter_type,
        ),
        child: Container(
          width: queryData.size.width * 0.41,
          height: fieldHeightFilter,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: multiSelectedRoomTypeValues.isNotEmpty
                      ? Text(
                          multiSelectedRoomTypeValues.length > 1
                              ? _getTextRoomTypes(multiSelectedRoomTypeValues)
                              : multiSelectedRoomTypeValues[0],
                          textAlign: TextAlign.left,
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        )
                      : Text(
                          _loc.freerooms_filter_type,
                          style: const TextStyle(
                            color: customGreyFiltertext,
                            fontSize: foodSizeFilter,
                          ),
                          textAlign: TextAlign.left,
                        ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 2),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 30,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _multiSelectEquipment() => GestureDetector(
        onTap: () async => _showMultiSelectEq(
          context,
          widget.equipmentFilter,
          _loc.freerooms_filter_equipment,
        ),
        child: Container(
          width: queryData.size.width * 0.415,
          height: fieldHeightFilter,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: multiSelectedEqValues.isNotEmpty
                      ? Text(
                          multiSelectedEqValues.length > 1
                              ? _getTextEquipments(multiSelectedEqValues)
                              : multiSelectedEqValues[0].name,
                          textAlign: TextAlign.left,
                        )
                      : Text(
                          _loc.freerooms_filter_equipment,
                          style: const TextStyle(
                            color: customGreyFiltertext,
                            fontSize: foodSizeFilter,
                          ),
                          textAlign: TextAlign.left,
                        ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 2),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 30,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      );

  String _getTextRoomTypes(List<String> roomTypes) {
    final textRoomTypes = roomTypes.sublist(0, 2).join(', ');
    return '$textRoomTypes...';
  }

  String _getTextEquipments(List<Equipment> equipments) {
    final textEquipments =
        equipments.sublist(0, 2).map((eq) => eq.name).join(', ');
    return '$textEquipments...';
  }

  Future<void> _showMultiSelectEq(
    BuildContext context,
    List<Equipment> multiSelectItems,
    String title,
  ) async {
    multiSelectedEqValues = <Equipment>[];
    multiItem = <MultiSelectDialogItem<int>>[];
    populateMultiselectEq(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (context) => MultiSelectDialog(
        items: items,
        initialSelectedValues: multiSelectedEqKey,
        title: title,
      ),
    );

    if (selectedValues == null) {
      return;
    } else if (selectedValues.isNotEmpty) {
      multiSelectedEqKey = selectedValues;
      setState(() {
        multiSelectedEqValues = getMultiSelectEqValueFromKey(
          multiSelectedEqKey,
          widget.equipmentFilter,
        );
      });
    } else {
      setState(() {
        multiSelectedEqKey = <int>{};
        multiSelectedEqValues = <Equipment>[];
      });
    }
  }

  Future<void> _showMultiSelectRoomType(
    BuildContext context,
    List<dynamic> multiSelectItems,
    String title,
  ) async {
    multiSelectedRoomTypeValues = <String>[];
    multiItem = <MultiSelectDialogItem<int>>[];
    populateMultiselectRT(multiSelectItems);
    final items = multiItem;

    final selectedValues = await showDialog<Set<int>>(
      context: context,
      builder: (context) => MultiSelectDialog(
        items: items,
        initialSelectedValues: multiSelectedRoomTypeKey,
        title: title,
      ),
    );

    if (selectedValues == null) {
      return;
    } else if (selectedValues.isNotEmpty) {
      multiSelectedRoomTypeKey = selectedValues;
      setState(() {
        multiSelectedRoomTypeValues = getMultiSelectRTValueFromKey(
          multiSelectedRoomTypeKey,
          widget.roomTypeFilter,
        );
      });
    } else if (selectedValues.isEmpty) {
      setState(() {
        multiSelectedRoomTypeKey = <int>{};
        multiSelectedRoomTypeValues = <String>[];
      });
    }
  }

  void populateMultiselectRT(List<dynamic> multiSelectItems) {
    for (var value = 0; value < multiSelectItems.length; value++) {
      multiItem.add(MultiSelectDialogItem(value, multiSelectItems[value]));
    }
  }

  void populateMultiselectEq(List<Equipment> multiSelectItems) {
    for (var value = 0; value < multiSelectItems.length; value++) {
      multiItem.add(MultiSelectDialogItem(value, multiSelectItems[value].name));
    }
  }

  List<String> getMultiSelectRTValueFromKey(
    Set selection,
    List<dynamic> multiItems,
  ) {
    final selectedMultiList = <String>[];
    if (selection != null) {
      for (final int x in selection.toList()) {
        selectedMultiList.add(multiItems[x].toString());
      }
    }
    return selectedMultiList;
  }

  List<Equipment> getMultiSelectEqValueFromKey(
    Set selection,
    List<Equipment> eq,
  ) {
    final selectedMultiList = <Equipment>[];
    if (selection != null) {
      for (final int x in selection.toList()) {
        selectedMultiList.add(eq[x]);
      }
    }
    return selectedMultiList;
  }

  Widget _datePickerButton() => GestureDetector(
        onTap: () async => _selectDate(context),
        child: Container(
          width: queryData.size.width * 0.41,
          height: fieldHeightFilter,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _isDateSelected
                    ? Text(
                        DateFormat('dd.MM.yyyy').format(selectedDate),
                        textAlign: TextAlign.left,
                      )
                    : Text(
                        _loc.freerooms_filter_day,
                        style: const TextStyle(
                          color: customGreyFiltertext,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.left,
                      ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 2),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 30,
                  color: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _timePicker() => SizedBox(
        width: queryData.size.width * 0.415,
        height: fieldHeightFilter,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            GestureDetector(
              onTap: () async => _selectStartTime(context),
              child: Container(
                width: queryData.size.width * 0.2,
                height: fieldHeightFilter,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, top: 14),
                  child: _isStartTimeSelected
                      ? Text(
                          '${formatTimeOfDay(selectedStartTime)} '
                          '${_loc.freerooms_filter_o_clock}',
                          textAlign: TextAlign.left,
                        )
                      : Text(
                          _loc.freerooms_filter_begin,
                          style: const TextStyle(
                            color: customGreyFiltertext,
                            fontSize: foodSizeFilter,
                          ),
                          textAlign: TextAlign.left,
                        ),
                ),
              ),
            ),
            GestureDetector(
              onTap: () async => _selectEndTime(context),
              child: Container(
                width: queryData.size.width * 0.2,
                height: fieldHeightFilter,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, top: 14),
                  child: _isEndTimeSelected
                      ? Text(
                          '${formatTimeOfDay(selectedEndTime)} '
                          '${_loc.freerooms_filter_o_clock}',
                          textAlign: TextAlign.left,
                        )
                      : Text(
                          _loc.freerooms_filter_end,
                          style: const TextStyle(
                            color: customGreyFiltertext,
                            fontSize: foodSizeFilter,
                          ),
                          textAlign: TextAlign.left,
                        ),
                ),
              ),
            )
          ],
        ),
      );

  Widget _buildFilterButton({
    @required String text,
    @required Icon icon,
    @required Function onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: queryData.size.width * 0.30,
          height: fieldHeightFilter,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(left: 15),
                child: Text(
                  text,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  textAlign: TextAlign.left,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: icon,
              ),
            ],
          ),
        ),
      );

  Widget _deleteButton() => GestureDetector(
        onTap: _resetFilter,
        child: Container(
          width: fieldHeightFilter,
          height: fieldHeightFilter,
          decoration:
              const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
          child: Icon(
            Icons.delete,
            size: 26,
            color: Colors.white,
            semanticLabel: _loc.freerooms_filter_remove,
          ),
        ),
      );

  Future<void> _selectDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate.weekday == 7
          ? selectedDate.add(const Duration(days: 1))
          : selectedDate,
      // Disables sundays, since OTH is not open then
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 6)),
      selectableDayPredicate: (date) => !(date.weekday == 7),
      locale: const Locale('de', 'DE'),
      builder: (context, child) => Theme(
        data: ThemeData.dark(), // This will change to light theme.
        child: child,
      ),
    );
    if (date != null && date != selectedDate) {
      setState(() {
        selectedDate = date;
        _isDateSelected = true;
      });
    }
  }

  /// Start time picker for start and end time filter
  Future<TimeOfDay> _pickTime(
    BuildContext context,
    TimeOfDay initialTime,
  ) async {
    final value = await showTimePicker(
      context: context,
      initialTime: initialTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark(),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child,
          ),
        );
      },
    );

    // Invalid time, show error dialog and restart picker
    if (value != null &&
        (value.hour < openingHour || value.hour >= closingHour)) {
      await _showInvalidTimeDialog();
      if (mounted) {
        return _pickTime(context, initialTime);
      }
    }

    return value;
  }

  /// Displays dialog, that the chosen time is outside of the opening hours
  Future<void> _showInvalidTimeDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(Icons.error_outline, color: Color(0xFFD13D3D)),
              Text(
                ' ${_loc.freerooms_filter_dialog_error}',
                style: const TextStyle(color: Color(0xFFD13D3D)),
              )
            ],
          ),
          content: SizedBox(
            height: MediaQuery.of(context).size.height * 0.05,
            width: MediaQuery.of(context).size.width * 0.30,
            child: Text(_loc.freerooms_filter_dialog_choose_time),
          ),
          actions: [
            TextButton(
              child: Text(
                _loc.freerooms_filter_dialog_ok,
                style: const TextStyle(fontSize: 15, color: Colors.black87),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final time = await _pickTime(context, selectedStartTime);
    if (time != null) {
      setState(() {
        selectedStartTime = time;
        _isStartTimeSelected = true;
      });
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final time = await _pickTime(context, selectedEndTime);
    if (time != null) {
      setState(() {
        selectedEndTime = time;
        _isEndTimeSelected = true;
      });
    }
  }

  void _getSearchedRooms() {
    // callback fct of parent widget to update nearest rooms
    // widget.onSearchClicked();
    BlocProvider.of<RoomFinderBloc>(context).add(
      UpdateRoomFinder(
        date: _isDateSelected ? selectedDate : null,
        roomTime: RoomTime(
          _isStartTimeSelected ? formatTimeOfDay(selectedStartTime) : '',
          _isEndTimeSelected ? formatTimeOfDay(selectedEndTime) : '',
        ),
        buildingLetter: buildingLetter,
        equipment:
            multiSelectedEqValues.isNotEmpty ? multiSelectedEqValues : null,
        roomTypes: multiSelectedRoomTypeValues.isNotEmpty
            ? multiSelectedRoomTypeValues
            : null,
      ),
    );
  }

  void _resetFilter() {
    setState(() {
      selectedDate = DateTime.now();
      _isDateSelected = false;
      selectedStartTime = TimeOfDay.now();
      _isStartTimeSelected = false;
      selectedEndTime = TimeOfDay.now();
      _isEndTimeSelected = false;
      multiSelectedEqValues = <Equipment>[];
      multiSelectedRoomTypeValues = <String>[];
      dropDownRoomTypeValue = null;
      dropDownEquipmentValue = null;
      multiItem = <MultiSelectDialogItem<int>>[];
      multiSelectedEqKey = <int>{};
      multiSelectedRoomTypeKey = <int>{};
    });
    _getSearchedRooms();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate))
      ..add(
        DiagnosticsProperty<TimeOfDay>('selectedStartTime', selectedStartTime),
      )
      ..add(
        DiagnosticsProperty<TimeOfDay>('selectedEndTime', selectedEndTime),
      )
      ..add(StringProperty('dropDownRoomTypeValue', dropDownRoomTypeValue))
      ..add(StringProperty('dropDownEquipmentValue', dropDownEquipmentValue))
      ..add(
        IterableProperty<MultiSelectDialogItem<int>>('multiItem', multiItem),
      )
      ..add(IterableProperty<int>('multiSelectedEqKey', multiSelectedEqKey))
      ..add(
        IterableProperty<Equipment>(
          'multiSelectedEqValues',
          multiSelectedEqValues,
        ),
      )
      ..add(
        IterableProperty<int>(
          'multiSelectedRoomTypeKey',
          multiSelectedRoomTypeKey,
        ),
      )
      ..add(
        IterableProperty<String>(
          'multiSelectedRoomTypeValues',
          multiSelectedRoomTypeValues,
        ),
      )
      ..add(DiagnosticsProperty<MediaQueryData>('queryData', queryData))
      ..add(StringProperty('buildingLetter', buildingLetter));
  }
}
