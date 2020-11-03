import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';


class DateSelection extends StatelessWidget {
  final List<DateTime> _selectableDates;
  final DateTime _selectedDate;
  final PageController _pageController;

  DateSelection(this._selectableDates, this._selectedDate, this._pageController);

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
    var yesterday = _selectedDate.add(Duration(days: -1));

    if (yesterday.weekday == DateTime.sunday)
      yesterday = yesterday.add(Duration(days: -1));

    var backwardButton;
    if (_selectableDates.contains(yesterday))
      backwardButton = _buildChangeDateButton(Icon(Icons.arrow_back_ios), Colors.white, () => _pageController.previousPage(duration: Duration(milliseconds: 250), curve: Curves.ease));
    else
      backwardButton = _buildChangeDateButton(Icon(Icons.arrow_back_ios), Colors.black, null);

    var formattedDate = Expanded(
      child: Text(
        _selectedDate == null ? "" : CanteenHelper.formatDate(_selectedDate),
        textAlign: TextAlign.center,
        style: TextStyle(
            color: Colors.white,
            letterSpacing: 1.5,
            fontSize: 18,
            fontWeight: FontWeight.normal),
      ),
    );

    // Check, if the go-one-day-forward button should be enabled
    var tomorrow = _selectedDate.add(Duration(days: 1));

    // Skip sundays, since the mensa is always closed on that day
    if (tomorrow.weekday == DateTime.sunday)
      tomorrow = tomorrow.add(Duration(days: 1));

    var forwardButton;
    if (_selectableDates.contains(tomorrow))
      forwardButton = _buildChangeDateButton(Icon(Icons.arrow_forward_ios), Colors.white, () => _pageController.nextPage(duration: Duration(milliseconds: 250), curve: Curves.ease));
    else
      forwardButton = _buildChangeDateButton(Icon(Icons.arrow_forward_ios), Colors.black, null);

    return [backwardButton, formattedDate, forwardButton];
  }
}
