import 'package:oth_app/models/mensaplan/food_price.dart';

class Food {
  final String name;
  final String category;
  final FoodPrice foodPrice;
  final List<String> ingredients;

  Food(this.name, this.category, this.foodPrice, this.ingredients);

  factory Food.fromJson(Map<String, dynamic> json) {
    return Food(
        json['name'],
        json['category'],
        FoodPrice(json['prices']['students'], json['prices']['employees'], json['prices']['pupils'], json['prices']['other']),
        List.from(json['notes'])
    );
  }
}