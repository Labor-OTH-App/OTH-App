import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/roomfinder/equipment.dart';

class RoomfinderData {
  RoomfinderData({
    this.buildingLetters,
    this.equipments,
    this.roomTypes,
  });

  RoomfinderData.fromJSON(Map<String, dynamic> data) {
    if (data['roomFinderFilter'] == null) {
      AppLogger.w('Invalid roomfinder data format.');
      return;
    }
    final roomFinderFilterData =
        Map<String, dynamic>.from(data['roomFinderFilter']);

    buildingLetters = roomFinderFilterData['buildings'] != null
        ? List<String>.from(roomFinderFilterData['buildings'])
        : null;
    equipments = roomFinderFilterData['equipment'] != null
        ? List<dynamic>.of(roomFinderFilterData['equipment'])
            .map<Equipment>((equipment) => Equipment.fromJson(equipment))
            .toList()
        : null;
    roomTypes = roomFinderFilterData['roomTypes'] != null
        ? List<String>.from(roomFinderFilterData['roomTypes'])
        : null;
  }

  List<String> buildingLetters;
  List<Equipment> equipments;
  List<String> roomTypes;
}
