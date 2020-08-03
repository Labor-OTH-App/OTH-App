import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/filter.dart';
import 'package:oth_app/models/roomfinder/freerooms.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/services/base_service.dart';

class RoomFinderService {
  BaseService _baseService = BaseService();

  Future<List<FreeRooms>> getAllFreeRooms({int requestCount: 0}) async {
    try {
      /*final res = await _baseService.get(
          APIConfig.ROOMFINDER_PATH, requestCount: requestCount);
      final freeRoomOverviewData = res.data;

      assert(freeRoomsOverviewData is List);*/

      //overview items
      List<FreeRooms> freeRooms = [];
      /*for (var r in res.data) {
        FreeRoomsOverviewItem overviewItem = Room.fromJson(r);
        freeRoomsOverviewItems.add(overviewItem);
      }*/

      //test free rooms overview items
      for (int testRoomLen = 1; testRoomLen <= 10; testRoomLen++) {
        FreeRooms freeRoomsItems = FreeRooms(
          ["Fakultät " + testRoomLen.toString()],
          "Gebäude " + testRoomLen.toString(),
          [
            Room(
                "G00" + testRoomLen.toString(),
                testRoomLen.toString() + " freie Räume",
                "CIP-Pool " + testRoomLen.toString(),
                [
                  Equipment("A3 Drucker Schwarz/Weiß " + testRoomLen.toString(),
                      "4ct for page " + testRoomLen.toString())
                ],
                RoomTime(DateTime.now().add(new Duration(hours: testRoomLen)),
                    DateTime.now().add(new Duration(hours: testRoomLen + 1))))
          ],
          "Location Link",
          new Filter(
              "FilterRoomName",
              "FilterLongName",
              "FilterType",
              [
                Equipment("Beamer " + testRoomLen.toString(),
                    "Drucker, Rechner " + testRoomLen.toString())
              ],
              RoomTime(DateTime.now().add(new Duration(hours: testRoomLen)),
                  DateTime.now().add(new Duration(hours: testRoomLen + 1))),
              DateTime.now()),
        );
        freeRooms.add(freeRoomsItems);
      }
      return freeRooms;
    } catch (error) {
      return Future.error(error);
    }
  }

  List<Room> _getTestRooms() {
    List<Room> rooms = [];
    for (int testRoomLen = 1; testRoomLen <= 10; testRoomLen++) {
      Room room = Room(
          "G00" + testRoomLen.toString(),
          testRoomLen.toString() + " freie Räume",
          "Gebäude " + testRoomLen.toString(),
          [
            Equipment("Beamer " + testRoomLen.toString(),
                "Drucker, Rechner " + testRoomLen.toString())
          ],
          RoomTime(DateTime.now().add(new Duration(hours: testRoomLen)),
              DateTime.now().add(new Duration(hours: testRoomLen + 1))));

      rooms.add(room);
    }
    return rooms;
  }

  Future<List<Room>> getAllRooms({int requestCount: 0}) async {
    try {
      /*final res = await _baseService.get(
          APIConfig.ROOMFINDER_PATH, requestCount: requestCount);
      final freeRoomOverviewData = res.data;
      final roomsData = res.data["rooms"];

      assert(freeRoomsOverviewData is List);
      assert(roomsData is List);*/

      //rooms
      List<Room> rooms = [];
      /*for (var r in res.data["rooms"]) {
        Room room = Room.fromJson(r);
        rooms.add(room);
      }*/

      //test rooms

      for (int testRoomLen = 1; testRoomLen <= 10; testRoomLen++) {
        Room room = Room(
            "G00" + testRoomLen.toString(),
            testRoomLen.toString() + " freie Räume",
            "Gebäude " + testRoomLen.toString(),
            [
              Equipment("Beamer " + testRoomLen.toString(),
                  "Drucker, Rechner " + testRoomLen.toString())
            ],
            RoomTime(DateTime.now().add(new Duration(hours: testRoomLen)),
                DateTime.now().add(new Duration(hours: testRoomLen + 1))));

        rooms.add(room);
      }
      return rooms;
    } catch (error) {
      return Future.error(error);
    }
  }

  Future<Room> getRoomsById(String id, {int requestCount: 0}) async {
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
