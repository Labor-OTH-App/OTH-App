import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';
import 'package:oth_app/models/roomfinder/filter.dart';
import 'package:oth_app/models/roomfinder/building.dart';
import 'package:oth_app/models/roomfinder/room.dart';
import 'package:oth_app/models/roomfinder/time.dart';
import 'package:oth_app/services/base_service.dart';

class RoomFinderService {
  final roomFinderUrl = APIConfig.PROD_API_URL + APIConfig.API_VERSION_PATH + APIConfig.ROOMFINDER_PATH;
  final roomFinderStagingUrl = APIConfig.STG_API_URL + APIConfig.API_VERSION_PATH + APIConfig.ROOMFINDER_PATH;

  final dateFormat = DateFormat('yyyy-MM-dd');

  BaseService _baseService = BaseService();

//
//  Future<List<JobItem>> getJobs({String faculty : '', List<int> type, List<int> industry, String text : '', String country : '', String company : '', JobLocation location, DateTime since, int max = 20 }) async {
//    try {
//      Map<String, dynamic> payload = {"max": max};
//
//      if (faculty.isNotEmpty) payload["faculty"] = faculty;
//      if (type != null ) payload["type"] = type;
//      if (industry != null) payload["industry"] = industry;
//      if (text.isNotEmpty) payload["text"] = text;
//      if (country.isNotEmpty) payload["country"] = country;
//      if (company.isNotEmpty) payload["company"] = company;
//      if (location != null) payload["location"] = location.toMap();
//      if (since != null) payload["since"] = dateFormat.format(since);
//
//
//      final response = await _baseService.post(apiUrl + APIConfig.JOB_MARKET_LIST_JOBS, payload);
//
//      List rawJobs = List.from(response.data);
//
//      List<JobItem> jobItems = rawJobs.map((job) => JobItem.fromJson(job)).toList();
//
//      return jobItems;
//
//    } catch (error, stacktrace) {
//      print(error);
//      print(stacktrace);
//      return Future.error(error);
//    }
//  }

  Future<List<Building>> getAllBuildings({DateTime date, String start : '', String end: '', String buildingLetter: '',  List<String> equipment, List<String> roomType, int requestCount: 20}) async {
    try {
      // Setting up query parameters
      Map<String, dynamic> queryParameters = {};
      if (date != null) queryParameters["date"] = dateFormat.format(date);
      if (start.isNotEmpty) queryParameters["start"] = start;
      if (end.isNotEmpty) queryParameters["end"] = end;
      if (buildingLetter.isNotEmpty) queryParameters["building"] = buildingLetter;
      if (equipment != null) queryParameters["equipment"] = equipment.join(",").replaceAll(" ", "%");
      if (roomType != null) queryParameters["roomType"] = roomType.join(",").replaceAll(" ", "%");

      // Making GET request
      final response = await _baseService.get(roomFinderStagingUrl, query: queryParameters, requestCount: requestCount);

      // Parsing the buildings from the response
      List rawBuildings = List.from(response.data);

      List<Building> buildings = rawBuildings.map((building) => Building.fromJson(building)).toList();

      return buildings;
    } catch (error) {
      return Future.error(error);
    }
  }


  List<Room> getAllRooms() {
    try {
      /*final res = await _baseService.get(
          APIConfig.ROOMFINDER_PATH, requestCount: requestCount);
      final freeRoomOverviewData = res.data;
      final roomsData = res.data["rooms"];

      assert(freeRoomsOverviewData is List);
      assert(roomsData is List);

      //rooms
      List<Room> rooms = [];
      for (var r in res.data["rooms"]) {
        Room room = Room.fromJson(r);
        rooms.add(room);
      }*/

      List<Room> rooms = [];
      //test rooms
      for (int testRoomLen = 1; testRoomLen <= 10; testRoomLen++) {
        Room room = Room(
            "G00" + testRoomLen.toString(),
            testRoomLen.toString() + " freie Räume",
            "Hörsaal " + testRoomLen.toString(),
            [
              Equipment("Beamer " + testRoomLen.toString(), "Sony"),
              Equipment("A3 Drucker Schwarz/Weiß " + testRoomLen.toString(), "4ct pro Druck"),
              Equipment("Rechner " + testRoomLen.toString(), "Dell XPS")
            ],
            [RoomTime(DateTime.now().add(new Duration(hours: testRoomLen)).toString(),
                  DateTime.now().add(new Duration(hours: testRoomLen + 1)).toString())],
            "https://www.oth-regensburg.de/fileadmin/media/lageplaene/Galgenbergstr_32_K_EG_.pdf"
        );
        rooms.add(room);
      }
      return rooms;
    } catch (error) {
      return error(error);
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
