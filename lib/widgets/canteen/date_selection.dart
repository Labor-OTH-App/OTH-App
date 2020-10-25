
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/models/canteen/opening_date.dart';

class DateSelection extends StatefulWidget {
  final Canteen selectedCanteen;
  final OpeningDate selectedDate;
  final PageController foodListController;
  final Function onPageChanged;

  DateSelection(this.selectedCanteen, this.selectedDate, this.foodListController, this.onPageChanged);

  @override
  _DateSelectionState createState() => _DateSelectionState();
}

class _DateSelectionState extends State<DateSelection> {
  var primaryColorOfTheme;

  @override
  Widget build(BuildContext context) {
    primaryColorOfTheme = Theme.of(context).primaryColor;

    return Container(
      decoration: BoxDecoration(
          color: primaryColorOfTheme,
          borderRadius: BorderRadius.all(Radius.circular(8))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: createWidgetsOfDateNavigationBox(),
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

  List<Widget> createWidgetsOfDateNavigationBox() {
    var widgets = <Widget>[];
    var color;
    var isDisabled;

    // Check, if the go-one-day-back button should be enabled
    if (CanteenHelper.getIndexOfOpeningDate(widget.selectedCanteen, widget.selectedDate) > 0) {
      color = Colors.white;
      isDisabled = false;
    }
    else {
      color = Colors.black;
      isDisabled = true;
    }

    widgets.add(_buildChangeDateButton(Icon(Icons.arrow_back_ios), color, () { if (!isDisabled) widget.foodListController.previousPage(duration: Duration(milliseconds: 250), curve: Curves.ease);}));

    widgets.add(
      Expanded(
        child: Text(
          widget.selectedDate == null ? "" : CanteenHelper.formatDate(widget.selectedDate.date),
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white,
              letterSpacing: 1.5,
              fontSize: 18,
              fontWeight: FontWeight.normal),
        ),
      )
    );

    // Check, if the go-one-day-forward button should be enabled
    if (CanteenHelper.getIndexOfOpeningDate(widget.selectedCanteen, widget.selectedDate) < (widget.selectedCanteen.dates.length - 1)) {
      color = Colors.white;
      isDisabled = false;
    } else {
      color = Colors.black;
      isDisabled = true;
    }

    widgets.add(_buildChangeDateButton(Icon(Icons.arrow_forward_ios), color, () { if (!isDisabled) widget.foodListController.nextPage(duration: Duration(milliseconds: 250), curve: Curves.ease);}));

    return widgets;
  }
}
