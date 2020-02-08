import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:load/load.dart';
import 'package:oth_app/helpers/rss_feed_helpers.dart';
import 'package:oth_app/models/faculty.dart';
import 'package:oth_app/models/feed_item.dart';
import 'package:oth_app/services/faculty_service.dart';
import 'package:oth_app/widgets/rss_feed/feed_item_widget.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';

class RssFeedScreen extends StatefulWidget {
  static const routeName = "/rss_feed_screen";

  @override
  _RssFeedScreenState createState() => _RssFeedScreenState();
}

class _RssFeedScreenState extends State<RssFeedScreen> {
  Config config;
  List<FeedItem> _feedItems = [];

  @override
  void initState() {
    config = Provider.of<Config>(context, listen: false);
    _loadFeedItems();
    super.initState();
  }

  void _loadFeedItems() async {
    String facultyRssUrl =
        await _getCurrentFacultyFeedUrl(config.getSelectedFaculty());
    final items = await RssFeedHelpers().getFeed(facultyRssUrl);
    //request data for faculty (with dio)
    setState(() {
      _feedItems = items;
    });
  }

  Future<String> _getCurrentFacultyFeedUrl(String facultyId) async {
    Faculty faculty = await FacultyService().getFacultyById(facultyId);
    if (faculty.feeds.length == 0) return "";

    return faculty.feeds[0].rssUrl;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: LoadingProvider(
        child: _feedItemsListView(),
      ),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text("News-Feed"),
        actions: <Widget>[
          MyPopupMenu(updateFeed: _loadFeedItems),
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
  final VoidCallback updateFeed;

  MyPopupMenu({this.updateFeed});

  void _updateConfig(String value, Config config) {
    config.setSelectedFaculty(value);
    updateFeed();
  }

  @override
  Widget build(BuildContext context) {
    Config config = Provider.of<Config>(context, listen: false);
    return PopupMenuButton<faculties>(
      icon: const Icon(Icons.filter_list),
      onSelected: (faculties option) {
        switch (option) {
          case faculties.ANK:
            _updateConfig("ANK", config);
            showCustomLoadingWidget(Container());
            break;
          case faculties.ARC:
            _updateConfig("ARC", config);
            showCustomLoadingWidget(Container());
            break;
          case faculties.BAU:
            //_updateConfig("BAU", config);
            break;
          case faculties.BW:
            _updateConfig("BW", config);
            showCustomLoadingWidget(Container());
            break;
          case faculties.EI:
            _updateConfig("EI", config);
            showCustomLoadingWidget(Container());
            break;
          case faculties.MB:
            _updateConfig("MB", config);
            showCustomLoadingWidget(Container());
            break;
          case faculties.ASG:
            //_updateConfig("ASG", config);
            break;
          case faculties.IM:
            _updateConfig("IM", config);
            showCustomLoadingWidget(Container());
            break;
        }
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
