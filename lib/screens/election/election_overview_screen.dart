import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:oth_app/blocs/election/election_bloc.dart';
import 'package:oth_app/blocs/election/election_event.dart';
import 'package:oth_app/blocs/election/election_state.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/election/election_info.dart';
import 'package:oth_app/models/pdf_screen_arguments.dart';
import 'package:oth_app/models/webview_screen_arguments.dart';
import 'package:oth_app/screens/election/candidate_overview_screen.dart';
import 'package:oth_app/screens/election/election_informations_screen.dart';
import 'package:oth_app/screens/pdf_from_url_screen.dart';
import 'package:oth_app/screens/webview_screen.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class ElectionOverviewScreen extends StatefulWidget {
  static const routeName = '/election_overview_screen';

  const ElectionOverviewScreen({Key key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _ElectionOverviewScreenState();
}

class _ElectionOverviewScreenState extends State<ElectionOverviewScreen> {
  AppLocalizations _loc;
  Completer<void> _refreshCompleter;

  @override
  void initState() {
    _refreshCompleter = Completer<void>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _appBarView(),
      body: RefreshIndicator(
        color: Theme.of(context).primaryColor,
        onRefresh: _refresh,
        child: SizedBox(
          // Display height - height of the appbar - height of the status bar of
          // the mobile phone. This is done to only allow scrolling
          // when the keyboard is open
          height: MediaQuery.of(context).size.height -
              AppBar().preferredSize.height -
              MediaQuery.of(context).padding.top,
          width: MediaQuery.of(context).size.width,
          child: Column(
            children: <Widget>[
              Container(child: _electionOverviewGeneralInfoWidget()),
            ],
          ),
        ),
      ),
    );
  }

  int _getCurrentYear() {
    final DateTime now = DateTime.now();
    return now.year;
  }

  Widget _appBarView() => AppBar(
        title: Text(
          '${_loc.election_overview_title} '.toUpperCase() +
              _getCurrentYear().toString(),
        ),
        centerTitle: true,
      );

  /// Builds a header widget which is used as both the candidates forwarding
  /// button / box as well as the header for the election information overview.
  /// As such, in case of the candidates header, a function forwarding to the
  /// detailed candidates page may be provided
  Widget _buildHeaderBox(
    String text,
    double height,
    double paddingTop,
    double paddingBottom,
    Widget leftIcon,
    Widget rightIcon, [
    Function onPressed,
  ]) =>
      Padding(
        padding: EdgeInsets.only(
          top: paddingTop,
          left: 14,
          right: 14,
          bottom: paddingBottom,
        ),
        child: InkWell(
          // Set the onTap property to the optional forwarding function
          onTap: onPressed ?? () {},
          child: IgnorePointer(
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    offset: Offset(0, 5),
                    blurRadius: 5,
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  leftIcon,
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(
                        text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                          fontWeight: FontWeight.normal,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                  rightIcon,
                ],
              ),
            ),
          ),
        ),
      );

  Widget _buildBody() => BlocConsumer(
        bloc: BlocProvider.of<ElectionBloc>(context),
        builder: buildUionState,
        listener: buildUionState,
      );

  Widget buildUionState(BuildContext context, ElectionState state) {
    if (state is ElectionUninitialized) {
      return _getLoadingContent();
    } else if (state is ElectionLoading) {
      return _getLoadingContent();
    } else if (state is ElectionLoaded) {
      return _getLoadedContent(state.info);
    } else {
      return _getErrorContent();
    }
  }

  Future<void> _refresh() async {
    BlocProvider.of<ElectionBloc>(context).add(UpdateElection());
    return _refreshCompleter.future;
  }

  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  Widget _getErrorContent() => Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(_loc.election_error, textAlign: TextAlign.center),
        ),
      );

  /// Builds and returns the body widget that depends on the provided info
  /// coming from the API
  Widget _getLoadedContent(ElectionInfo info) => Padding(
        padding: const EdgeInsets.only(top: 126, left: 12, right: 12),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 5),
                blurRadius: 5,
              ),
            ],
          ),
          child: Card(
            elevation: 4,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            child: Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Column(
                children: <Widget>[
                  // Create text components displaying general election
                  // information
                  _buildText(
                    '${_loc.election_period}: '
                    '${_dateToString(info.electionStart)} '
                    '${_loc.election_until} ${_dateToString(info.electionEnd)}',
                  ),
                  _buildText(info.howToVoteShort ?? ''),
                  // Build divider which separates the area displaying the short
                  // general explanation for the election from the information
                  // about the amount of votes
                  _buildDivider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      _buildText(
                        '${_loc.election_available_votes}:',
                        const EdgeInsets.only(top: 8, bottom: 8, left: 30),
                      ),
                      const Expanded(child: Text(''))
                    ],
                  ),
                  // Next the information about the votes is displayed
                  _buildVotingInfoComponent(),
                  _buildDivider(),
                  // Finally, the buttons forwarding to the detailed election
                  // pages are added
                  _buildForwardingButton(
                    _loc.election_how_can_you_choose,
                    () async => Navigator.pushNamed(
                      context,
                      WebviewScreen.routeName,
                      arguments: WebViewScreenArguments(
                        title: _loc.election_information_university_choose,
                        url: APIConfig.electionGeneralInfoUrl,
                      ),
                    ),
                  ),
                  _buildForwardingButton(
                    _loc.election_what_can_you_choose,
                    () async => Navigator.pushNamed(
                      context,
                      ElectionInformationScreen.routeName,
                    ),
                  ),
                  _buildForwardingButton(
                    _loc.election_student_commitment,
                    () async => Navigator.pushNamed(
                      context,
                      PdfFromUrlScreen.routeName,
                      arguments: PdfScreenArguments(
                        title: _loc.election_student_commitment.toUpperCase(),
                        pdfUrl: APIConfig.electionOrganisationInfoUrl,
                        errorMessage: _loc.election_error.toUpperCase(),
                      ),
                    ),
                  ),
                  const Divider(
                    height: 15,
                    thickness: 3,
                    indent: 8,
                    endIndent: 8,
                    color: Colors.transparent,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  /// Returns a formatted string for the given date
  String _dateToString(DateTime date) {
    final Locale myLocale = Localizations.localeOf(context);
    return DateFormat('dd. LLLL', myLocale.countryCode).format(date);
  }

  /// Returns a column containing one row for each widget in the given widgets
  Widget _buildColumn(Iterable<Widget> widgets) {
    final List<Row> rows = <Row>[];
    for (final Widget widget in widgets) {
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[widget],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rows,
    );
  }

  /// Returns a map containing the voting information
  ///  (keys: university institutions to elect,
  ///   values: respective amount of votes)
  /// Note: this information may be better suited for the API instead of being
  ///  provided in a static way  as the amount of votes for certain university
  ///  institutions may vary from time to time
  Map<String, int> _getVotingInformationMap() => <String, int>{}
    ..putIfAbsent('Senat', () => 2)
    ..putIfAbsent('Fakultätsrat', () => 4)
    ..putIfAbsent('Konvent', () => 16);

  /// Builds the widget displaying the voting information
  Widget _buildVotingInfoComponent() {
    final Map<String, int> votingInfoMap = _getVotingInformationMap();
    return Row(
      children: <Widget>[
        Expanded(
          // Build the columns making up this component
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              _buildColumn(
                votingInfoMap.entries
                    .map(
                      (e) => _buildText(
                        e.value.toString(),
                        const EdgeInsets.only(bottom: 5, left: 13),
                      ),
                    )
                    .toList(),
              ),
              _buildColumn(
                votingInfoMap.entries.map((e) => _buildText(' x')).toList(),
              ),
              _buildColumn(
                votingInfoMap.entries.map(
                  (e) => Container(
                    padding:
                        const EdgeInsets.only(bottom: 5, left: 5, right: 5),
                    child: const ImageIcon(
                      AssetImage('assets/icons/election/vote_checkbox.png'),
                      size: 18,
                    ),
                  ),
                ),
              ),
              _buildColumn(
                votingInfoMap.entries
                    .map(
                      (e) => _buildText(
                        e.key,
                        const EdgeInsets.only(bottom: 5, left: 5),
                      ),
                    )
                    .toList(),
              )
            ],
          ),
        ),
        // Add another (empty) expanded text component which fills up the right
        // side of the widget
        const Expanded(child: Text(''))
      ],
    );
  }

  Widget _buildDivider() => const Padding(
        padding: EdgeInsets.only(top: 4, bottom: 4),
        child: Divider(
          height: 5,
          thickness: 3,
          indent: 8,
          endIndent: 8,
          color: Colors.grey,
        ),
      );

  /// Returns a padding with a default bottom padding containing the provided
  /// text. In addition, a custom padding may be provided
  Widget _buildText(String text, [EdgeInsetsGeometry padding]) => Padding(
        // Text used in Allgemeine Informationen
        padding: padding ?? const EdgeInsets.only(bottom: 5),
        child: Text(text, style: const TextStyle(fontSize: 15)),
      );

  /// Function for building the buttons forwarding to the detailed election
  /// information pages.
  /// The forwarding logic is provided via the onPressed argument
  Widget _buildForwardingButton(String buttonText, Function onPressed) => Row(
        children: <Widget>[
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.only(top: 10, left: 8, right: 8),
              child: InkWell(
                onTap: onPressed,
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: const BorderRadius.all(Radius.circular(8)),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          offset: Offset(0, 5),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    height: 48,
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios),
                          color: Colors.transparent,
                          onPressed: onPressed,
                          tooltip: buttonText,
                        ),
                        Expanded(
                          child: Text(
                            buttonText,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              letterSpacing: 1,
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.arrow_forward_ios),
                          padding: const EdgeInsets.only(left: 20),
                          color: Colors.white,
                          tooltip: buttonText,
                          onPressed: onPressed,
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );

  /// Returns a padding which may wrap an optional icon
  Widget _getPaddingForIcon(
    double leftPadding,
    double rightPadding, [
    StatelessWidget icon,
  ]) =>
      Padding(
        padding: EdgeInsets.only(left: leftPadding, right: rightPadding),
        child: icon,
      );

  /// Returns the overarching election overview widget
  Widget _electionOverviewGeneralInfoWidget() {
    Future<Object> openCandidateOverviewScreen() async =>
        Navigator.of(context).pushNamed(CandidateOverviewScreen.routeName);
    return Stack(
      children: <Widget>[
        _buildBody(),
        _buildHeaderBox(
          _loc.election_candidates_for_the_committees,
          53,
          20,
          0,
          _getPaddingForIcon(
            10,
            0,
            const ImageIcon(
              AssetImage('assets/icons/election/candidates.png'),
              size: 27,
              color: Colors.white,
            ),
          ),
          _getPaddingForIcon(
            0,
            0,
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios),
              padding: const EdgeInsets.only(top: 2, left: 20, bottom: 2),
              color: Colors.white,
              tooltip: _loc.election_candidates_for_the_committees,
              onPressed: openCandidateOverviewScreen,
            ),
          ),
          openCandidateOverviewScreen,
        ),
        _buildHeaderBox(
          _loc.election_candiates_general_informations,
          45,
          90,
          0,
          _getPaddingForIcon(
            10,
            0,
            const Icon(Icons.info, size: 30, color: Colors.white),
          ),
          _getPaddingForIcon(
            0,
            10,
            const Icon(Icons.info, size: 30, color: Colors.transparent),
          ),
          () => {},
        )
      ],
    );
  }
}
