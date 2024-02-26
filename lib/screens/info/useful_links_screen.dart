import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_icons_helper/flutter_icons_helper.dart';
import 'package:oth_app/blocs/useful_links/useful_links_bloc.dart';
import 'package:oth_app/blocs/useful_links/useful_links_event.dart';
import 'package:oth_app/blocs/useful_links/useful_links_state.dart';
import 'package:oth_app/models/useful_links/useful_link.dart';
import 'package:oth_app/models/useful_links/useful_link_container.dart';
import 'package:oth_app/models/useful_links/useful_link_group.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// The useful links screen
class UsefulLinksScreen extends StatefulWidget {
  const UsefulLinksScreen({Key key}) : super(key: key);

  static const routeName = '/useful-links-screen';

  @override
  State<UsefulLinksScreen> createState() => _UsefulLinksScreenState();
}

/// The state for the useful links screen
class _UsefulLinksScreenState extends State<UsefulLinksScreen> {
  /// Mapping for the module handbook link
  /// (to be replaced by a module handbook feature)
  static const Map<String, String> _linksToModuleHandBooks = {
    'ANK': 'https://natur-kulturwissenschaften.oth-regensburg.de/studium#c7299',
    'ARC':
        'https://architektur.oth-regensburg.de/studium/studierende/katalog-der-modulhandbuecher',
    'BAU': 'https://bauingenieurwesen.oth-regensburg.de/studium',
    'BW': 'https://betriebswirtschaft.oth-regensburg.de/studium',
    'EI': 'https://elektro-informationstechnik.oth-regensburg.de/studium',
    'MB': 'https://maschinenbau.oth-regensburg.de/',
    'ASG': 'https://sozial-gesundheitswissenschaften.oth-regensburg.de/studium',
    'IM': 'https://informatik-mathematik.oth-regensburg.de/studium#c15930',
    'AL': '',
    'EXT': ''
  };

  AppLocalizations _loc;
  Completer<void> _refreshCompleter;
  IconHelper _iconHelper;

  @override
  void initState() {
    super.initState();
    _refreshCompleter = Completer<void>();
    _iconHelper = IconHelper();
  }

  String _getLocalLinkName(UsefulLink link) {
    if (_loc.localeName == 'de') {
      return link.nameDe;
    } else {
      return link.nameEn;
    }
  }

  String _getLocalGroupName(UsefulLinkGroup group) {
    if (_loc.localeName == 'de') {
      return group.nameDe;
    } else {
      return group.nameEn;
    }
  }

  IconData _resolveIcon(String symbolId) {
    if (symbolId == null) {
      return null;
    }
    if (symbolId.contains('.')) {
      return _iconHelper.getIconByName(symbolId);
    }

    return _iconHelper.getIconByName('MaterialIcons.$symbolId');
  }

  /// Refresh the useful links
  Future<void> _refresh() async {
    BlocProvider.of<UsefulLinksBloc>(context).add(UpdateLinks());
    return _refreshCompleter.future;
  }

  /// Bloc listener -> buildUiOnState
  Widget _usefulLinksListView() => BlocConsumer(
        bloc: BlocProvider.of<UsefulLinksBloc>(context),
        builder: buildUiOnState,
        listener: buildUiOnState,
      );

  /// Handle state changes
  Widget buildUiOnState(BuildContext context, UsefulLinksState state) {
    if (state is UsefulLinksUninitialized) {
      return _getLoadingContent();
    } else if (state is UsefulLinksLoading) {
      return _getLoadingContent();
    } else if (state is UsefulLinksLoaded) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getLoadedContent(state.container);
    } else if (state is UsefulLinksLoadingError) {
      _refreshCompleter.complete();
      _refreshCompleter = Completer();
      return _getErrorContent();
    }

    // Treat all other cases as error
    _refreshCompleter.complete();
    _refreshCompleter = Completer();
    return _getErrorContent();
  }

  /// Loading Indicator
  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  /// Error text with refresh icon
  Widget _getErrorContent() =>
      _getRefreshableText(_loc.useful_links_loading_error);

  /// Generalized Text with refresh icon
  Widget _getRefreshableText(String text) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              child: Center(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            CircleAvatar(
              radius: 28,
              backgroundColor: Color(int.parse('0xffcfd1d1')),
              child: IconButton(
                icon: const Icon(
                  Icons.refresh_outlined,
                  size: 30,
                  color: Colors.black,
                ),
                tooltip: _loc.rss_feed_tooltip_refresh,
                onPressed: _refresh,
              ),
            )
          ],
        ),
      );

  /// Build the UI from the [UsefulLinkContainer]
  Widget _getLoadedContent(UsefulLinkContainer container) {
    final ungrouped = container.ungrouped;
    final groups = container.groups;
    final list = <Widget>[];
    final module = _buildListTileForModuleHandBooks();

    // Make a group header for the ungrouped links if necessary
    if (ungrouped != null || module != null) {
      list.add(_buildDivider(_loc.useful_links_divider_pinned, Icons.push_pin));
    }

    // Build the ungrouped at the bottom
    if (ungrouped != null) {
      ungrouped.sort((a, b) => a.seqNr.compareTo(b.seqNr));
      for (final link in ungrouped) {
        list.add(
          _buildListTile(
            _getLocalLinkName(link),
            link.url,
            _resolveIcon(link.symbolId),
          ),
        );
      }
    }

    // Append the module handbook at the end of the ungrouped list
    if (module != null) {
      list.add(module);
    }

    // Append all groups
    if (groups != null) {
      groups?.sort((a, b) => a.seqNr.compareTo(b.seqNr));

      for (final group in groups) {
        // Only display groups that contain links
        if (group.links != null && group.links.isNotEmpty) {
          // Create the head divider (symbolizing the group)
          list.add(
            _buildDivider(
              _getLocalGroupName(group),
              _resolveIcon(group.symbolId),
            ),
          );

          // Append the links of the group
          final links = group.links..sort((a, b) => a.seqNr.compareTo(b.seqNr));
          for (final link in links) {
            list.add(
              _buildListTile(
                _getLocalLinkName(link),
                link.url,
                _resolveIcon(link.symbolId),
              ),
            );
          }
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: ListTile.divideTiles(
        context: context,
        tiles: list,
      ),
    );
  }

  /// Build a (group) divider
  Widget _buildDivider(String title, IconData icon) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: ListTile(
          leading: Icon(icon, size: 35),
          title: Text(
            title,
            style: TextStyle(
              fontSize: Theme.of(context).textTheme.titleLarge.fontSize,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
      );

  /// Build a link entry
  Widget _buildListTile(String name, String link, IconData icon) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ListTile(
          leading: Icon(icon, size: 35),
          title: Text(name),
          onTap: () async =>
              launchUrlString(link, mode: LaunchMode.externalApplication),
        ),
      );

  /// Build the module handbook entry
  /// (to be replaced by a future module handbook feature)
  Widget _buildListTileForModuleHandBooks() {
    var link = '';
    final selectedFaculty =
        Provider.of<Config>(context, listen: false).selectedFaculty;

    _linksToModuleHandBooks.forEach((key, value) {
      if (key == selectedFaculty) {
        link = value;
      }
    });

    if (link.isEmpty == false) {
      return _buildListTile(
        '${_loc.useful_links_btn_faculty_modules} ($selectedFaculty)',
        link,
        Icons.view_module,
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_loc.useful_links_title.toUpperCase()),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        color: Theme.of(context).primaryColor,
        onRefresh: _refresh,
        child: _usefulLinksListView(),
      ),
    );
  }
}
