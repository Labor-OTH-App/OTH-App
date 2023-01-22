import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/canteen/canteen_bloc.dart';
import 'package:oth_app/blocs/canteen/canteen_state.dart';
import 'package:oth_app/helpers/canteen/canteen_helper.dart';
import 'package:oth_app/models/canteen/food.dart';
import 'package:oth_app/widgets/canteen/food_backup_images.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:photo_view/photo_view.dart';

class FoodList extends StatefulWidget {
  const FoodList({
    Key key,
    this.selectableDates,
    this.onPageChanged,
    this.pageController,
  }) : super(key: key);

  final List<DateTime> selectableDates;
  final Function(int) onPageChanged;
  final PageController pageController;

  @override
  State<FoodList> createState() => _FoodListState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<DateTime>('selectableDates', selectableDates))
      ..add(
        ObjectFlagProperty<Function(int p1)>.has(
          'onPageChanged',
          onPageChanged,
        ),
      )
      ..add(
        DiagnosticsProperty<PageController>('pageController', pageController),
      );
  }
}

class _FoodListState extends State<FoodList> {
  AppLocalizations _loc;
  List<Uint8List> selectedImages = [];

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return PageView.builder(
      controller: widget.pageController,
      onPageChanged: widget.onPageChanged,
      itemBuilder: (context, _) => BlocConsumer(
        bloc: BlocProvider.of<CanteenPlanBloc>(context),
        listener: _buildUiOnState,
        builder: _buildUiOnState,
      ),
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

  Widget _getLoadingContent() => Center(child: LoadingIndicator(context).get());

  Widget _buildLoadedContent(List<Food> food) {
    if (food.isNotEmpty) {
      return Container(
        margin: const EdgeInsets.only(left: 10, right: 10),
        child: ListView(
          children: _buildFoodListWidgets(groupBy(food, (val) => val.category)),
        ),
      );
    } else {
      return Center(child: Text(_loc.canteen_food_list_empty));
    }
  }

  Widget _getErrorContent() => Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            _loc.canteen_food_list_error,
            textAlign: TextAlign.center,
          ),
        ),
      );

  List<Widget> _buildFoodListWidgets(Map<dynamic, List<Food>> groupedFood) {
    final widgetList = <Widget>[];
    if (groupedFood.containsKey('Suppe')) {
      widgetList.addAll(_buildFoodGroup('Suppe', groupedFood));
    }
    if (groupedFood.containsKey('Hauptgerichte')) {
      widgetList.addAll(_buildFoodGroup('Hauptgerichte', groupedFood));
    }
    if (groupedFood.containsKey('Beilagen')) {
      widgetList.addAll(_buildFoodGroup('Beilagen', groupedFood));
    }
    if (groupedFood.containsKey('Nachspeisen')) {
      widgetList.addAll(_buildFoodGroup('Nachspeisen', groupedFood));
    }
    return widgetList;
  }

  //5+6 erstellt die Gruppe Suppe
  //7+8 einmal für jedes Gericht

  List<Widget> _buildFoodGroup(
    String group,
    Map<dynamic, List<Food>> foodList,
  ) =>
      <Widget>[
        Stack(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
              child: Container(
                height: 34,
                color: Colors.white,
              ),
            ),
            Card(
              elevation: 4,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xffe3e3e3),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 3,
                      ),
                      child: Text(
                        group,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ...foodList[group].map(
          (food) => InkWell(
            // this enables us to focus the item and make the food list navigable via keyboard/dpad
            onTap: () {},
            child: Card(
              margin: const EdgeInsets.only(left: 4, right: 4, bottom: 1),
              elevation: 2,
              child: DecoratedBox(
                decoration: const BoxDecoration(color: Colors.white),
                child: ListTile(
                  dense: true,
                  title: Text(
                    food.name,
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontSize: 16,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    formatIngredients(context, food.ingredients),
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                  trailing: _buildTrailingIcon(food),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 3),
                  leading: GestureDetector(
                    onTap: () async => _showImage(
                      context,
                      _giveImage(food),
                    ), //_giveImage(food)),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: 72,
                        minHeight: 44,
                        maxWidth: 92,
                        maxHeight: 92,
                      ),
                      child: _giveImage(food),
                    ),
                  ),
                ),
              ),
            ),
          ),
        )
      ];

  Widget _giveImage(Food food) => food.url != null
      ? Image.network('https://${food.url}')
      : foodBackupPictures.containsKey(food.name)
          ? Image(image: AssetImage(foodBackupPictures[food.name]))
          : const Image(
              image: AssetImage(
                'assets/icons/mensa_extra/No_image_available.png',
              ),
            );

  Future<void> _showImage(BuildContext context, Image img) async =>
      (img != null)
          ? showGeneralDialog(
              context: context,
              pageBuilder: (dialogContex, animation, secondaryAnimation) =>
                  GestureDetector(
                onTap: Navigator.of(context).pop,
                child: PhotoView(
                  imageProvider: img.image,
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: 5.0,
                ),
              ),
            )
          : () => {};

  Widget _buildTrailingIcon(Food food) => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: <Widget>[
          Text(formatFoodPrice(food.foodPrice.student)),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: _buildIngredientIconFor(food),
          )
        ],
      );

  List<IconTheme> _buildIngredientIconFor(Food food) {
    final ingredients = food.ingredients.toSet();
    if (ingredients.contains('vegetarisch') && ingredients.contains('vegan')) {
      ingredients.remove('vegetarisch');
    }

    // Filter allergens, since those are going to be displayed differently
    final filteredIngredients =
        ingredients.where((ingredient) => !isAllergen(context, ingredient));

    return filteredIngredients
        .map(
          (ingredient) => IconTheme(
            data: IconThemeData(color: Theme.of(context).primaryColor),
            child: ImageIcon(AssetImage(getIconPathFor(ingredient))),
          ),
        )
        .toList();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
        .add(IterableProperty<Uint8List>('selectedImages', selectedImages));
  }
}
