import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/faculty/faculty_bloc.dart';
import 'package:oth_app/blocs/faculty/faculty_event.dart';
import 'package:oth_app/blocs/news_feed/feed_selector_bloc.dart';
import 'package:oth_app/blocs/news_feed/feed_selector_state.dart';
import 'package:oth_app/blocs/news_feed/news_feed_bloc.dart';
import 'package:oth_app/blocs/news_feed/news_feed_event.dart';
import 'package:oth_app/data/faculty_store.dart';
import 'package:oth_app/helpers/news_feed/general_feed_helper.dart'
    as genfeedhelper;
import 'package:oth_app/models/meta/faculty.dart';
import 'package:oth_app/models/news_feed/feed.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Feed Selection Dialog (Faculties + Additional feeds)
class FacultyFilterDialog extends StatefulWidget {
  const FacultyFilterDialog({Key key}) : super(key: key);

  @override
  State<FacultyFilterDialog> createState() => _FacultyFilterDialogState();
}

class _FacultyFilterDialogState extends State<FacultyFilterDialog> {
  List<Faculty> _faculties = [];

  AppLocalizations _loc;
  List<Feed> _additionalFeeds = [];

  /// Loading indicator
  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  /// Persist selection changes in additional feeds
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

  /// Get padded error text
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
        bloc: BlocProvider.of<FeedSelectorBloc>(context),
        builder: (context, state) {
          if (state is FeedSelectorUninitialized) {
            return _getLoadingContent();
          } else if (state is FeedSelectorLoading) {
            return _getLoadingContent();
          } else if (state is FeedSelectorLoaded) {
            _faculties = state.faculties;
            _additionalFeeds = state.additionalFeeds;
            return FacultyList(
              faculties: _faculties,
              additionalFeeds: _additionalFeeds,
            );
          } else if (state is FeedSelectorFailed) {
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
                if (feed.selected == true) {
                  feeds.add(feed);
                }
              }
              unawaited(_updateAdditionalSelectedFeeds(feeds));

              if (mounted) {
                BlocProvider.of<NewsFeedBloc>(context).add(UpdateNewsFeed());
                BlocProvider.of<FacultyBloc>(context).add(UpdateFaculty());
              }
            }

            if (mounted) {
              Navigator.of(context).pop();
            }
          },
        )
      ],
    );
  }
}

/// Widget for the faculty list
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

  /// Update the selection when select all is applied
  void _handleAllSelected(bool allSelected) {
    setState(() {
      for (var i = 0; i < _faculties.length; i++) {
        _faculties[i].selectedInFeed = allSelected;
      }
      for (var i = 0; i < _additionalFeeds.length; i++) {
        _additionalFeeds[i].selected = allSelected;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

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
                value: _faculties.every((faculty) => faculty.selectedInFeed) &&
                    _additionalFeeds.every(_isFeedSelected),
                onChanged: _handleAllSelected,
                title: Text(_loc.rss_feed_faculty_filter_select_all),
              );
            } else if (index > _faculties.length) {
              return CheckboxListTile(
                activeColor: Theme.of(context).primaryColor,
                value: _isFeedSelected(
                  _additionalFeeds[index - _faculties.length - 1],
                ),
                onChanged: (changedValue) {
                  setState(() {
                    _additionalFeeds[index - _faculties.length - 1].selected =
                        changedValue;
                  });
                },
                title: Text(
                  genfeedhelper.getLocalizedFeedName(
                    _additionalFeeds[index - _faculties.length - 1].alias,
                    _loc,
                  ),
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
                title: Text(
                  genfeedhelper.getLocalizedFeedName(
                    _faculties[index - 1].identifier,
                    _loc,
                  ),
                ),
              );
            } else {
              return CheckboxListTile(
                onChanged: null,
                activeColor: Theme.of(context).primaryColor,
                value: _faculties[index - 1].selectedInFeed,
                title: Text(
                  genfeedhelper.getLocalizedFeedName(
                    _faculties[index - 1].identifier,
                    _loc,
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  bool _isFeedSelected(Feed feed) {
    return feed.selected != null && feed.selected;
  }
}
