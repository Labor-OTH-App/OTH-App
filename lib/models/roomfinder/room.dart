class Room {
  String roomName;
  String roomType;
  String equipment;
  String locationLink;
  DateTime startDate;
  DateTime endDate;

  Room(this.roomName, this.roomType, this.equipment, this.locationLink, this.startDate, this.endDate);

  Room.fromJson(Map<String, dynamic> data){
    this.roomName = data["Name"];
    this.roomType = data["Type"];
    this.equipment = data["equipment"];
    this.locationLink = data["locationLink"];
    this.startDate = DateTime.parse(data["start"]);
    this.endDate = DateTime.parse(data["end"]);
  }

  Map<String, dynamic> toMap() => {
    "Name" : roomName,
    "Type" : roomType,
    "equipment" : equipment,
    "locationLink" : locationLink,
    "start" : startDate.toIso8601String(),
    "end" : endDate.toIso8601String(),
  };
}