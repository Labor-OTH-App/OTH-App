import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text("MENSAPLAN"),
        actions: <Widget>[
          _buildIngredientPopupMenu()
        ],
      ),
      body: Column(
        children: <Widget>[
          Container(
            child: CanteenSelection(),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Container(
            child: DateSelection(),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Expanded(
            child: FoodList(),
          )
        ],
      ),
    );
  }

  Widget _buildIngredientPopupMenu() {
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
  }

  Widget _buildIngredientPopupMenuButton(String ingredientName, String ingredientIconName) {
    var primaryColorOfTheme = Theme.of(context).primaryColor;

    return PopupMenuItem(
      child: Row(children: <Widget>[
        Container(
            margin: EdgeInsets.only(right: 8),
            child: IconTheme(
              data: IconThemeData(color: primaryColorOfTheme),
              child:  ImageIcon(AssetImage(CanteenHelper.getIconPathFor(ingredientIconName))),
            )),
        Expanded(
            child: Text(ingredientName,
                style: TextStyle(color: primaryColorOfTheme)))
      ]),
      enabled: false,
    );
  }
}
