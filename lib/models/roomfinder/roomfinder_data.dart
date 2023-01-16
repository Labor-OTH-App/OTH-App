import 'package:oth_app/logger/logger.dart';

import 'equipment.dart';

class RoomfinderData {
  List<String> buildingLetters;
  List<Equipment> equipments;
  List<String> roomTypes;

  RoomfinderData(this.buildingLetters, this.equipments, this.roomTypes);

  RoomfinderData.fromJSON(Map<String, dynamic> data) {
    var roomFinderFilterData = data['roomFinderFilter'];
    if (roomFinderFilterData == null) {
      AppLogger.w('Invalid roomfinder data format.');
      return;
    }
    buildingLetters = roomFinderFilterData['buildings']?.cast<String>();
    equipments = roomFinderFilterData['equipment']
        ?.map<Equipment>((equipment) => Equipment.fromJson(equipment))
        ?.toList();
    roomTypes = roomFinderFilterData['roomTypes']?.cast<String>();
  }
}
