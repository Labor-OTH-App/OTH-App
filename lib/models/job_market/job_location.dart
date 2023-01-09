class JobLocation {
  double lat;
  double lng;
  int radius;

  JobLocation(this.lat, this.lng, this.radius);

  JobLocation.fromJson(Map<String, dynamic> data) {
    lat = data['lat'];
    lng = data['lng'];
    radius = data['radius'];
  }

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng, 'radius': radius};
}
