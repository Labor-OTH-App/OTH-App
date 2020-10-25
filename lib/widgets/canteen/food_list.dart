import "package:collection/collection.dart";
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/models/canteen/food.dart';
import 'package:oth_app/models/canteen/opening_date.dart';
import 'package:oth_app/repositories/canteen_repository.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class FoodList extends StatefulWidget {
  final Canteen selectedCanteen;
  final OpeningDate selectedDate;
  final PageController foodListController;
  final Function onPageChanged;

  FoodList(this.selectedCanteen, this.selectedDate, this.foodListController, this.onPageChanged);

  @override
  _FoodListState createState() => _FoodListState();
}

class _FoodListState extends State<FoodList> {
  final CanteenRepository _canteenRepository = CanteenRepository.instance;

  var primaryColorOfTheme;


  @override
  Widget build(BuildContext context) {
    primaryColorOfTheme = Theme.of(context).primaryColor;

    if (widget.selectedDate != null && widget.selectedCanteen != null) {
      return PageView.builder(
          onPageChanged: widget.onPageChanged,
          controller: widget.foodListController,
          itemCount: widget.selectedCanteen.dates.length,
          itemBuilder: (context, position) {
            return Container(
              child: FutureBuilder<List<Food>>(
                future: _canteenRepository.fetchFood(
                    widget.selectedCanteen, widget.selectedDate, position),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data.isNotEmpty) {
                    return Container(
                        margin: EdgeInsets.only(left: 10, right: 10),
                        child: ListView(
                          children: _buildFoodListWidgets(
                              groupBy(snapshot.data, (val) => val.category)),
                        ));
                  } else {
                    if (!snapshot.hasError &&
                        snapshot.hasData &&
                        snapshot.data.isEmpty) {
                      return Center(
                          child: new Text(
                            "Mensaplan (noch) nicht verfügbar",
                          ));
                    } else if(snapshot.hasError
                        && snapshot.connectionState == ConnectionState.done
                        && !snapshot.error.toString().contains("The position and selected date do not match")) {
                      return _getErrorContent();
                    } else {
                      return Center(child: LoadingIndicator(context).get());
                    }
                  }
                },
              ),
            );
          });
    } else {
      return Text("Keine Daten verfügbar");
    }
  }

  List<Widget> _buildFoodListWidgets(Map<dynamic, List<Food>> groupedFood) {
    var widgetList = <Widget>[];
    if (groupedFood.containsKey("Suppe")) {
      widgetList.addAll(_buildFoodGroup("Suppe", groupedFood));
    }
    if (groupedFood.containsKey("Hauptgerichte")) {
      widgetList.addAll(_buildFoodGroup("Hauptgerichte", groupedFood));
    }
    if (groupedFood.containsKey("Beilagen")) {
      widgetList.addAll(_buildFoodGroup("Beilagen", groupedFood));
    }
    if (groupedFood.containsKey("Nachspeisen")) {
      widgetList.addAll(_buildFoodGroup("Nachspeisen", groupedFood));
    }
    return widgetList;
  }

  List<Widget> _buildFoodGroup(String group, Map<dynamic, List<Food>> foodList) {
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
                              color: primaryColorOfTheme,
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
        foodList[group].map((food) => Card(
          margin: const EdgeInsets.only(left: 4.0, right: 4.0, bottom: 1.0),
          elevation: 2.0,
          child: Container(
            decoration: new BoxDecoration(color: Colors.white),
            child: ListTile(
              dense: true,
              title: Text(
                  food.name,
                  style: TextStyle(
                      color: primaryColorOfTheme,
                      fontSize: 16,
                      fontWeight: FontWeight.normal)
              ),
              subtitle: Text(CanteenHelper.formatAllergens(food.ingredients.toSet()), style: TextStyle(color: Colors.grey, fontSize: 14, fontWeight: FontWeight.normal)),
              trailing: _buildTrailingIcon(food),
              contentPadding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
            ),
          ),
        ))
    );

    return widgetList;
  }

  Widget _buildTrailingIcon(Food food) {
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
  }

  List<IconTheme> _buildIngredientIconFor(Food food) {
    var ingredients = food.ingredients.toSet();
    if (ingredients.contains('vegetarisch') && ingredients.contains('vegan')) {
      ingredients.remove('vegetarisch');
    }

    // Filter allergens, since those are going to be displayed differently
    var filteredIngredients = ingredients.where((ingredient) => !CanteenHelper.isAllergen(ingredient));

    return filteredIngredients.map(
            (ingredient) =>
            IconTheme(
              data: IconThemeData(color: primaryColorOfTheme),
              child: ImageIcon(AssetImage(CanteenHelper.getIconPathFor(ingredient))),
            )
    ).toList();
  }



  Widget _getErrorContent() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text("Ups! Es ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?", textAlign: TextAlign.center,),
      ),
    );
  }
}
