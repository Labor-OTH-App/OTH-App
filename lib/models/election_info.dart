class ElectionInfo {
  String electionStart;
  String electionEnd;
  String startShowElectionInfo;
  String endShowElectionInfo;
  String howToVoteShort;
  String howToVoteLong;
  String whatToVoteSenat;
  String whatToVoteKonvent;
  String whatToVoteFaculty;

  ElectionInfo(
      {this.electionStart,
      this.electionEnd,
      this.startShowElectionInfo,
      this.endShowElectionInfo,
      this.howToVoteShort,
      this.howToVoteLong,
      this.whatToVoteSenat,
      this.whatToVoteKonvent,
      this.whatToVoteFaculty});

  ElectionInfo.fromJson(Map<String, dynamic> data) {
    electionStart = data["electionStart"];
    electionEnd = data["electionEnd"];
    startShowElectionInfo = data["startShowElectionInfo"];
    endShowElectionInfo = data["endShowElectionInfo"];
    howToVoteShort = data["howToVoteShort"];
    howToVoteLong = data["howToVoteLong"];
    whatToVoteSenat = data["whatToVoteSenat"];
    whatToVoteKonvent = data["whatToVoteKonvent"];
    whatToVoteFaculty = data["whatToVoteFaculty"];
  }

  Map<String, dynamic> toMap() => {
        "electionStart": electionStart,
        "electionEnd": electionEnd,
        "startShowElectionInfo": startShowElectionInfo,
        "endShowElectionInfo": endShowElectionInfo,
        "howToVoteShort": howToVoteShort,
        "howToVoteLong": howToVoteLong,
        "whatToVoteSenat": whatToVoteSenat,
        "whatToVoteKonvent": whatToVoteKonvent,
        "whatToVoteFaculty": whatToVoteFaculty
      };
}
