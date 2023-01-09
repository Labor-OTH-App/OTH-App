import 'package:dio/dio.dart';

import 'package:oth_app/models/canteen/food_price.dart';

class Food {

  Food(this.name, this.category, this.foodPrice, this.ingredients, this.url);

  factory Food.fromJson(Map<String, dynamic> json) => Food(
        json['name'],
        json['category'],
        FoodPrice(json['prices']['students'], json['prices']['employees'],
            json['prices']['pupils'], json['prices']['other']),
        List.from(json['notes']),
        json['url'],
      );
  final String name;
  final String category;
  final FoodPrice foodPrice;
  final List<String> ingredients;
  String url;
}

Future<void> sortFoodInfo(Response rawData, List<Food> foodItems) async {
  final List<String> listFoodInfo = [];

  final RegExp regExpSemiStructuredDataToFoodInfo = RegExp(
    r"artikel'>(.+?)<",
    caseSensitive: false,
    multiLine: false,
  );

  final RegExp regExpFoodInfoToSortedUrl = RegExp(
    r'www(.+?)\.jpg',
    caseSensitive: false,
    multiLine: false,
  );

  final unsortedFoodInfo =
      regExpSemiStructuredDataToFoodInfo.allMatches(rawData.data.toString());
  for (final element in unsortedFoodInfo) {
    if (element[0].contains('www')) {
      listFoodInfo.add(regExpFoodInfoToSortedUrl
          .stringMatch(element[0].toString())
          .toString());
    } else if (element[0].contains(' <')) {
      listFoodInfo.add(element[0]
          .toString()
          .substring(9, element[0].toString().indexOf(' <')));
    } else if (element[0].contains('<')) {
      listFoodInfo.add(element[0]
          .toString()
          .substring(9, element[0].toString().indexOf('<')));
    } else {
      listFoodInfo.add(null);
    }
  }

  listFoodInfo.asMap().forEach((i, value) {
    if (i + 1 != listFoodInfo.length && listFoodInfo[i + 1].contains('www')) {
      for (final element in foodItems) {
        if (element.name == listFoodInfo[i]) {
          element.url = listFoodInfo[i + 1];
        }
      }
    }
  });
}
