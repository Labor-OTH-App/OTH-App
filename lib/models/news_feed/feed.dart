class Feed {
  String rssUrl;
  String type;

  Feed({this.rssUrl, this.type});

  Feed.fromJson(Map<String, dynamic> data) {
    this.rssUrl = data["rss"];
    this.type = data["type"];
  }

  Map<String, dynamic> toMap() => {
        "rss": rssUrl,
        "type": type,
      };
}
