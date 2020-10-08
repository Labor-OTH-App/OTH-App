import 'package:flutter_test/flutter_test.dart';
import 'package:oth_app/providers/config.dart';


void main() {
  final config = Config();

  final faculties = [
    {'id': 'ANK', 'name': 'Angewandte Natur- und Kulturwissenschaften'},
    {'id': 'ARC', 'name': 'Architektur'},
    {'id': 'BAU', 'name': 'Bauingenieurwesen'},
    {'id': 'BW', 'name': 'Betriebswirtschaft'},
    {'id': 'EI', 'name': 'Elektro- und Informationstechnik'},
    {'id': 'MB', 'name': 'Maschinenbau'},
    {'id': 'ASG', 'name': 'Angewandte Sozial- und Gesundheitswissenschaften'},
    {'id': 'IM', 'name': 'Informatik und Mathematik'},
    {'id': 'AL', 'name': 'Alumni'},
    {'id': 'EXT', 'name': 'Extern'}
  ];

  // Test the loading of the default faculties on timeout
  test("Faculties should be loaded", () async {
    await config.loadFaculties();

    expect(config.faculties, faculties);
  });

  // Test deep copy
  test("Validate, that deep copy is working correctly", () {
    final testItem = {"id": "Test"};

    // Add test item to the faculties
    config.faculties.add(testItem);

    expect(config.faculties.contains(testItem), false);
  });

}