class Room {
  String roomName;
  String roomType;
  String interior;
  String locationLink;
  DateTime startDate;
  DateTime endDate;

  Room(this.roomName, this.roomType, this.interior, this.locationLink, this.startDate, this.endDate);

  Room.fromJson(Map<String, dynamic> data){
    this.roomName = data["roomName"];
    this.roomType = data["roomType"];
    this.interior = data["interior"];
    this.locationLink = data["locationLink"];
    this.startDate = DateTime.parse(data["startDate"]);
    this.endDate = DateTime.parse(data["endDate"]);
  }

  Map<String, dynamic> toMap() => {
    "roomName" : roomName,
    "roomType" : roomType,
    "interior" : interior,
    "locationLink" : locationLink,
    "startDate" : startDate.toIso8601String(),
    "endDate" : endDate.toIso8601String(),
  };
}