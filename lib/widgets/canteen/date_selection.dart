import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';

class DateSelection extends StatelessWidget {
  final List<DateTime> selectableDates;
  final DateTime selectedDate;
  final PageController pageController;

  const DateSelection(
      {Key key, this.selectableDates, this.selectedDate, this.pageController})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _buildDateNavigationBox(),
      ),
    );
  }

  Widget _buildChangeDateButton(Icon icon, String tooltip, Function onPressed) {
    return IconButton(
      icon: icon,
      color: Colors.white,
      disabledColor: Colors.black,
      tooltip: tooltip,
      onPressed: onPressed,
    );
  }

  List<Widget> _buildDateNavigationBox() {
    // Check, if the go-one-day-back button should be enabled
    var yesterday = selectedDate.add(const Duration(days: -1));

    if (yesterday.weekday == DateTime.sunday) {
      yesterday = yesterday.add(const Duration(days: -1));
    }

    var backwardButton = _buildChangeDateButton(
        const Icon(Icons.arrow_back_ios),
        "Einen Tag zurück",
        selectableDates.contains(yesterday)
            ? () => pageController.previousPage(
                duration: const Duration(milliseconds: 250), curve: Curves.ease)
            : null);

    var formattedDate = Expanded(
      child: Text(
        selectedDate == null ? "" : CanteenHelper.formatDate(selectedDate),
        textAlign: TextAlign.center,
        style: const TextStyle(
            color: Colors.white,
            letterSpacing: 1.5,
            fontSize: 18,
            fontWeight: FontWeight.normal),
      ),
    );

    // Check, if the go-one-day-forward button should be enabled
    var tomorrow = selectedDate.add(const Duration(days: 1));

    // Skip sundays, since the mensa is always closed on that day
    if (tomorrow.weekday == DateTime.sunday) {
      tomorrow = tomorrow.add(const Duration(days: 1));
    }

    var forwardButton = _buildChangeDateButton(
        const Icon(Icons.arrow_forward_ios),
        "Einen Tag vorwärts",
        selectableDates.contains(tomorrow)
            ? () => pageController.nextPage(
                duration: const Duration(milliseconds: 250), curve: Curves.ease)
            : null);
    return [backwardButton, formattedDate, forwardButton];
  }
}
