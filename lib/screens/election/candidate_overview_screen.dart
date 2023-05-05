import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/providers/config.dart';
import 'package:oth_app/screens/election/candidate_favorites_screen.dart';
import 'package:oth_app/widgets/election/candidate_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

class CandidateOverviewScreen extends StatefulWidget {
  const CandidateOverviewScreen({Key key}) : super(key: key);

  static const routeName = '/candidate_overview_screen';

  @override
  State<CandidateOverviewScreen> createState() =>
      _CandidateOverviewScreenState();
}

class _CandidateOverviewScreenState extends State<CandidateOverviewScreen> {
  _CandidateOverviewScreenState();

  AppLocalizations _loc;
  String _type;

  @override
  void initState() {
    super.initState();
  }

  Widget _appBarView() => AppBar(
        title: Text(_loc.candidate_overview_title.toUpperCase()),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.bookmark),
            tooltip: _loc.candidate_overview_show_favorites,
            onPressed: () async => Navigator.pushNamed(
              context,
              CandidateFavoritesScreen.routeName,
            ),
          )
        ],
      );

  Widget _candidatesListView() => BlocConsumer(
        bloc: BlocProvider.of<CandidateBloc>(context),
        listener: buildUiOnState,
        builder: buildUiOnState,
      );

  Widget buildUiOnState(BuildContext context, CandidateState state) {
    if (state is CandidateUninitialized || state is CandidateLoading) {
      return _getLoadingContent();
    }
    if (state is CandidateLoaded) {
      if (state.candidates.isEmpty) {
        return _getNoContent();
      }
      final type = state.type;
      return _getLoadedContent(
        filterCandidatesForType(state.candidates, type),
        type,
      );
    }
    return _getErrorContent();
  }

  Widget _getNoContent() => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          _loc.candidate_overview_no_candidates,
          textAlign: TextAlign.center,
        ),
      );

  Widget _getLoadingContent() => Center(
        child: LoadingIndicator(context).get(),
      );

  Widget _getLoadedContent(List<Candidate> candidates, String type) => Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 12, left: 6, right: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                SizedBox(
                  width: (MediaQuery.of(context).size.width - 45) / 3,
                  child: TextButton(
                    style: ButtonStyle(
                      foregroundColor: type == 'Senat'
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black54),
                      backgroundColor: type == 'Senat'
                          ? MaterialStateProperty.all<Color>(Colors.black)
                          : MaterialStateProperty.all<Color>(Colors.white),
                      overlayColor: type == 'Senat'
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black),
                    ),
                    onPressed: () => setStateForFilterType('Senat'),
                    child: Text(_loc.candidate_overview_senate),
                  ),
                ),
                SizedBox(
                  width: (MediaQuery.of(context).size.width - 45) / 3,
                  child: TextButton(
                    style: ButtonStyle(
                      foregroundColor: type == 'Studentischer Konvent'
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black54),
                      backgroundColor: type == 'Studentischer Konvent'
                          ? MaterialStateProperty.all<Color>(Colors.black)
                          : MaterialStateProperty.all<Color>(Colors.white),
                      overlayColor: type == 'Studentischer Konvent'
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black),
                    ),
                    onPressed: () =>
                        setStateForFilterType('Studentischer Konvent'),
                    child: Text(_loc.candidate_overview_convention),
                  ),
                ),
                SizedBox(
                  width: (MediaQuery.of(context).size.width - 45) / 3,
                  child: TextButton(
                    style: ButtonStyle(
                      foregroundColor: type == 'Fakultaetsrat'
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black54),
                      backgroundColor: type == 'Fakultaetsrat'
                          ? MaterialStateProperty.all<Color>(Colors.black)
                          : MaterialStateProperty.all<Color>(Colors.white),
                      overlayColor: type == 'Fakultaetsrat'
                          ? MaterialStateProperty.all<Color>(Colors.white)
                          : MaterialStateProperty.all<Color>(Colors.black),
                    ),
                    onPressed: () => setStateForFilterType('Fakultaetsrat'),
                    child: Text(_loc.candidate_overview_faculty_council),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              shrinkWrap: true,
              // provide the type as key, so the list is updated correctly
              key: Key(type),
              itemCount: candidates != null ? candidates.length : 0,
              itemBuilder: (context, index) => CandidateWidget(
                key: Key(candidates[index].id.toString()),
                candidate: candidates[index],
                isFavorite: candidates[index].isFavorite,
              ),
            ),
          ),
        ],
      );

  Widget _getErrorContent() => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              child: Text(
                _loc.candidate_overview_error,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );

  List<Candidate> filterCandidatesForType(
    List<Candidate> candidates,
    String type,
  ) {
    if (candidates.isEmpty) {
      return List<Candidate>.empty();
    }
    final filteredCandidates = <Candidate>[];
    for (final candidate in candidates) {
      if (candidate.offices.isNotEmpty) {
        for (final office in candidate.offices) {
          if (office == type) {
            if (office == 'Fakultaetsrat') {
              final faculty = Provider.of<Config>(context, listen: false)
                  .getSelectedFaculty();
              if (faculty == candidate.faculty) {
                if (!filteredCandidates.contains(candidate)) {
                  filteredCandidates.add(candidate);
                }
              }
            } else {
              if (!filteredCandidates.contains(candidate)) {
                filteredCandidates.add(candidate);
              }
            }
          }
        }
      } else {
        return List<Candidate>.empty();
      }
    }
    return filteredCandidates;
  }

  void setStateForFilterType(String type) {
    setState(() {
      _type = type;
      BlocProvider.of<CandidateBloc>(context).add(UpdateFilterType(_type));
    });
  }

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _appBarView(),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        child: SingleChildScrollView(
          child: SizedBox(
            // Display height - height of the appbar - height of the status bar
            // of the mobile phone. This is done to only allow scrolling
            // when the keyboard is open
            height: MediaQuery.of(context).size.height -
                AppBar().preferredSize.height -
                MediaQuery.of(context).padding.top,
            width: MediaQuery.of(context).size.width,
            child: _candidatesListView(),
          ),
        ),
      ),
    );
  }
}
