import 'package:intl/intl.dart';

class ElectionInfo {
  // format that is used by the backend
  final DateFormat _formatter = DateFormat("yyyy-MM-dd");
  DateTime electionStart;
  DateTime electionEnd;
  DateTime startShowElectionInfo;
  DateTime endShowElectionInfo;
  String howToVoteShort;
  String howToVoteLong;
  String whatToVoteSenate;
  String whatToVoteConvent;
  String whatToVoteFaculty;

  // required attributes are the same as in the api model ElectionInfo
  ElectionInfo(this.electionStart, this.electionEnd, this.startShowElectionInfo,
      this.endShowElectionInfo,
      [this.howToVoteShort,
      this.howToVoteLong,
      this.whatToVoteSenate,
      this.whatToVoteConvent,
      this.whatToVoteFaculty]);

  ElectionInfo.fromJson(Map<String, dynamic> data) {
    this.electionStart = DateTime.parse(data["electionStart"]);
    this.electionEnd = DateTime.parse(data["electionEnd"]);
    this.startShowElectionInfo = DateTime.parse(data["startShowElectionInfo"]);
    this.endShowElectionInfo = DateTime.parse(data["endShowElectionInfo"]);
    this.howToVoteShort = data["howToVoteShort"];
    this.howToVoteLong = data["howToVoteLong"];
    this.whatToVoteSenate = data["whatToVoteSenat"];
    this.whatToVoteConvent = data["whatToVoteKonvent"];
    this.whatToVoteFaculty = data["whatToVoteFaculty"];
  }

  Map<String, dynamic> toMap() => {
        "electionStart": _formatter.format(electionStart),
        "electionEnd": _formatter.format(electionEnd),
        "startShowElectionInfo": _formatter.format(startShowElectionInfo),
        "endShowElectionInfo": _formatter.format(endShowElectionInfo),
        "howToVoteShort": howToVoteShort,
        "howToVoteLong": howToVoteLong,
        "whatToVoteSenat": whatToVoteSenate,
        "whatToVoteKonvent": whatToVoteConvent,
        "whatToVoteFaculty": whatToVoteFaculty
      };
}
