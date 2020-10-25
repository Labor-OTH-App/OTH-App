import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/models/canteen/canteen.dart';
import 'package:oth_app/models/canteen/opening_date.dart';
import 'package:oth_app/repositories/canteen_repository.dart';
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
  final CanteenRepository _canteenRepository = CanteenRepository.instance;

  var primaryColorOfTheme;

  Canteen selectedCanteen;
  OpeningDate selectedDate;
  PageController foodListController = PageController();

  @override
  void initState() {
    super.initState();
    _canteenRepository.getStoredCanteen().then(
      (canteen) {
        setState(() {
          selectedCanteen = canteen;
          selectedDate = CanteenHelper.getFirstDateOrNull(selectedCanteen);
        });
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    primaryColorOfTheme = Theme.of(context).primaryColor;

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
            child: createCanteenSelectionButton(_canteenRepository.getCanteens()),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Container(
            child: DateSelection(selectedCanteen, selectedDate, foodListController, _pageChanged),
            margin: EdgeInsets.only(top: 10.0, right: 10.0, left: 10.0),
          ),
          Expanded(
            child: FoodList(selectedCanteen, selectedDate, foodListController, _pageChanged),
          )
        ],
      ),
    );
  }

  /// ********************************
  ///             APP BAR
  /// ********************************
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

  /// ********************************
  ///        CANTEEN SELECTION
  /// ********************************
  Widget createCanteenSelectionDialog(List<Canteen> canteens) {
    return AlertDialog(
      title: Text("Wähle deine Mensa"),
      content: SingleChildScrollView(
        child: Container(
          height: MediaQuery.of(context).size.height * 0.6,
          width: MediaQuery.of(context).size.height * 0.9,
          child: ListView.builder(
            itemCount: canteens.length,
            itemBuilder: (context, index) {
              return RadioListTile(
                title: Text(canteens[index].name),
                activeColor: Colors.black,
                value: canteens[index],
                groupValue: canteens.firstWhere((canteen) => canteen.id == selectedCanteen.id),
                onChanged: (canteen) => _select(canteen),
                controlAffinity: ListTileControlAffinity.trailing,
              );
            },
          ),
        ),
      ),
      actions: <Widget>[
        FlatButton(
          child: Text("Ok", style: TextStyle(color: Colors.black)),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget createCanteenSelectionButton(List<Canteen> canteens) {
    return Container(
      decoration: BoxDecoration(
        color: primaryColorOfTheme,
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      height: 40,
      child: InkWell(
        child: Padding(
          padding: const EdgeInsets.all(2.5),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  selectedCanteen == null ? "" : selectedCanteen.name,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: _getTextStyle(Colors.white, 18),
                ),
              ),
            ],
          ),
        ),
        onTap: () => showDialog(
          context: context,
          builder: (ctx) => createCanteenSelectionDialog(canteens),
        ),
      ),
    );
  }

  void _select(Canteen canteen) {
    setState(() {
      selectedCanteen = canteen;
    });
    _canteenRepository.storeSelectedCanteen(canteen);
    Navigator.of(context).pop();
  }

  TextStyle _getTextStyle(Color color, double fontSize) {
    return TextStyle(
        color: color,
        letterSpacing: 1.5,
        fontSize: fontSize,
        fontWeight: FontWeight.normal);
  }

  void _pageChanged(int newPage) {
    setState(() {
      selectedDate = selectedCanteen.dates[newPage];
    });
  }
}
