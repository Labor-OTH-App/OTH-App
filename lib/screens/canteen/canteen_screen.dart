import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_event.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/widgets/canteen/canteen_selection.dart';
import 'package:oth_app/widgets/canteen/date_selection.dart';
import 'package:oth_app/widgets/canteen/food_list.dart';

class CanteenOverviewScreen extends StatefulWidget {
  static const routeName = '/canteen';

  const CanteenOverviewScreen({Key key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _CanteenOverviewScreenState();
}

class _CanteenOverviewScreenState extends State<CanteenOverviewScreen> {
  AppLocalizations _loc;
  final PageController _pageController = PageController();
  List<DateTime> selectableDates = getDatesForCurrentAndNextWeek();
  DateTime selectedDate = getSelectedDate();

  // Made the CanteenSelection Widget a property in order to avoid its getting rebuild on date updates, which caused an unwanted "blinking"
  final Widget canteenSelection = Container(
    margin: const EdgeInsets.only(top: 10, right: 10, left: 10),
    child: const CanteenSelection(),
  );

  void _updateDateFrom(int index) {
    final date = selectableDates[index];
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
            margin: const EdgeInsets.only(top: 10, right: 10, left: 10),
            child: DateSelection(
              selectableDates: selectableDates,
              selectedDate: selectedDate,
              pageController: _pageController,
            ),
          ),
          Expanded(
            child: FoodList(
              selectableDates: selectableDates,
              onPageChanged: _updateDateFrom,
              pageController: _pageController,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildIngredientPopupMenu() => PopupMenuButton(
        icon: const Icon(Icons.info_outline),
        tooltip: _loc.canteen_ingredients,
        itemBuilder: (context) {
          final List<PopupMenuEntry> popupMenuEntries = [];

          // Add nonAllergens to PopupMenu
          getNonAllergens(context).forEach((key, value) {
            popupMenuEntries
                .add(_buildIngredientPopupMenuItem(value, key, true));
          });
          popupMenuEntries.add(const PopupMenuDivider());

          // Add labelingIngredients to PopupMenu
          getLabelingIngredients(context).forEach((key, value) {
            popupMenuEntries.add(_buildIngredientPopupMenuItem(key, value));
          });
          popupMenuEntries.add(const PopupMenuDivider());

          // Add labelingAllergens to PopupMenu
          getLabelingAllergens(context).forEach((key, value) {
            popupMenuEntries.add(_buildIngredientPopupMenuItem(key, value));
          });

          popupMenuEntries.addAll([
            const PopupMenuDivider(),
            PopupMenuItem(value: 'ok', child: Text(_loc.canteen_okay))
          ]);

          return popupMenuEntries;
        },
      );

  Widget _buildIngredientPopupMenuItem(
    String ingredientName,
    String ingredientLabel, [
    isNonAllergen = false,
  ]) {
    final primaryColorOfTheme = Theme.of(context).primaryColor;

    return PopupMenuItem(
      value: ingredientName,
      enabled: false,
      child: Row(
        children: <Widget>[
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: isNonAllergen
                ? IconTheme(
                    data: IconThemeData(color: primaryColorOfTheme),
                    child:
                        ImageIcon(AssetImage(getIconPathFor(ingredientLabel))),
                  )
                : Text(
                    ingredientLabel,
                    style: TextStyle(
                      color: primaryColorOfTheme,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
          Expanded(
            child: Text(
              ingredientName,
              style: TextStyle(color: primaryColorOfTheme),
            ),
          )
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
        .add(IterableProperty<DateTime>('selectableDates', selectableDates));
    properties.add(DiagnosticsProperty<DateTime>('selectedDate', selectedDate));
  }
}
