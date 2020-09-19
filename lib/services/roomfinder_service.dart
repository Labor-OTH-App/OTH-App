import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/http_helper.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/services/base_service.dart';


class RoomFinderService {
  final dateFormat = DateFormat('yyyy-MM-dd');

  BaseService _baseService = BaseService();

  Future<List<Building>> getAllBuildings({DateTime date, String start : '', String end: '', String buildingLetter: '', List<String> equipment, List<String> roomType, int requestCount: 20}) async {
    try {
      // Setting up query parameters
      Map<String, dynamic> queryParameters = {};
      if (date != null) queryParameters["date"] = dateFormat.format(date);
      if (start.isNotEmpty) queryParameters["start"] = start;
      if (end.isNotEmpty) queryParameters["end"] = end;
      if (buildingLetter.isNotEmpty) queryParameters["building"] = buildingLetter;
      if (equipment != null) queryParameters["equipment"] = equipment;
      if (roomType != null) queryParameters["roomType"] = roomType;

      // Building the URL out of the query parameters (dio package did the encoding wrong, thus it had to be done manually)
      var path = APIConfig.ROOMFINDER_PATH + buildPathFromQueryParameters(queryParameters);

      // Making GET request
      final response = await _baseService.get(path, requestCount: requestCount);

      // Parsing the buildings from the response
      List rawBuildings = List.from(response.data);

      List<Building> buildings = rawBuildings.map((building) => Building.fromJson(building)).toList();

      return buildings;
    } catch (error) {
      return Future.error(error);
    }
  }
}
