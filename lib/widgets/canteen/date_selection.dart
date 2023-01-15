import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';

class DateSelection extends StatelessWidget {
  final List<DateTime> selectableDates;
  final DateTime selectedDate;
  final PageController pageController;

  const DateSelection({
    Key key,
    this.selectableDates,
    this.selectedDate,
    this.pageController,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor,
        borderRadius: const BorderRadius.all(Radius.circular(8)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _buildDateNavigationBox(loc),
      ),
    );
  }

  Widget _buildChangeDateButton(
    Icon icon,
    String tooltip,
    Function onPressed,
  ) =>
      IconButton(
        icon: icon,
        color: Colors.white,
        disabledColor: Colors.black,
        tooltip: tooltip,
        onPressed: onPressed,
      );

  List<Widget> _buildDateNavigationBox(AppLocalizations loc) {
    // Check, if the go-one-day-back button should be enabled
    var yesterday = selectedDate.add(const Duration(days: -1));

    if (yesterday.weekday == DateTime.sunday) {
      yesterday = yesterday.add(const Duration(days: -1));
    }

    final backwardButton = _buildChangeDateButton(
      const Icon(Icons.arrow_back_ios),
      loc.canteen_date_selection_previous,
      selectableDates.contains(yesterday)
          ? () async => pageController.previousPage(
                duration: const Duration(milliseconds: 250),
                curve: Curves.ease,
              )
          : null,
    );

    final formattedDate = Expanded(
      child: Text(
        selectedDate == null ? '' : formatDate(selectedDate),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          letterSpacing: 1.5,
          fontSize: 18,
          fontWeight: FontWeight.normal,
        ),
      ),
    );

    // Check, if the go-one-day-forward button should be enabled
    var tomorrow = selectedDate.add(const Duration(days: 1));

    // Skip sundays, since the mensa is always closed on that day
    if (tomorrow.weekday == DateTime.sunday) {
      tomorrow = tomorrow.add(const Duration(days: 1));
    }

    final forwardButton = _buildChangeDateButton(
      const Icon(Icons.arrow_forward_ios),
      loc.canteen_date_selection_forward,
      selectableDates.contains(tomorrow)
          ? () async => pageController.nextPage(
                duration: const Duration(milliseconds: 250),
                curve: Curves.ease,
              )
          : null,
    );
    return [backwardButton, formattedDate, forwardButton];
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
        .add(IterableProperty<DateTime>('selectableDates', selectableDates));
    properties.add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate));
    properties.add(
      DiagnosticsProperty<PageController>('pageController', pageController),
    );
  }
}
