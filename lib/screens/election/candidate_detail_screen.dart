import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/repositories/election_repository.dart';
import 'package:oth_app/screens/election/candidate_favorites_screen.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CandidateDetailScreen extends StatefulWidget {
  static const routeName = "/candidate_detail_screen";

  @override
  _CandidateDetailScreenState createState() {
    return _CandidateDetailScreenState();
  }

}

class _CandidateDetailScreenState extends State<CandidateDetailScreen> {

  _CandidateDetailScreenState() {
    //
  }

  final jobMarketRepo = ElectionRepository.instance;

  Candidate _candidate;
  Future<Candidate> _candidateFuture;


  @override
  void initState() {
    super.initState();
  }


  Widget _buildContent() {


    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Card(
        elevation: 8.0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        child: Container(
          padding: const EdgeInsets.only(top: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                children: [Column(
                      children: [
                        // Bild
                      ],
                ), Column(
                      // Name und Zeug
                  children: [
                    Text(_candidate.firstName + _candidate.lastName),
                    Text(_candidate.course),
                    Text("Semester " + _candidate.term.toString()),
                    Text(_candidate.motto),
                  ],
                )],
              ),
              Row(
                children: [ListView(
                  children: <Widget>[ Text("Wahlziele: \n"),




                  ],
                ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    //_refresh();
    return Scaffold(
      appBar: _appBarView(),
    body: Center(
        child: FutureBuilder(
          future: this._candidateFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (!snapshot.hasError && snapshot.hasData) {
                _candidate = snapshot.data;
                return _buildContent();
              } else
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Ups! Beim Laden der Daten ist leider ein Fehler aufgetreten.\nBist du mit dem Internet verbunden?\nProbiere es ansonsten bitte später nochmal.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                );
            } else
              return LoadingIndicator(context).get();
          },
        )),

    );
  }

  Widget _appBarView() => AppBar(
    title: Text("KANDIDAT:INNEN"),
    centerTitle: true,
    actions: <Widget>[
    ],
  );

  Widget _getLoadingContent() {
    return Center(
      child: LoadingIndicator(context).get(),
    );
  }

  Widget _getErrorContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
          "Ups! Es ist leider ein Fehler aufgetreten.\n Probier's später nochmal.",
          textAlign: TextAlign.center),
    );
  }
}
