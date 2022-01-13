import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/api_config_helper.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/models/election/candidate_detail_screen_arguments.dart';
import 'package:oth_app/repositories/election_repository.dart';
import 'package:oth_app/widgets/loading_indicator.dart';

class CandidateDetailScreen extends StatefulWidget {
  static const routeName = "/candidate_detail_screen";

  const CandidateDetailScreen({Key key}): super(key: key);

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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    CandidateDetailScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;

    _candidateFuture =
        electionRepo.getCandidateById(arguments.candidateId);
    _isFavorite = arguments.isFavorite;
  }

  @override
  void initState() {
    super.initState();
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: <Widget>[
          Card(
            child: Padding(
                padding: const EdgeInsets.only(
                    left: 8.0, bottom: 10.0, right: 4.0, top: 4.0),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 80,
                            height: 80,
                            margin: const EdgeInsets.fromLTRB(8.0, 13.0, 4.0, 2.0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                  image: NetworkImage(
                                      ApiConfigHelper.getApiUrl() +
                                          APIConfig.ELECTION_CANDIDATES_API +
                                          "/" +
                                          _candidate.id.toString() +
                                          "/image"),
                                  fit: BoxFit.fill),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  _candidate.firstName +
                                      " " +
                                      _candidate.lastName,
                                  style: const TextStyle(
                                      fontSize: 16, color: Colors.black)),
                              Text(_candidate.course,
                                  style: const TextStyle(
                                      fontSize: 15, color: Colors.black54)),
                              Text("Semester " + _candidate.term.toString(),
                                  style: const TextStyle(
                                      fontSize: 15, color: Colors.black54)),
                              const Text(""),
                              Text(
                                  (_candidate.motto != null &&
                                          _candidate.motto != "")
                                      ? "\"" + _candidate.motto + "\""
                                      : "",
                                  style: const TextStyle(
                                      fontSize: 17, color: Colors.black54)),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(_isFavorite
                            ? Icons.bookmark
                            : Icons.bookmark_border),
                        iconSize: 30,
                        tooltip: _isFavorite
                            ? "Von Favoriten entfernen"
                            : "Zu Favoriten hinzufügen",
                        onPressed: () async {
                          setState(() {
                            _isFavorite = !_isFavorite;
                            BlocProvider.of<CandidateBloc>(context)
                                .add(UpdateFavoriteStatus(_candidate));
                          });
                        },
                      ),
                    ],
                  ),
                  const Divider(
                      color: Colors.grey,
                      thickness: 2,
                      indent: 5,
                      endIndent: 10),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(""),
                        const Text("  Wahlziele: \n",
                            style:
                                TextStyle(fontSize: 15, color: Colors.black)),
                        ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _candidate.goals != null
                                ? _candidate.goals.length
                                : 0,
                            itemBuilder: (BuildContext context, int index) =>
                                Padding(
                                  padding: const EdgeInsets.only(left: 16),
                                  child: Text(
                                      "\u2022 " +
                                          _candidate.goals[index].toString(),
                                      style: const TextStyle(
                                          fontSize: 15, color: Colors.black)),
                                )),
                      ])
                ])),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBarView(),
      body: SingleChildScrollView(
        physics: const ScrollPhysics(),
        child: FutureBuilder(
          future: _candidateFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (!snapshot.hasError && snapshot.hasData) {
                _candidate = snapshot.data;
                return _buildContent();
              } else {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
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
              }
            } else {
              return LoadingIndicator(context).get();
            }
          },
        ),
      ),
    );
  }

  Widget _appBarView() => AppBar(
        title: const Text("KANDIDAT:INNEN"),
        centerTitle: true,
        actions: const <Widget>[],
      );
}
