import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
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
import 'package:shared_preferences/shared_preferences.dart';

class FacultyFilterDialog extends StatefulWidget {
  const FacultyFilterDialog({Key key}) : super(key: key);

  @override
  State<FacultyFilterDialog> createState() => _FacultyFilterDialogState();
}

class _FacultyFilterDialogState extends State<FacultyFilterDialog> {
  final List<Faculty> _faculties = [];

  AppLocalizations _loc;
  List<Feed> _additionalFeeds = [];

  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  Future<void> _updateAdditionalSelectedFeeds(
    List<Feed> additionalFeeds,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final feeds = <String>[];
    for (final feed in additionalFeeds) {
      feeds.add(feed.alias);
    }
    unawaited(prefs.setStringList('selected_feeds', feeds));
  }

  Widget _getErrorContent() => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          _loc.rss_feed_faculty_filter_error,
          textAlign: TextAlign.center,
        ),
      );

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(_loc.rss_feed_faculty_filter_dialog_title),
      content: BlocBuilder(
        bloc: BlocProvider.of<NewsFeedBloc>(context),
        builder: (context, state) {
          if (state is NewsFeedUninitialized) {
            return _getLoadingContent();
          } else if (state is NewsFeedLoading) {
            return _getLoadingContent();
          } else if (state is NewsFeedLoaded) {
            for (final faculty in state.faculties) {
              if (_faculties.singleWhere(
                    (element) => element.identifier == faculty.identifier,
                    orElse: () => null,
                  ) ==
                  null) {
                _faculties.add(Faculty.fromJson(faculty.toMap()));
              }
            }
            _additionalFeeds = RssFeedHelpers().getAdditionalFeeds();
            if (state.additionalFeeds != null) {
              for (final feed in state.additionalFeeds) {
                _additionalFeeds
                    .singleWhere((element) => element.alias == feed.alias)
                    .selected = true;
              }
            }
            for (final feed in _additionalFeeds) {
              if (feed.selected == null) {
                _additionalFeeds
                    .singleWhere((element) => element.alias == feed.alias)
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
          onPressed: Navigator.of(context).pop,
          child: Text(
            _loc.rss_feed_faculty_filter_dialog_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        TextButton(
          child: Text(
            _loc.rss_feed_faculty_filter_dialog_okay,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: () async {
            if (_faculties.isNotEmpty) {
              await FacultyStore.instance
                  .update(_faculties, saveFeedSelection: false);
              final feeds = <Feed>[];
              for (final feed in _additionalFeeds) {
                if (feed.selected) {
                  feeds.add(feed);
                }
              }
              unawaited(_updateAdditionalSelectedFeeds(feeds));

              if (!mounted) {
                return;
              }
              BlocProvider.of<NewsFeedBloc>(context).add(UpdateNewsFeed());
              BlocProvider.of<LectureBloc>(context).add(UpdateLecture());
            }

            if (!mounted) {
              return;
            }
            Navigator.of(context).pop();
          },
        )
      ],
    );
  }
}

class FacultyList extends StatefulWidget {
  const FacultyList({Key key, @required this.faculties, this.additionalFeeds})
      : super(key: key);

  final List<Faculty> faculties;
  final List<Feed> additionalFeeds;

  @override
  State<FacultyList> createState() => _FacultyListState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<Faculty>('faculties', faculties))
      ..add(IterableProperty<Feed>('additionalFeeds', additionalFeeds));
  }
}

class _FacultyListState extends State<FacultyList> {
  AppLocalizations _loc;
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
      for (var i = 0; i < _faculties.length; i++) {
        setState(() {
          _faculties[i].selectedInFeed = true;
          if (i < _additionalFeeds.length) {
            _additionalFeeds[i].selected = true;
          }
        });
      }
    } else {
      for (var i = 0; i < _faculties.length; i++) {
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
    _loc = AppLocalizations.of(context);
    final additionalFeeds = RssFeedHelpers().getAdditionalFeeds();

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
                value: _faculties
                    .every((faculty) => faculty.selectedInFeed == true),
                onChanged: _handleAllSelected,
                title: Text(_loc.rss_feed_faculty_filter_select_all),
              );
            } else if (index > _faculties.length) {
              return CheckboxListTile(
                activeColor: Theme.of(context).primaryColor,
                value: _additionalFeeds[index - _faculties.length - 1].selected,
                onChanged: (changedValue) {
                  setState(() {
                    _additionalFeeds[index - _faculties.length - 1].selected =
                        changedValue;
                  });
                },
                title: Text(
                  additionalFeeds[index - _faculties.length - 1].alias,
                ),
              );
            } else if (![''].contains(_faculties[index - 1].identifier)) {
              return CheckboxListTile(
                activeColor: _faculties[index - 1].color ??
                    Theme.of(context).primaryColor,
                value: _faculties[index - 1].selectedInFeed,
                onChanged: (changedValue) {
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
      ),
    );
  }
}
