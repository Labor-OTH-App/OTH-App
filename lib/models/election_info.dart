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
    this.electionStart = data["electionStart"];
    this.electionEnd = data["electionEnd"];
    this.startShowElectionInfo = data["startShowElectionInfo"];
    this.endShowElectionInfo = data["endShowElectionInfo"];
    this.howToVoteShort = data["howToVoteShort"];
    this.howToVoteLong = data["howToVoteLong"];
    this.whatToVoteSenat = data["whatToVoteSenat"];
    this.whatToVoteKonvent = data["whatToVoteKonvent"];
    this.whatToVoteFaculty = data["whatToVoteFaculty"];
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
