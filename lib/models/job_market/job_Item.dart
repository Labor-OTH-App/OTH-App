import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';


class JobItem extends Equatable {
  int id;
  String title;
  String logo;
  String url;
  String company;

  //double latitude;
  //double longitude;
  String country;

  //DateTime date;
  bool isFavorite = false;

  JobItem(
      {this.id, this.title, this.logo, this.url, this.company, this.country})
      : super([id, title, logo, url, company, country]);

  JobItem.fromJson(Map<String, dynamic> data) {
    this.id = data["id"];
    this.title = data["title"];
    this.logo = data["logo"];
    this.url = data["url"];
    this.company = data["company"];
    //this.latitude = data["lat"] == null ? null : data["lat"].toDouble();
    //this.longitude = data["lng"]== null ? null : data["lng"].toDouble();
    this.country = data["country"];
    this.isFavorite = data["isFavorite"] == null ? false : data["isFavorite"];
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "title": title,
        "logo": logo,
        "url": url,
        "company": company,
        //"lat": latitude == null ? null : latitude,
        //"lng": longitude == null ? null : longitude,
        "country": country,
        //"date" : date,
        "isFavorite": isFavorite == null ? false : isFavorite,
      };
}
