import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/widgets/election/candidate_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class CandidateFavoritesScreen extends StatefulWidget {
  static const routeName = "/candidate_favorites_screen";

  const CandidateFavoritesScreen({Key key}) : super(key: key);

  @override
  _CandidateFavoritesScreenState createState() {
    return _CandidateFavoritesScreenState();
  }
}

class _CandidateFavoritesScreenState extends State<CandidateFavoritesScreen> {
  AppLocalizations _loc;

  _CandidateFavoritesScreenState();

  @override
  Widget build(BuildContext context) {
    _loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: _appBarView(),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).requestFocus(FocusNode());
        },
        child: SingleChildScrollView(
          child: SizedBox(
            // Display height - height of the appbar - height of the status bar of the mobile phone. This is done to only allow scrolling when the keyboard is open
            height: MediaQuery.of(context).size.height -
                AppBar().preferredSize.height -
                MediaQuery.of(context).padding.top,
            width: MediaQuery.of(context).size.width,
            child: Column(
              children: <Widget>[
                Expanded(
                  child: _favoriteCandidatesListView(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _appBarView() => AppBar(
        title: Text(_loc.election_candidate_favorites_title.toUpperCase()),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: _loc.election_candidate_favorites_delete_all,
            onPressed: () async {
              final ConfirmAction action = await _asyncConfirmDialog(context);
              setState(() {
                if (action == ConfirmAction.ACCEPT) {
                  BlocProvider.of<CandidateBloc>(context)
                      .add(DeleteFavorites());
                }
              });
            },
          )
        ],
      );

  Widget _favoriteCandidatesListView() {
    return BlocConsumer(
      bloc: BlocProvider.of<CandidateBloc>(context),
      listener: buildUiOnState,
      builder: buildUiOnState,
    );
  }

  Widget buildUiOnState(BuildContext context, CandidateState state) {
    if (state is CandidateUninitialized || state is CandidateLoading) {
      return _getLoadingContent();
    }
    if (state is CandidateLoaded) {
      if (state.candidates.isEmpty) {
        return _getNoContent();
      }
      return _getLoadedContent(state.favoriteCandidates);
    }
    return _getErrorContent();
  }

  Widget _getNoContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        _loc.election_candidate_favorites_no_content,
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _getLoadedContent(List<Candidate> favoriteCandidates) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: favoriteCandidates.length,
      itemBuilder: (BuildContext context, int index) => CandidateWidget(
          key: Key(favoriteCandidates[index].id.toString()),
          candidate: favoriteCandidates[index],
          isFavorite: favoriteCandidates[index].isFavorite),
    );
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        _loc.election_candidate_favorites_error,
        textAlign: TextAlign.center,
      ),
    );
  }

  Future _asyncConfirmDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // user must tap button for close dialog!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(_loc.election_candidate_favorites_dialog_title),
          content: Text(_loc.election_candidate_favorites_dialog_content),
          actions: [
            TextButton(
              child: Text(_loc.election_candidate_favorites_dialog_cancel),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.CANCEL);
              },
            ),
            TextButton(
              child: Text(_loc.job_market_item_alert_okay),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.ACCEPT);
              },
            )
          ],
        );
      },
    );
  }
}
