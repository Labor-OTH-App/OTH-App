class JobItem {
  int id;
  String title;
  String logo;
  String url;
  String company;

  String country;

  DateTime refreshDate;
  bool isFavorite = false;

  JobItem(this.id, this.title, this.logo, this.url, this.company, this.country);

  JobItem.fromJson(Map<String, dynamic> data) {
    this.id = data["id"];
    this.title = decode(data["title"]);
    this.logo = data["logo"];
    this.url = data["url"];
    this.company = decode(data["company"]);
    this.country = data["country"];
    this.isFavorite = data["isFavorite"] == null ? false : data["isFavorite"];
    this.refreshDate = data["refreshDate"] == null
        ? null
        : DateTime.parse(data["refreshDate"]);
  }

  Map<String, dynamic> toMap() => {
        "id": id,
        "title": title,
        "logo": logo,
        "url": url,
        "company": company,
        "country": country,
        "refreshDate": refreshDate == null ? null : refreshDate.toString(),
        "isFavorite": isFavorite == null ? false : isFavorite,
      };

  String decode(String input) {
    return input.replaceAll(RegExp(r'[^\x20-\x7E-ÄÖÜäöü]'), '');
  }
}
