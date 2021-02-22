import "package:collection/collection.dart";
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_bloc.dart';
import 'package:oth_app/blocs/bus_connection/bus_connection_state.dart';
import 'package:oth_app/models/bus_connection/bus_line.dart';
import 'package:oth_app/models/canteen/food.dart';
import 'package:oth_app/widgets/loading_indicator.dart';


class BusLineList extends StatefulWidget {
  final Function(int) _onPageChanged;
  final PageController _pageController;

  BusLineList(this._onPageChanged, this._pageController);

  @override
  _BusLineListState createState() => _BusLineListState();
}

class _BusLineListState extends State<BusLineList> {

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: widget._pageController,
      onPageChanged: widget._onPageChanged,
      itemBuilder: (context, _) {
        return BlocConsumer (
          bloc: BlocProvider.of<BusConnectionPlanBloc>(context),
          listener: _buildUiOnState,
          builder: _buildUiOnState,
        );
      },
    );
  }

  Widget _buildUiOnState(BuildContext context, BusConnectionPlanState state) {
    if (state is BusConnectionPlanUninitialized)
      return _getLoadingContent();

    else if (state is BusConnectionPlanLoading)
      return  _getLoadingContent();

    else if (state is BusConnectionPlanLoaded)
      return _buildLoadedContent(state.busLine);

    else if (state is BusConnectionPlanLoadingError)
      return _getErrorContent();

    else
      return _getLoadingContent();
  }

  Widget _getLoadingContent() {
    return Center(child: LoadingIndicator(context).get());
  }

  Widget _buildLoadedContent(List<BusLine> busLine) {
    if (busLine.isNotEmpty)
      return Container(
          margin: EdgeInsets.only(left: 10, right: 10),
          child: ListView(
            children: _buildFoodListWidgets(groupBy(busLine, (val) => val.category)),
          )
      );
    else
      return Center(child: Text("Mensaplan (noch) nicht verfügbar"));
  }

  Widget _getErrorContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text("Ups! Es ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?", textAlign: TextAlign.center,),
      ),
    );
  }

  List<Widget> _buildFoodListWidgets(Map<dynamic, List<BusLine>> groupedFood) {
    var widgetList = <Widget>[];
      widgetList.addAll(_buildFoodGroup("Suppe", groupedFood));
    return widgetList;
  }

  List<Widget> _buildFoodGroup(String group, Map<dynamic, List<BusLine>> busLineList) {
    var widgetList = <Widget>[];
    widgetList.add(
        Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4.0, 4.0, 4.0, 0.0),
              child: Container(height: 34, color: Colors.white,),
            ),
            Card(
              elevation: 4,
              child: Row(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: Container(
                      child: Text(group,
                          style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontSize: 16,
                              fontWeight: FontWeight.normal
                          )
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xffe3e3e3),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
                    ),
                  ),
                ],
              ),
            ),
          ],
        )
    );

    widgetList.addAll(
      busLineList[group].map((busLine) => Card(
        margin: const EdgeInsets.only(left: 4.0, right: 4.0, bottom: 1.0),
        elevation: 2.0,
        child: Container(
            decoration: new BoxDecoration(color: Colors.white),
            child: ListTile(
              dense: true,
              title: Text(
                  busLine.line + "/ " + busLine.to,
                  style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.normal)
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
            ),
          ),
        ))
    );

    return widgetList;
  }

 /* Widget _buildTrailingIcon(Food food) {
    return Column(
      children: <Widget>[
        Text(CanteenHelper.formatFoodPrice(food.foodPrice.student)),
        Row(
          children: _buildIngredientIconFor(food),
          mainAxisSize: MainAxisSize.min,
        )
      ],
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    );
  } */

  List<IconTheme> _buildIngredientIconFor(Food food) {
    var ingredients = food.ingredients.toSet();
    if (ingredients.contains('vegetarisch') && ingredients.contains('vegan')) {
      ingredients.remove('vegetarisch');
    }

    // Filter allergens, since those are going to be displayed differently
    //var filteredIngredients = ingredients.where((ingredient) => !CanteenHelper.isAllergen(ingredient));

    /*return filteredIngredients.map(
            (ingredient) => IconTheme(
          data: IconThemeData(color: Theme.of(context).primaryColor),
          child: ImageIcon(AssetImage(CanteenHelper.getIconPathFor(ingredient))),
        )
    ).toList(); */
  }
}
