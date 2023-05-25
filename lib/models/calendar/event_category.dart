import 'package:flutter/material.dart';

class EventCategory {
  EventCategory({this.name, this.isSelected, this.color});

  factory EventCategory.fromJson(Map<String, dynamic> data) => EventCategory(
        name: data['name'],
        isSelected: data['isSelected'] ?? true,
        color: data['color'] != null
            ? Color(int.parse('0xff${data['color']}'))
            : null,
      );

  final String name;
  final Color color;

  // changeable
  bool isSelected;

  Map<String, dynamic> toMap() => {
        'name': name,
        'isSelected': isSelected,
        'color': color?.toString()?.substring(10, color.toString().length - 1),
      };
}
