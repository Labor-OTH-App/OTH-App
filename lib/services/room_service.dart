import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/university_room/university_room.dart';

import 'package:oth_app/services/base_service.dart';

class RoomService {
  final BaseService _baseService = BaseService();

  Future<List<UniversityRoom>> getUniversityRooms() async {
    final response = await _baseService.get(APIConfig.roomsPath);

    return List<dynamic>.of(response.data)
        .map((room) => UniversityRoom.fromJson(room))
        .toList();
  }
}
