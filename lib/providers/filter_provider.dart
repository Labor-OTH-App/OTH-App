import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class FilterProvider with ChangeNotifier {

  List<bool> _values = List.generate(18, (index) => true);
  final List<String> _categories = ['Fachschaftsveranstaltung', 'Fakultät A', 'Fakultät ANK', 'Fakultät Bau', 'Fakultät BW', 'Fakultät EI',
    'Fakultät IM', 'Fakultät MB', 'Fakultätsveranstaltung', 'Freizeitvergnügen', 'Gesunde Hochschule', 'Infoveranstaltung',
    'Internationals welcome', 'Party', 'Schulung/Seminar', 'Sonstiges', 'StuV', 'Vortrag'];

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