import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/widgets/canteen/canteen_selection.dart';
import 'package:oth_app/widgets/canteen/date_selection.dart';
import 'package:oth_app/widgets/canteen/food_list.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CanteenOverviewScreen extends StatefulWidget {
  static const routeName = "/canteen";

  const CanteenOverviewScreen({Key key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _CanteenOverviewScreenState();
  }
}

class _CanteenOverviewScreenState extends State<CanteenOverviewScreen> {
  AppLocalizations _loc;
  final PageController _pageController = PageController();
  List<DateTime> selectableDates =
      CanteenHelper.getDatesForCurrentAndNextWeek();
  DateTime selectedDate = CanteenHelper.getSelectedDate();

  // Made the CanteenSelection Widget a property in order to avoid its getting rebuild on date updates, which caused an unwanted "blinking"
  final Widget canteenSelection = Container(
    child: const CanteenSelection(),
    margin: const EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
  );

  void _updateDateFrom(int index) {
    var date = selectableDates[index];
    setState(() => selectedDate = date);
    BlocProvider.of<CanteenPlanBloc>(context)
        .add(UpdateSelectedDate(date: date));
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(_loc.canteen_title.toUpperCase()),
        actions: <Widget>[_buildIngredientPopupMenu()],
      ),
      body: Column(
        children: <Widget>[
          canteenSelection,
          Container(
            child: DateSelection(
                selectableDates: selectableDates,
                selectedDate: selectedDate,
                pageController: _pageController),
            margin: const EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Expanded(
            child: FoodList(
                selectableDates: selectableDates,
                onPageChanged: _updateDateFrom,
                pageController: _pageController),
          )
        ],
      ),
    );
  }

  Widget _buildIngredientPopupMenu() {
    return PopupMenuButton(
        icon: const Icon(Icons.info_outline),
        tooltip: _loc.canteen_ingredients,
        itemBuilder: (BuildContext context) {
          List<PopupMenuEntry> popupMenuEntries = [];

          // Add nonAllergens to PopupMenu
          CanteenHelper.getNonAllergens(context).forEach((key, value) {
            popupMenuEntries
                .add(_buildIngredientPopupMenuItem(value, key, true));
          });
          popupMenuEntries.add(const PopupMenuDivider());

          // Add labelingIngredients to PopupMenu
          CanteenHelper.getLabelingIngredients(context).forEach((key, value) {
            popupMenuEntries.add(_buildIngredientPopupMenuItem(key, value));
          });
          popupMenuEntries.add(const PopupMenuDivider());

          // Add labelingAllergens to PopupMenu
          CanteenHelper.getLabelingAllergens(context).forEach((key, value) {
            popupMenuEntries.add(_buildIngredientPopupMenuItem(key, value));
          });

          popupMenuEntries.addAll([
            const PopupMenuDivider(),
            PopupMenuItem(value: "ok", child: Text(_loc.canteen_okay))
          ]);

          return popupMenuEntries;
        });
  }

  Widget _buildIngredientPopupMenuItem(
      String ingredientName, String ingredientLabel,
      [isNonAllergen = false]) {
    var primaryColorOfTheme = Theme.of(context).primaryColor;

    return PopupMenuItem(
      value: ingredientName,
      child: Row(
        children: <Widget>[
          Container(
            margin: const EdgeInsets.only(right: 8),
            width: 30,
            child: isNonAllergen
                ? IconTheme(
                    data: IconThemeData(color: primaryColorOfTheme),
                    child: ImageIcon(AssetImage(
                        CanteenHelper.getIconPathFor(ingredientLabel))),
                  )
                : Center(
                    child: Text(ingredientLabel,
                        style: TextStyle(
                            color: primaryColorOfTheme,
                            fontWeight: FontWeight.bold)),
                  ),
          ),
          Expanded(
              child: Text(ingredientName,
                  style: TextStyle(color: primaryColorOfTheme)))
        ],
      ),
      enabled: false,
    );
  }
}
