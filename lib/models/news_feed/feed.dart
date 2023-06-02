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
      );

  final String rssUrl;
  final String type;
  final String alias;

  // changeable
  bool selected;

  Map<String, dynamic> toMap() => {
        'rss': rssUrl,
        'type': type,
        'selected': selected,
      };
}
