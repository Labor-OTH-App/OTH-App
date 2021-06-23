import 'package:intl/intl.dart';

class ElectionInfo {
  final DateFormat _formatter = DateFormat("yyyy-MM-dd");

  DateTime electionStart;
  DateTime electionEnd;
  DateTime startShowElectionInfo;
  DateTime endShowElectionInfo;

  String howToVoteShort;
  String howToVoteLong;

  String whatToVoteSenat;
  String whatToVoteKonvent;
  String whatToVoteFaculty;

  ElectionInfo(
      this.electionStart,
      this.electionEnd,
      this.startShowElectionInfo,
      this.endShowElectionInfo,
      this.howToVoteShort,
      this.howToVoteLong,
      this.whatToVoteSenat,
      this.whatToVoteKonvent,
      this.whatToVoteFaculty);

  ElectionInfo.fromJson(Map<String, dynamic> data) {
    this.electionStart = DateTime.parse(data["electionStart"]);
    this.electionEnd = DateTime.parse(data["electionEnd"]);
    this.startShowElectionInfo = DateTime.parse(data["startShowElectionInfo"]);
    this.endShowElectionInfo = DateTime.parse(data["endShowElectionInfo"]);
    this.howToVoteShort = data["howToVoteShort"];
    this.howToVoteLong = data["howToVoteLong"];
    this.whatToVoteSenat = data["whatToVoteSenat"];
    this.whatToVoteKonvent = data["whatToVoteKonvent"];
    this.whatToVoteFaculty = data["whatToVoteFaculty"];
  }

  Map<String, dynamic> toMap() => {
        "electionStart": _formatter.format(electionStart),
        "electionEnd": _formatter.format(electionEnd),
        "startShowElectionInfo": _formatter.format(startShowElectionInfo),
        "endShowElectionInfo": _formatter.format(endShowElectionInfo),
        "howToVoteShort": howToVoteShort,
        "howToVoteLong": howToVoteLong,
        "whatToVoteSenat": whatToVoteSenat,
        "whatToVoteKonvent": whatToVoteKonvent,
        "whatToVoteFaculty": whatToVoteFaculty
      };
}
