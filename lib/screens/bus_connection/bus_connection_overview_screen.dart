import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_event.dart';
import 'package:oth_app/models/bus_connection/bus_start_location.dart';
import 'package:oth_app/widgets/bus_connection/bus_line_list.dart';
import 'package:oth_app/widgets/bus_connection/bus_start_location_selection.dart';



class BusConnectionOverviewScreen extends StatefulWidget {
  static const routeName = "/bus-connection-overview-screen";

  @override
  State<StatefulWidget> createState() {
    return _BusConnectionOverviewScreenState();
  }
}

class _BusConnectionOverviewScreenState extends State<BusConnectionOverviewScreen> {
  PageController _pageController = PageController();
  //List<DateTime> selectableDates = CanteenHelper.getDatesForCurrentAndNextWeek();
  //DateTime selectedDate = CanteenHelper.getSelectedDate();

  // Made the CanteenSelection Widget a property in order to avoid its getting rebuild on date updates, which caused an unwanted "blinking"
  final Widget busStartLocationSelection =  Container(
    child: BusStartLocationSelection(),
    margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
  );

  final Widget busStartLocationSelection1 =
  Container(
    child: Row(
      children: [
        BusStartLocationSelection(),
      ],
    ),
  );


  /*void _updateDateFrom(int index) {
    var date = selectableDates[index];
    setState(() => selectedDate = date);
    BlocProvider.of<CanteenPlanBloc>(context).add(UpdateSelectedDate(date: date));
  } */

  @override
  Widget build(BuildContext context) {

    /*body: new RefreshIndicator(
      color: Theme.of(context).primaryColor,
      child: _feedItemsListView(),
      onRefresh: _refresh,
    ), */

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("BUSVERBINDUNGEN"),
      ),
      body: Column(
        children: <Widget> [
          busStartLocationSelection,
          Expanded(
            child: BusLineList(_pageController),
          )
        ],
      ),
    );
  }


  /*Widget _buildIngredientPopupMenu() {
    return PopupMenuButton(
        icon: const Icon(Icons.info_outline),
        tooltip: 'Inhaltsstoffe',
        itemBuilder: (BuildContext context) => <PopupMenuItem>[
          _buildIngredientPopupMenuButton("Schwein", "Schweinefleisch"),
          _buildIngredientPopupMenuButton("Rind", "Rindfleisch"),
          _buildIngredientPopupMenuButton("Geflügel", "Geflügel"),
          _buildIngredientPopupMenuButton("Lamm", "Lamm"),
          _buildIngredientPopupMenuButton("Wild", "Wild"),
          _buildIngredientPopupMenuButton("Meerestier", "Fisch"),
          _buildIngredientPopupMenuButton("Alkohol", "Alkohol"),
          _buildIngredientPopupMenuButton("Mensa Vital", "Mensa Vital"),
          _buildIngredientPopupMenuButton("Aktionsgericht", "Aktionsgericht"),
          _buildIngredientPopupMenuButton("DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen", "DE-ÖKO-006 mit ausschließlich biologisch erzeugten Rohstoffen"),
          _buildIngredientPopupMenuButton("Vegetarisch", "vegetarisch"),
          _buildIngredientPopupMenuButton("Vegan", "vegan"),
        ]
    );
  } */

  Widget _buildIngredientPopupMenuButton(String ingredientName, String ingredientIconName) {
    var primaryColorOfTheme = Theme.of(context).primaryColor;

    return PopupMenuItem(
      child: Row(children: <Widget>[
        Container(
            margin: EdgeInsets.only(right: 8),
            child: IconTheme(
              data: IconThemeData(color: primaryColorOfTheme),
            )),
      ]),
      enabled: false,
    );
  }
}
