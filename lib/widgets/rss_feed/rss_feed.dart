import 'package:flutter/material.dart';
import 'package:oth_app/helpers/rss_feed_helpers.dart';
import 'package:oth_app/models/feed_item.dart';
import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/faculty_selection.dart';

class RssFeedScreen extends StatefulWidget {
  static const routeName = "/rss_feed_screen";

/*
  final String rssFeedUrl;
  RssFeedScreen({this.rssFeedUrl});
*/
  final String rssFeedUrl =
      "https://www.oth-regensburg.de/fakultaeten/informatik-und-mathematik/schwarzes-brett/rss.xml";

  @override
  _RssFeedScreenState createState() => _RssFeedScreenState();
}

class _RssFeedScreenState extends State<RssFeedScreen> {
  List<FeedItem> _feedItems = [];

  @override
  void initState() {
    _loadFeedItems();

    super.initState();
  }

  void _loadFeedItems() async {
    final items = await RssFeedHelpers().getFeed(widget.rssFeedUrl);
    setState(() {
      _feedItems = items;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: _feedItemsListView(),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text("News-Feed"),
        actions: <Widget>[
          MyPopupMenu(),
        ],
      );

  Widget _feedItemsListView() => ListView.builder(
        itemCount: _feedItems.length,
        itemBuilder: _buildFeedItem,
      );

  Widget _buildFeedItem(BuildContext context, int index) =>
      FeedItemWidget(_feedItems[index]);
}

class MyPopupMenu extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<faculties>(
      onSelected: (faculties option) {
        switch (option) {
          case faculties.ANK:
            // ...handle hurricane option

            break;
          case faculties.ARC:
            // ...handle hurricane option
            break;
          case faculties.BAU:
            // ...handle hurricane option
            break;
          case faculties.BW:
            // ...handle hurricane option
            break;
          case faculties.EI:
            // ...handle hurricane option
            break;
          case faculties.MB:
            // ...handle hurricane option
            break;
          case faculties.ASG:
            // ...handle hurricane option
            break;
          case faculties.IM:
            // ...handle hurricane option

            break;
        }
        print(option.toString());
      },
      itemBuilder: (BuildContext context) {
        return <PopupMenuEntry<faculties>>[
          PopupMenuItem(
            child: Text('Angewandte Natur und Kulturwissenschaften'),
            value: faculties.ANK,
          ),
          PopupMenuItem(
            child: Text('Architektur'),
            value: faculties.ARC,
          ),
          PopupMenuItem(
            child: Text('Bauingenieurwesen'),
            value: faculties.BAU,
          ),
          PopupMenuItem(child: Text('Betriebswirtschaft'), value: faculties.BW),
          PopupMenuItem(
            child: Text('Elektro und Informationstechnik'),
            value: faculties.EI,
          ),
          PopupMenuItem(
            child: Text('Maschinenbau'),
            value: faculties.MB,
          ),
          PopupMenuItem(
            child: Text('Angewandte Sozial und Gesundheitswissenschaften'),
            value: faculties.ASG,
          ),
          PopupMenuItem(
            child: Text('Informatik und Mathematik'),
            value: faculties.IM,
          ),
        ];
      },
    );
  }
}

enum faculties { ANK, ARC, BAU, BW, EI, MB, ASG, IM }
