class Feed {
  String rssUrl;
  String type;
  String alias;
  bool selected;

  Feed({this.rssUrl, this.type, this.alias, this.selected});

  Feed.fromJson(Map<String, dynamic> data) {
    rssUrl = data["rss"];
    type = data["type"];
    selected = data["selected"] ?? false;
  }

  Map<String, dynamic> toMap() => {
        "rss": rssUrl,
        "type": type,
        "selected": selected,
      };
}
