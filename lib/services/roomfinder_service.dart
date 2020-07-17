import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/services/base_service.dart';

class RoomFinderService {
  BaseService _baseService = BaseService();

  Future<List<Room>> getAllRooms({int requestCount: 0}) async {
    try {
      final res = await _baseService.get(
          APIConfig.ROOMFINDER_PATH, requestCount: requestCount);
      final data = res.data["rooms"];

      assert(data is List);

      List<Room> rooms = [];
      for (var r in res.data["rooms"]) {
        Room room = Room.fromJson(r);
        rooms.add(room);
      }

      return rooms;
    } catch (error) {
      return Future.error(error);
    }
  }

  Future<Room> getRoomsById(String id, {int requestCount : 0}) async {
    try {
      String path = APIConfig.ROOMFINDER_PATH + "/" + id;
      final res = await _baseService.get(path, requestCount: requestCount);
      final data = res.data["rooms"];

      return Room.fromJson(data);
    } catch (error) {
      return Future.error(error);
    }
  }
}