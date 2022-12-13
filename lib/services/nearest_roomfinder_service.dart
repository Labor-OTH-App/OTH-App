import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/http_helper.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/services/base_service.dart';

class NearestRoomFinderService {
  final dateFormat = DateFormat('yyyy-MM-dd');

  final BaseService _baseService = BaseService();

  Future<Building> getNearestFreeRooms(
      {DateTime date,
      RoomTime roomTime,
      //String buildingLetter,
      List<Equipment> equipment,
      List<String> roomTypes,
      int requestCount = 20,
      double latitude,
      double longitude,
      int floor,
      int numberOfRooms}) async {
    try {
      // Setting up query parameters
      Map<String, dynamic> queryParameters = {};
      if (date != null) queryParameters["date"] = dateFormat.format(date);
      if (roomTime != null) {
        if (roomTime.start.isNotEmpty) {
          queryParameters["start"] = roomTime.start;
        }
        if (roomTime.end.isNotEmpty) queryParameters["end"] = roomTime.end;
      }
      //if (buildingLetter != null) queryParameters["building"] = buildingLetter;
      if (equipment != null) {
        queryParameters["equipment"] =
            equipment.map((equipment) => equipment.id).toList();
      }
      if (roomTypes != null) queryParameters["roomType"] = roomTypes;

      if (latitude != null) queryParameters["latitude"] = latitude;
      if (longitude != null) queryParameters["longitude"] = longitude;
      if (numberOfRooms != null) {
        queryParameters["numberOfRooms"] = numberOfRooms;
      }
      if (floor != null) queryParameters["floor"] = floor;

      // Building the URL out of the query parameters (dio package did the encoding wrong, thus it had to be done manually)
      var path = APIConfig.NEAREST_ROOMFINDER_PATH +
          buildPathFromQueryParameters(queryParameters);

      // Making GET request
      final response = await _baseService.get(path, requestCount: requestCount);

      List nearestBuildings = List.from(response.data);

      return Building.fromJson(nearestBuildings[0]);
    } catch (error) {
      return Future.error(error);
    }
  }
}
