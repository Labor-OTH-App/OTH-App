import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/widgets/canteen/canteen_selection.dart';
import 'package:oth_app/widgets/canteen/date_selection.dart';
import 'package:oth_app/widgets/canteen/food_list.dart';
import 'package:provider/provider.dart';

import '../../services/languages_service.dart';

class CanteenOverviewScreen extends StatefulWidget {
  static const routeName = "/canteen";

  const CanteenOverviewScreen({Key key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _CanteenOverviewScreenState();
  }
}

class _CanteenOverviewScreenState extends State<CanteenOverviewScreen> {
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
  void initState() {
    BlocProvider.of<CanteenPlanBloc>(context).add(InitCanteenPlan());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Provider.of<LanguagesService>(context).isGermanOn ? const Text("MENSAPLAN") : const Text("CANTEEN PLAN"),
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
        tooltip: 'Inhaltsstoffe',
        itemBuilder: (BuildContext context) {
          List<PopupMenuEntry> popupMenuEntries = [];

          // Add nonAllergens to PopupMenu
          CanteenHelper.nonAllergens.forEach((key, value) {
            popupMenuEntries
                .add(_buildIngredientPopupMenuItem(value, key, true));
          });
          popupMenuEntries.add(const PopupMenuDivider());

          // Add labelingIngredients to PopupMenu
          CanteenHelper.labelingIngredients.forEach((key, value) {
            popupMenuEntries.add(_buildIngredientPopupMenuItem(key, value));
          });
          popupMenuEntries.add(const PopupMenuDivider());

          // Add labelingAllergens to PopupMenu
          CanteenHelper.labelingAllergens.forEach((key, value) {
            popupMenuEntries.add(_buildIngredientPopupMenuItem(key, value));
          });

          popupMenuEntries.addAll([
            const PopupMenuDivider(),
            const PopupMenuItem(value: "ok", child: Text("Ok"))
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
      child: Row(children: <Widget>[
        Container(
          margin: const EdgeInsets.only(right: 8),
          child: isNonAllergen
              ? IconTheme(
                  data: IconThemeData(color: primaryColorOfTheme),
                  child: ImageIcon(AssetImage(
                      CanteenHelper.getIconPathFor(ingredientLabel))),
                )
              : Text(ingredientLabel,
                  style: TextStyle(
                      color: primaryColorOfTheme, fontWeight: FontWeight.bold)),
        ),
        Expanded(
            child: Text(ingredientName,
                style: TextStyle(color: primaryColorOfTheme)))
      ]),
      enabled: false,
    );
  }
}
