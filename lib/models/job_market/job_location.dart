class JobLocation {

  JobLocation(this.lat, this.lng, this.radius);

  JobLocation.fromJson(Map<String, dynamic> data) {
    lat = data['lat'];
    lng = data['lng'];
    radius = data['radius'];
  }
  double lat;
  double lng;
  int radius;

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng, 'radius': radius};
}
