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
    id = data["id"];
    title = decode(data["title"]);
    logo = data["logo"];
    url = data["url"];
    company = decode(data["company"]);
    country = data["country"];
    isFavorite = data["isFavorite"] ?? false;
    refreshDate = data["refreshDate"] == null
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
        "isFavorite": isFavorite ?? false,
      };

  String decode(String input) {
    return input.replaceAll(RegExp(r'[^\x20-\x7E-ÄÖÜäöü]'), '');
  }
}
