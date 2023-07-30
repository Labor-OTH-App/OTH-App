class Feed {
  Feed({
    this.rssUrl,
    this.type,
    this.alias,
    this.selected,
  });

  factory Feed.fromJson(Map<String, dynamic> data) => Feed(
        rssUrl: data['rss'],
        type: data['type'],
        selected: data['selected'] ?? false,
        alias: data['alias'] ?? '',
      );

  // changeable
  String rssUrl;
  String type;
  String alias;
  bool selected = false;

  Map<String, dynamic> toMap() => {
        'rss': rssUrl,
        'type': type,
        'selected': selected,
        'alias': alias,
      };
}
