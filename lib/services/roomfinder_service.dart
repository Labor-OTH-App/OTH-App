import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/services/base_service.dart';

class RoomService {
  BaseService _baseService = BaseService();

  Future<List<Room>> getAllRooms({int requestCount: 0}) async {
    try {
      final res = await _baseService.get(
          APIConfig.ROOMFINDER_PATH, requestCount: requestCount);
      final data = res.data;

      assert(data is List);


      List<Room> rooms = [];
      for (var v in res.data) {
        Room room = Room.fromJson(v);
        rooms.add(room);
      }

      return rooms;
    } catch (error) {
      return Future.error(error);
    }
  }
}