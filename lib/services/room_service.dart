import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/university_room/university_room.dart';

import 'package:oth_app/services/base_service.dart';

class RoomService {
  final BaseService _baseService = BaseService();

  Future<List<UniversityRoom>> getUniversityRooms() async {
    final res = await _baseService.get(APIConfig.roomsPath);

    final List rawRooms = List.from(res.data);

    final List<UniversityRoom> parsedRooms = [];

    for (int i = 0; i < rawRooms.length; i++) {
      final room = rawRooms[i];
      parsedRooms.add(UniversityRoom.fromJson(room));
    }

    return parsedRooms;
  }
}
