import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';


class DateSelection extends StatefulWidget {
  DateSelection();

  @override
  _DateSelectionState createState() => _DateSelectionState();
}

class _DateSelectionState extends State<DateSelection> {
  List<DateTime> selectableDates = CanteenHelper.getDatesForCurrentAndNextWeek();
  DateTime selectedDate = CanteenHelper.getSelectedDate();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _buildDateNavigationBox(),
      ),
    );
  }

  Widget _buildChangeDateButton(Icon icon, Color color, Function onPressed) {
    return IconButton(
      icon: icon,
      color: color,
      onPressed: onPressed
    );
  }

  List<Widget> _buildDateNavigationBox() {
    // Check, if the go-one-day-back button should be enabled
    var yesterday = selectedDate.add(Duration(days: -1));

    if (yesterday.weekday == DateTime.sunday)
      yesterday = yesterday.add(Duration(days: -1));

    var backwardButton;
    if (selectableDates.contains(yesterday))
      backwardButton = _buildChangeDateButton(Icon(Icons.arrow_back_ios), Colors.white, () => _updateDate(yesterday));
    else
      backwardButton = _buildChangeDateButton(Icon(Icons.arrow_back_ios), Colors.black, null);

    var formattedDate = Expanded(
      child: Text(
        selectedDate == null ? "" : CanteenHelper.formatDate(selectedDate),
        textAlign: TextAlign.center,
        style: TextStyle(
            color: Colors.white,
            letterSpacing: 1.5,
            fontSize: 18,
            fontWeight: FontWeight.normal),
      ),
    );

    // Check, if the go-one-day-forward button should be enabled
    var tomorrow = selectedDate.add(Duration(days: 1));

    // Skip sundays, since the mensa is always closed on that day
    if (tomorrow.weekday == DateTime.sunday)
      tomorrow = tomorrow.add(Duration(days: 1));

    var forwardButton;
    if (selectableDates.contains(tomorrow))
      forwardButton = _buildChangeDateButton(Icon(Icons.arrow_forward_ios), Colors.white, () => _updateDate(tomorrow));
    else
      forwardButton = _buildChangeDateButton(Icon(Icons.arrow_forward_ios), Colors.black, null);


    return [backwardButton, formattedDate, forwardButton];
  }

  void _updateDate(DateTime date) {
    var dateIndex = selectableDates.indexOf(date);
    setState(() => selectedDate = selectableDates[dateIndex]);
    BlocProvider.of<CanteenPlanBloc>(context).add(UpdateSelectedDate(date: date));
  }
}
