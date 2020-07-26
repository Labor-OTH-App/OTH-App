import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/services/base_service.dart';

class RoomFinderService {
  BaseService _baseService = BaseService();

  Future<List<Room>> getAllRooms({int requestCount: 0}) async {
    try {
      final res = await _baseService.get(
          APIConfig.ROOMFINDER_PATH, requestCount: requestCount);
      final data = res.data["rooms"];

      assert(data is List);

      //rooms
      List<Room> rooms = [];
      /*for (var r in res.data["rooms"]) {
        Room room = Room.fromJson(r);
        rooms.add(room);
      }*/

      //test rooms
      int testRoomLen = 10;

      foreach(testRoomLen) {
        Room room;
        room.name = "TestRoomName" + testRoomLen;
        room.longName = "TestRoomLongName" + testRoomLen;
        room.type = "TestRoomType" + testRoomLen;

        Equipment eq;
        eq.name = "EqName" + testRoomLen;
        eq.infos = "EqInfos" + testRoomLen;
        room.equipments.add(eq);

        RoomTime time;
        time.start = DateTime.now().add(new Duration(hours: testRoomLen));
        time.end = DateTime.now().add(new Duration(hours: testRoomLen+1));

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
      final roomData = res.data["rooms"];

      return Room.fromJson(roomData);
    } catch (error) {
      return Future.error(error);
    }
  }
}