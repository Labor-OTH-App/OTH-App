import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/widgets/canteen/canteen_selection.dart';
import 'package:oth_app/widgets/canteen/date_selection.dart';
import 'package:oth_app/widgets/canteen/food_list.dart';

class CanteenOverviewScreen extends StatefulWidget {
  static const routeName = "/canteen";

  @override
  State<StatefulWidget> createState() {
    return _CanteenOverviewScreenState();
  }
}

class _CanteenOverviewScreenState extends State<CanteenOverviewScreen> {
  PageController _pageController = PageController();
  List<DateTime> selectableDates =
      CanteenHelper.getDatesForCurrentAndNextWeek();
  DateTime selectedDate = CanteenHelper.getSelectedDate();

  // Made the CanteenSelection Widget a property in order to avoid its getting rebuild on date updates, which caused an unwanted "blinking"
  final Widget canteenSelection = Container(
    child: CanteenSelection(),
    margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
  );

  void _updateDateFrom(int index) {
    var date = selectableDates[index];
    setState(() => selectedDate = date);
    BlocProvider.of<CanteenPlanBloc>(context)
        .add(UpdateSelectedDate(date: date));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("MENSAPLAN"),
        actions: <Widget>[_buildIngredientPopupMenu()],
      ),
      body: Column(
        children: <Widget>[
          canteenSelection,
          Container(
            child:
                DateSelection(selectableDates, selectedDate, _pageController),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Expanded(
            child: FoodList(selectableDates, _updateDateFrom, _pageController),
          )
        ],
      ),
    );
  }

  Widget _buildIngredientPopupMenu() {
    return PopupMenuButton(
        icon: const Icon(Icons.info_outline),
        tooltip: 'Inhaltsstoffe',
        itemBuilder: (BuildContext context) => <PopupMenuEntry>[
              _buildIngredientPopupMenuButton("Schwein", "Schweinefleisch"),
              _buildIngredientPopupMenuButton("Rind", "Rindfleisch"),
              _buildIngredientPopupMenuButton("Geflügel", "Geflügel"),
              _buildIngredientPopupMenuButton("Lamm", "Lamm"),
              _buildIngredientPopupMenuButton("Wild", "Wild"),
              _buildIngredientPopupMenuButton("Meerestier", "Fisch"),
              _buildIngredientPopupMenuButton("Alkohol", "Alkohol"),
              _buildIngredientPopupMenuButton("Mensa Vital", "Mensa Vital"),
              _buildIngredientPopupMenuButton(
                  "Aktionsgericht", "Aktionsgericht"),
              _buildIngredientPopupMenuButton(
                  "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen",
                  "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen"),
              _buildIngredientPopupMenuButton("Vegetarisch", "vegetarisch"),
              _buildIngredientPopupMenuButton("Vegan", "vegan"),
              PopupMenuDivider(),
              PopupMenuItem(value: "ok", child: Text("Ok"))
            ]);
  }

  Widget _buildIngredientPopupMenuButton(
      String ingredientName, String ingredientIconName) {
    var primaryColorOfTheme = Theme.of(context).primaryColor;

    return PopupMenuItem(
      value: ingredientName,
      child: Row(children: <Widget>[
        Container(
            margin: EdgeInsets.only(right: 8),
            child: IconTheme(
              data: IconThemeData(color: primaryColorOfTheme),
              child: ImageIcon(
                  AssetImage(CanteenHelper.getIconPathFor(ingredientIconName))),
            )),
        Expanded(
            child: Text(ingredientName,
                style: TextStyle(color: primaryColorOfTheme)))
      ]),
      enabled: false,
    );
  }
}
