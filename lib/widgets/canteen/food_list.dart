import "package:collection/collection.dart";
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_state.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/models/canteen/food.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../services/languages_service.dart';

class FoodList extends StatefulWidget {
  final List<DateTime> selectableDates;
  final Function(int) onPageChanged;
  final PageController pageController;

  const FoodList(
      {Key key, this.selectableDates, this.onPageChanged, this.pageController})
      : super(key: key);

  @override
  _FoodListState createState() => _FoodListState();
}

class _FoodListState extends State<FoodList> {
  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: widget.pageController,
      onPageChanged: widget.onPageChanged,
      itemBuilder: (context, _) {
        return BlocConsumer(
          bloc: BlocProvider.of<CanteenPlanBloc>(context),
          listener: _buildUiOnState,
          builder: _buildUiOnState,
        );
      },
      itemCount: widget.selectableDates.length,
    );
  }

  Widget _buildUiOnState(BuildContext context, CanteenPlanState state) {
    if (state is CanteenPlanUninitialized) {
      return _getLoadingContent();
    } else if (state is CanteenPlanLoading) {
      return _getLoadingContent();
    } else if (state is CanteenPlanLoaded) {
      return _buildLoadedContent(state.food);
    } else if (state is CanteenPlanLoadingError) {
      return _getErrorContent();
    } else {
      return _getLoadingContent();
    }
  }

  Widget _getLoadingContent() {
    return Center(child: LoadingIndicator(context).get());
  }

  Widget _buildLoadedContent(List<Food> food) {
    if (food.isNotEmpty) {
      return Container(
          margin: const EdgeInsets.only(left: 10, right: 10),
          child: ListView(
            children:
                _buildFoodListWidgets(groupBy(food, (val) => val.category)),
          ));
    } else {
      return Center(child: Provider.of<LanguagesService>(context).isGermanOn ? const Text("Mensaplan (noch) nicht verfügbar"): const Text("Mensaplan not (yet) available"));
    }
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Provider.of<LanguagesService>(context).isGermanOn ? const Text(
          "Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.",
          textAlign: TextAlign.center,
        ) : const Text("Ups! Unfortunately, an error occurred while loading the data.\nAre you connected to the Internet?\nOtherwise please try again later.", textAlign: TextAlign.center,),
      ),
    );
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

  //5+6 erstellt die Gruppe Suppe
    //7+8 einmal für jedes Gericht

  List<Widget> _buildFoodGroup(
      String group, Map<dynamic, List<Food>> foodList) {
    var widgetList = <Widget>[];
    widgetList.add(Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4.0, 4.0, 4.0, 0.0),
          child: Container(
            height: 34,
            color: Colors.white,
          ),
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
                          fontWeight: FontWeight.normal)),
                  decoration: const BoxDecoration(
                    color: Color(0xffe3e3e3),
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 15.0, vertical: 3.0),
                ),
              ),
            ],
          ),
        ),
      ],
    ));
    widgetList.addAll(foodList[group].map((food) => InkWell(
          // this enables us to focus the item and make the food list navigable via keyboard/dpad
          onTap: () => {},
          child: Card(
            margin: const EdgeInsets.only(left: 4.0, right: 4.0, bottom: 1.0),
            elevation: 2.0,
            child: Container(
              decoration: const BoxDecoration(color: Colors.white),
              child: ListTile(
                dense: true,
                title: Text(food.name,
                    style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.normal)),
                subtitle: Text(
                    CanteenHelper.formatIngredients(food.ingredients),
                    style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        fontWeight: FontWeight.normal)),
                trailing: _buildTrailingIcon(food),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
                leading: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 72,
                    minHeight: 44,
                    maxWidth: 92,
                    maxHeight: 92,
                  ),
                  //child: food.url != null ? Image.network('https://${food.url}') : null, //Bilder einfügen
                  child: food.url != null
                      ? Image.network('https://${food.url}')
                      : food.name == 'Curry Kokos Suppe'
                          ? const Image(
                              image: AssetImage(
                                  'assets/icons/mensa_extra/curry-kokos-suppe.jpg'))
                          : food.name == 'Gemischter Salat'
                              ? const Image(
                                  image: AssetImage(
                                      'assets/icons/mensa_extra/salat.jpg'))
                              : food.name == 'Pommes frites'
                                  ? const Image(
                                      image: AssetImage(
                                          'assets/icons/mensa_extra/pommes.jpg'))
                                  : food.name == 'Mediterran Wedges'
                                      ? const Image(
                                          image: AssetImage(
                                              'assets/icons/mensa_extra/wedges.jpg'))
                                      : food.name == 'Tiramisu im Glas'
                                          ? const Image(
                                              image: AssetImage(
                                                  'assets/icons/mensa_extra/tiramisu.jpg'))
                                          : food.name == 'Heidelbeerquark'
                                              ? const Image(
                                                  image: AssetImage(
                                                      'assets/icons/mensa_extra/heidelbeerquark.jpg'))
                                              : food.name ==
                                                      'Moccapudding - vegan'
                                                  ? const Image(
                                                      image: AssetImage(
                                                          'assets/icons/mensa_extra/pudding_dark.jpg'))
                                                  :
                                                  //food.name == 'Mediterran Wedges' ? const Image(image: AssetImage('assets/icons/mensa_extra/wedges.jpg')) :

                                                  const Image(
                                                      image: AssetImage(
                                                          'assets/icons/mensa_extra/No_image_available.png')),
                  //color: Theme.of(context).colorScheme.secondary,)
                ), //Bilder einfügen
              ),
            ),
          ),
        )));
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
    var filteredIngredients = ingredients
        .where((ingredient) => !CanteenHelper.isAllergen(ingredient));

    return filteredIngredients
        .map((ingredient) => IconTheme(
              data: IconThemeData(color: Theme.of(context).primaryColor),
              child: ImageIcon(
                  AssetImage(CanteenHelper.getIconPathFor(ingredient))),
            ))
        .toList();
  }
}
