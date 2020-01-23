import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class FilterProvider with ChangeNotifier {

  List<bool> _values = [true, true, true, true];
  final List<String> _categories = ['Party', 'Informationen', 'Fachschaft IM', 'Career Service'];

  Future<void> storeSelectedFilters(List<bool> values) async {
    final prefs = await SharedPreferences.getInstance();
    for(int i = 0; i < _categories.length; i++) {
      prefs.setBool(_categories[i], values[i]);
    }
  }

  List<String> get categories {
    return [..._categories];
  }

  List<bool> get filterValues {
    return [..._values];
  }

  Future<void> loadStoredFilterValues() async {
    final prefs = await SharedPreferences.getInstance();
    for(int i = 0; i < _categories.length; i++) {
      if(prefs.containsKey(_categories[i]))
        _values[i] = prefs.getBool(_categories[i]);
    }
  }
}