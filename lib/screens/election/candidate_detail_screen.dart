import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oth_app/blocs/election/candidate_bloc.dart';
import 'package:oth_app/blocs/election/candidate_event.dart';
import 'package:oth_app/blocs/election/candidate_state.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/helpers/api_config_helper.dart';
import 'package:oth_app/models/election/candidate.dart';
import 'package:oth_app/models/election/candidate_detail_screen_arguments.dart';
import 'package:oth_app/repositories/election_repository.dart';

class CandidateDetailScreen extends StatefulWidget {
  static const routeName = "/candidate_detail_screen";

  const CandidateDetailScreen({Key key}) : super(key: key);

  @override
  _CandidateDetailScreenState createState() => _CandidateDetailScreenState();
}

class _CandidateDetailScreenState extends State<CandidateDetailScreen> {
  _CandidateDetailScreenState();

  final electionRepo = ElectionRepository.instance;
  Candidate candidate;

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
            });
          }
        },
        builder: (BuildContext context, CandidateState state) => Scaffold(
              appBar: _appBarView(),
              body: state is CandidateLoaded
                  ? _buildContent()
                  : _buildErrorContent(),
            )
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args = ModalRoute.of(context).settings.arguments
        as CandidateDetailScreenArguments;
    candidate = args.candidate;
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      physics: const ScrollPhysics(),
      child: Padding(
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
                              margin: const EdgeInsets.fromLTRB(
                                  8.0, 13.0, 4.0, 2.0),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                    image: NetworkImage(
                                        ApiConfigHelper.getApiUrl() +
                                            APIConfig.ELECTION_CANDIDATES_API +
                                            "/" +
                                            candidate.id.toString() +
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
                                    candidate.firstName +
                                        " " +
                                        candidate.lastName,
                                    style: const TextStyle(
                                        fontSize: 16, color: Colors.black)),
                                Text(candidate.course,
                                    style: const TextStyle(
                                        fontSize: 15, color: Colors.black54)),
                                Text("Semester " + candidate.term.toString(),
                                    style: const TextStyle(
                                        fontSize: 15, color: Colors.black54)),
                                const Text(""),
                                Text(
                                    (candidate.motto != null &&
                                            candidate.motto != "")
                                        ? "\"" + candidate.motto + "\""
                                        : "",
                                    style: const TextStyle(
                                        fontSize: 17, color: Colors.black54)),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(candidate.isFavorite
                              ? Icons.bookmark
                              : Icons.bookmark_border),
                          iconSize: 30,
                          tooltip: candidate.isFavorite
                              ? "Von Favoriten entfernen"
                              : "Zu Favoriten hinzufügen",
                          onPressed: () async {
                            BlocProvider.of<CandidateBloc>(context)
                                .add(UpdateFavoriteStatus(candidate));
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
                              itemCount: candidate.goals != null
                                  ? candidate.goals.length
                                  : 0,
                              itemBuilder: (BuildContext context, int index) =>
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16),
                                    child: Text(
                                        "\u2022 " +
                                            candidate.goals[index].toString(),
                                        style: const TextStyle(
                                            fontSize: 15, color: Colors.black)),
                                  )),
                        ])
                  ])),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorContent() {
    return const Center(child: Text("Error while displaying candidate"));
  }

  Widget _appBarView() => AppBar(
        title: const Text("KANDIDAT:INNEN"),
        centerTitle: true,
        actions: const <Widget>[],
      );
}
