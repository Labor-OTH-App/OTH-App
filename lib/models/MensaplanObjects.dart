import 'package:flutter/material.dart';

class CanteenDTO {
  final int id;
  final String name;
  final String city;
  final String address;

  CanteenDTO({this.id, this.name, this.city, this.address});

  factory CanteenDTO.fromJson(Map<String, dynamic> json) {
    return CanteenDTO(
      id: json['id'],
      name: json['name'],
      city: json['city'],
      address: json['address'],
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
  final String city;
  final String address;
  final List<String> dates;

  Canteen(CanteenDTO canteenDTO, List<String> dates)
      : id = canteenDTO.id,
        name = canteenDTO.name,
        city = canteenDTO.city,
        address = canteenDTO.address,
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

class OpeningDatesDTO {
  final String date;
  final bool closed;

  OpeningDatesDTO(this.date, this.closed);

  factory OpeningDatesDTO.fromJson(Map<String, dynamic> json) {
    return new OpeningDatesDTO(json['date'], json['closed']);
  }
}