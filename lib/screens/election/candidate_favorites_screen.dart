import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/widgets/election/candidate_widget.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CandidateFavoritesScreen extends StatefulWidget {
  static const routeName = "/candidate_favorites_screen";

  const CandidateFavoritesScreen({Key key}) : super(key: key);

  @override
  _CandidateFavoritesScreenState createState() {
    return _CandidateFavoritesScreenState();
  }
}

class _CandidateFavoritesScreenState extends State<CandidateFavoritesScreen> {
  _CandidateFavoritesScreenState() {
    //
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //_refresh();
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
        title: const Text("KANDIDAT:INNEN"),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: "Alle Favoriten löschen",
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
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        "Keine Kandidat:innen zu Favoriten hinzugefügt.",
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _getLoadedContent(List<Candidate> favoriteCandidates) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: favoriteCandidates.length,
      itemBuilder: (BuildContext context, int index) => CandidateWidget(
          candidate: favoriteCandidates[index],
          isFavorite: favoriteCandidates[index].isFavorite,
          showDeleteDialog: true),
    );
  }

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Text(
          "Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal.",
          textAlign: TextAlign.center),
    );
  }

  Future _asyncConfirmDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // user must tap button for close dialog!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Favoriten löschen?'),
          content: const Text('Sollen alle Favoriten gelöscht werden?'),
          actions: [
            TextButton(
              child: const Text('ABBRECHEN'),
              onPressed: () {
                Navigator.of(context).pop(ConfirmAction.CANCEL);
              },
            ),
            TextButton(
              child: const Text('OK'),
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
