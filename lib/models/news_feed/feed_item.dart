class FeedItem {
  String title;
  String description;
  String link;
  DateTime date;
  String content;

  FeedItem(this.title, this.description, this.link, this.date, this.content);

  FeedItem.fromJson(Map<String, dynamic> data){
    this.title = data["title"];
    this.description = data["description"];
    this.link = data["link"];
    this.date = DateTime.parse(data["date"]);
    this.content = data["content"];
  }

  Map<String, dynamic> toMap() => {
    "title" : title,
    "description" : description,
    "link" : link,
    "date" : date.toIso8601String(),
    "content" : content,
  };
}
