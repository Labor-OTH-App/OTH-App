import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/http_helper.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/services/base_service.dart';

class RoomFinderService {
  final dateFormat = DateFormat('yyyy-MM-dd');

  final BaseService _baseService = BaseService();

  Future<List<Building>> getAllBuildings({
    DateTime date,
    RoomTime roomTime,
    String buildingLetter,
    List<Equipment> equipment,
    List<String> roomTypes,
    int requestCount = 20,
  }) async {
    try {
      // Setting up query parameters
      final Map<String, dynamic> queryParameters = {};
      if (date != null) {
        queryParameters['date'] = dateFormat.format(date);
      }
      if (roomTime != null) {
        if (roomTime.start.isNotEmpty) {
          queryParameters['start'] = roomTime.start;
        }
        if (roomTime.end.isNotEmpty) {
          queryParameters['end'] = roomTime.end;
        }
      }
      if (buildingLetter != null) {
        queryParameters['building'] = buildingLetter;
      }
      if (equipment != null) {
        queryParameters['equipment'] =
            equipment.map((equipment) => equipment.id).toList();
      }
      if (roomTypes != null) {
        queryParameters['roomType'] = roomTypes;
      }

      // Building the URL out of the query parameters
      // (dio package did the encoding wrong, thus it had to be done manually)
      final path = APIConfig.roomfinderPath +
          buildPathFromQueryParameters(queryParameters);

      // Making GET request
      final response = await _baseService.get(path, requestCount: requestCount);

      // Parsing the buildings from the response
      final List rawBuildings = List.from(response.data);

      final List<Building> buildings =
          rawBuildings.map((building) => Building.fromJson(building)).toList();

      return buildings;
    } on Exception catch (error) {
      return Future.error(error);
    }
  }
}
