import 'package:flutter/material.dart';

class CanteenDTO {
  final int id;
  final String name;

  CanteenDTO({this.id, this.name});

  factory CanteenDTO.fromJson(Map<String, dynamic> json) {
    return CanteenDTO(
      id: json['id'],
      name: json['name'],
    );
  }
}

class Ingredient {
  final String name;
  final ImageIcon icon;

  Ingredient(this.name, this.icon);
}

class Canteen {
  final int id;
  final String name;
  final List<OpeningDate> dates;

  Canteen(CanteenDTO canteenDTO, List<OpeningDate> dates)
      : id = canteenDTO.id,
        name = canteenDTO.name,
        this.dates = dates;
}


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

class FoodPrice {
  final double student;
  final double employees;
  final double pupils;
  final double others;

  FoodPrice(this.student, this.employees, this.pupils, this.others);
}

class OpeningDate {
  final String date;
  final bool closed;

  OpeningDate(this.date, this.closed);

  factory OpeningDate.fromJson(Map<String, dynamic> json) {
    return new OpeningDate(json['date'], json['closed']);
  }
}
