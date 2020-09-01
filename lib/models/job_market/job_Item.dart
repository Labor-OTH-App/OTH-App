class JobItem{
  int id;
  String title;
  String logo;
  String url;
  String company;
  double latitude;
  double longitude;
  String country;
  DateTime date;
  bool isFavorite = false;

  JobItem(this.id, this.title, this.logo, this.url, this.company, this.latitude, this.longitude, this.country, this.date);

  JobItem.fromJson(Map<String, dynamic> data){
    this.id = data["id"];
    this.title = data["title"];
    this.logo = data["logo"];
    this.url = data["url"];
    this.company = data["company"];
    this.latitude = data["lat"];
    this.longitude = data["lng"];
    this.country = data["country"];
    this.date = data["date"];
  }

  Map<String, dynamic> toMap() => {
    "id" : id,
    "title" : title,
    "logo" : logo,
    "url" : url,
    "company" : company,
    "lat" : latitude,
    "lng" : longitude,
    "country" : country,
    "date" : date,
  };
}
