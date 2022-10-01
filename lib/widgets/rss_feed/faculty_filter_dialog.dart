import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_bloc.dart';
import 'package:oth_app/blocs/lecture/lecture_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/blocs/news_feed/news_feed_state.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/helpers/news_feed/rss_feed_helpers.dart';
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/languages_service.dart';

class FacultyFilterDialog extends StatefulWidget {
  const FacultyFilterDialog({Key key}) : super(key: key);

  @override
  _FacultyFilterDialogState createState() => _FacultyFilterDialogState();
}

class _FacultyFilterDialogState extends State<FacultyFilterDialog> {
  final List<Faculty> _faculties = [];
  List<Feed> _additionalFeeds = [];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Provider.of<LanguagesService>(context).isGermanOn ? const Text("Auswahl der Neuigkeiten"): const Text("News selection"),
      content: BlocBuilder(
        bloc: BlocProvider.of<NewsFeedBloc>(context),
        builder: (BuildContext context, NewsFeedState state) {
          if (state is NewsFeedUninitialized) {
            return _getLoadingContent();
          } else if (state is NewsFeedLoading) {
            return _getLoadingContent();
          } else if (state is NewsFeedLoaded) {
            for (Faculty f in state.faculties) {
              if (_faculties.singleWhere(
                      (element) => element.identifier == f.identifier,
                      orElse: () => null) ==
                  null) {
                _faculties.add(Faculty.fromJson(f.toMap()));
              }
            }
            _additionalFeeds = RssFeedHelpers().getAdditionalFeeds();
            if (state.additionalFeeds != null) {
              for (Feed f in state.additionalFeeds) {
                _additionalFeeds
                    .singleWhere((element) => element.alias == f.alias)
                    .selected = true;
              }
            }
            for (Feed f in _additionalFeeds) {
              if (f.selected == null) {
                _additionalFeeds
                    .singleWhere((element) => element.alias == f.alias)
                    .selected = false;
              }
            }
            return FacultyList(
              faculties: _faculties,
              additionalFeeds: _additionalFeeds,
            );
          } else if (state is NewsFeedFailed) {
            return _getErrorContent();
          }

          return _getErrorContent();
        },
      ),
      actions: <Widget>[
        TextButton(
          child: Text(
            Provider.of<LanguagesService>(context).isGermanOn ? 'Abbrechen': 'Cancel',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          child: Text(
            'Ok',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () async {
            if (_faculties.isNotEmpty) {
              await FacultyStore.instance
                  .update(_faculties, saveFeedSelection: false);
              List<Feed> feeds = [];
              for (Feed f in _additionalFeeds) {
                if (f.selected) {
                  feeds.add(f);
                }
              }
              _updateAdditionalSelectedFeeds(feeds);
              BlocProvider.of<NewsFeedBloc>(context).add(UpdateNewsFeed());
              BlocProvider.of<LectureBloc>(context).add(UpdateLecture());
            }
            Navigator.of(context).pop();
          },
        )
      ],
    );
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  void _updateAdditionalSelectedFeeds(List<Feed> additionalFeeds) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> feeds = [];
    for (Feed f in additionalFeeds) {
      feeds.add(f.alias);
    }
    prefs.setStringList('selected_feeds', feeds);
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
          Provider.of<LanguagesService>(context).isGermanOn ? "Ups! Es ist leider ein Fehler aufgetreten.\nProbier's später nochmal." : "Oops! Sorry, an error has occurred.\nTry again later",
          textAlign: TextAlign.center),
    );
  }
}

class FacultyList extends StatefulWidget {
  final List<Faculty> faculties;
  final List<Feed> additionalFeeds;

  const FacultyList({Key key, @required this.faculties, this.additionalFeeds})
      : super(key: key);

  @override
  _FacultyListState createState() => _FacultyListState();
}

class _FacultyListState extends State<FacultyList> {
  List<Faculty> _faculties;
  List<Feed> _additionalFeeds;

  @override
  void initState() {
    super.initState();
    _faculties = widget.faculties;
    _additionalFeeds = widget.additionalFeeds;
  }

  void _handleAllSelected(bool allSelected) {
    if (allSelected) {
      for (int i = 0; i < _faculties.length; i++) {
        setState(() {
          _faculties[i].selectedInFeed = true;
          if (i < _additionalFeeds.length) {
            _additionalFeeds[i].selected = true;
          }
        });
      }
    } else {
      for (int i = 0; i < _faculties.length; i++) {
        setState(() {
          _faculties[i].selectedInFeed = false;
          if (i < _additionalFeeds.length) {
            _additionalFeeds[i].selected = false;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Feed> additionalFeeds = RssFeedHelpers().getAdditionalFeeds();
    return SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        height: MediaQuery.of(context).size.height * 0.9,
        child: Scrollbar(
          thumbVisibility: true,
          child: ListView.builder(
            shrinkWrap: true,
            primary: true,
            itemCount: _faculties.length + _additionalFeeds.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return CheckboxListTile(
                  activeColor: Theme.of(context).primaryColor,
                  value: _faculties.every((faculty) {
                    return faculty.selectedInFeed == true;
                  }),
                  onChanged: (allSelected) => _handleAllSelected(allSelected),
                  title: const Text('Alle auswählen'),
                );
              } else if (index > _faculties.length) {
                return CheckboxListTile(
                  activeColor: Theme.of(context).primaryColor,
                  value:
                      _additionalFeeds[index - _faculties.length - 1].selected,
                  onChanged: (changedValue) async {
                    setState(() {
                      _additionalFeeds[index - _faculties.length - 1].selected =
                          changedValue;
                    });
                  },
                  title: Text(
                      additionalFeeds[index - _faculties.length - 1].alias),
                );
              } else if (![""].contains(_faculties[index - 1].identifier)) {
                return CheckboxListTile(
                  activeColor: _faculties[index - 1].color ?? Theme.of(context).primaryColor,
                  value: _faculties[index - 1].selectedInFeed,
                  onChanged: (changedValue) async {
                    setState(() {
                      _faculties[index - 1].selectedInFeed = changedValue;
                    });
                  },
                  title: Text(_faculties[index - 1].name),
                );
              } else {
                return CheckboxListTile(
                  onChanged: null,
                  activeColor: Theme.of(context).primaryColor,
                  value: _faculties[index - 1].selectedInFeed,
                  title: Text(_faculties[index - 1].name),
                );
              }
            },
          ),
        ));
  }
}
