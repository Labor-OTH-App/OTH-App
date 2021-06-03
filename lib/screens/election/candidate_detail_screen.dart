import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/api_config_helper.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/models/election/candidate_detail_screen_arguments.dart';
import 'package:oth_app/repositories/election_repository.dart';
import 'package:oth_app/screens/job_market/job_market_favorites_screen.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CandidateDetailScreen extends StatefulWidget {
  static const routeName = "/candidate_detail_screen";

  CandidateDetailScreen();

  @override
  _CandidateDetailScreenState createState() {
    return _CandidateDetailScreenState();
  }
}

class _CandidateDetailScreenState extends State<CandidateDetailScreen> {
  _CandidateDetailScreenState();

  final electionRepo = ElectionRepository.instance;

  Future<Candidate> _candidateFuture;
  Candidate _candidate;
  bool _isFavorite;

  void didChangeDependencies() {
    super.didChangeDependencies();
    CandidateDetailScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;

    this._candidateFuture = electionRepo.getCandidateById(arguments.candidateId);
    this._isFavorite = arguments.isFavorite;
  }

  @override
  void initState() {
    super.initState();
  }

  Widget _buildContent() {
    print(_candidate.firstName);
    return Padding (
      padding: const EdgeInsets.all(8),
        child: Column(
          children: [ Card ( child: Padding (
            padding: const EdgeInsets.all(12),
           child: Column (
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [Column(
                    children: [
                      Container(
                        width: 75,
                        height: 75,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                              image: NetworkImage(ApiConfigHelper.getApiUrl() + APIConfig.ELECTION_CANDIDATES_API + "/" + _candidate.id.toString() + "/image"),
                              fit: BoxFit.fill
                          ),
                        ),
                      ),
                    ],
                ), Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Text(_candidate.firstName + " " + _candidate.lastName, style: TextStyle(fontSize: 16, color: Colors.black)),
                      Text(_candidate.course, style: TextStyle(fontSize: 14, color: Colors.grey)),
                      Text("Semester " + _candidate.term.toString(), style: TextStyle(fontSize: 14, color: Colors.grey)),
                      Text(""),
                      Text("\"" + _candidate.motto + "\"", style: TextStyle(fontSize: 18, color: Colors.grey)),

                  ],
                ),
                ],
              ),
              Divider(color: Colors.black54, thickness: 2, indent: 20, endIndent: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [Text(buildWahlzieleString())],
              )

            ],
          ),
          ),
        ),
    ],
    ),
    );
  }


  @override
  Widget build(BuildContext context) {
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
                          "Ups, es ist ein Fehler beim Laden der Kandidat:innen aufgetreten. Bitte versuche es später erneut.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  );
              } else {
                return LoadingIndicator(context).get();
              }
            },
          ),
        ),
      );
    }

  Widget _appBarView() => AppBar(
    title: Text("KANDIDAT:INNEN"),
    centerTitle: true,
    actions: <Widget>[
    ],
  );



  String buildWahlzieleString() {
    if (_candidate.goals.isEmpty) {
      return "Wahlziele: ";
    }
    return "Wahlziele: " + "\n\n\u2022" +  _candidate.goals.join("\n\u2022");
  }

  Future _asyncConfirmDialog(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false, // user must tap button for close dialog!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Favorit löschen?'),
          semanticLabel: 'Favorit löschen?',
          content: const Text('Kandidat:in aus Favoriten entfernen?'),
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
