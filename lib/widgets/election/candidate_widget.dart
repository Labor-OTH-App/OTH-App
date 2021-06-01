import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/models/election/candidate_detail_screen_arguments.dart';
import 'package:oth_app/screens/election/candidate_detail_screen.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';

class CandidateWidget extends StatefulWidget {
  final Candidate candidate;
  final bool showDeleteDialog;

  CandidateWidget(this.candidate, this.showDeleteDialog);

  @override
  _CandidateWidgetState createState() =>
      _CandidateWidgetState(candidate, candidate.isFavorite, showDeleteDialog);
}

class _CandidateWidgetState extends State<CandidateWidget> {
  Candidate candidate;
  bool _isFavorite;
  bool showDeleteDialog;

  _CandidateWidgetState(this.candidate, this._isFavorite, bool showDeleteDialog);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer(
        bloc: BlocProvider.of<CandidateBloc>(context),
        listener: (BuildContext context, CandidateState state) {
          if (state is CandidateLoaded) {
            setState(() {
              candidate.isFavorite = state.candidates
                  .firstWhere((itCandidate) => itCandidate.id == candidate.id)
                  .isFavorite;
              _isFavorite = candidate.isFavorite;
            });
          }
        },
        builder: (BuildContext context, CandidateState state) => _getContent());
  }

  Widget _getContent() {
    return Padding(
      padding: const EdgeInsets.all(0.0),
      child: Padding(
        padding: const EdgeInsets.only(top: 10.0, left: 10.0, right: 10.0),
        child: new GestureDetector(
          onTap: () => Navigator.of(context).pushNamed(
              CandidateDetailScreen.routeName,
              arguments: CandidateDetailScreenArguments(
                  candidateId: candidate.id)),
          child: Card(
            elevation: 5,
            margin: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 2.0),
            shadowColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: EdgeInsets.only(
                                left: 10.0, top: 7.0, bottom: 3.0),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    candidate.firstName + candidate.lastName,
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.black,
                                        fontWeight: FontWeight.normal),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(_isFavorite
                                      ? Icons.bookmark
                                      : Icons.bookmark_border),
                                  iconSize: 30,
                                  onPressed: () async {
                                    if (this._isFavorite && showDeleteDialog) { // TODO
                                //      final ConfirmAction action =
                                //      await _asyncConfirmDialog(context);

                                 //     setState(() {
                                 //       if (action == ConfirmAction.ACCEPT) {
                                 //         setState(
                                   //               () => this._isFavourite = false);
                                    //      BlocProvider.of<JobMarketBloc>(
                                   //           context)
                                   //           .add(UpdateFavouriteStatus(
                                   //           jobItem));
                                   //     }
                                   //   });
                                 //   } else {
                                    //  setState(() {
                                    //    this._isFavourite = !_isFavourite;
                                    //    BlocProvider.of<JobMarketBloc>(context)
                                    //        .add(
                                   //         UpdateFavouriteStatus(jobItem));
                                   //   });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 9.0),
                            child: Row(
                              children: <Widget>[
                                const ImageIcon(
                                  AssetImage(
                                      "assets/icons/job_market/hotel-mit-drei-etagen.png"),
                                  size: 16,
                                ),
                                Flexible(
                                  child: Wrap(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                            left: 9.0, top: 1.0),
                                        child: Text(
                                          candidate.course,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                                left: 9.0, top: 0.0, bottom: 0.0),
                            child: Row(
                              children: <Widget>[
                                const ImageIcon(
                                  AssetImage(
                                      "assets/icons/job_market/platzhalter-zuordnen.png"),
                                  size: 16,
                                ),
                                Flexible(
                                  child: Wrap(
                                    children: [
                                      Padding(
                                        padding: EdgeInsets.only(
                                            left: 9.0, top: 6.0, bottom: 8.0),
                                        child: Text(
                                          "Semester " + candidate.term.toString(),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future _asyncConfirmDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // user must tap button for close dialog!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Favorit löschen?'),
          content: const Text('Soll der Favorit gelöscht werden?'),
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
