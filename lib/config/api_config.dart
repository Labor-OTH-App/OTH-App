class APIConfig {
  ///
  /// Base API Url and Version Path
  ///
  static const ApiMode apiMode = ApiMode.stg;

  static const String prodApiUrl =
      'https://im-vm-103-production.hs-regensburg.de';
  static const String stgApiUrl = 'https://im-vm-103-staging.hs-regensburg.de';

  static const String apiVersionPath = '/v1';

  ///
  /// Paths for university endpoint
  ///
  static const String universityPath = '/university/info';
  static const String roomsPath = '/university/room';

  ///
  /// Paths for faculty endpoint
  ///
  static const String facultyPath = '/faculty';
  static const String lecturesPath = '/lectures';
  static const String professorsPath = '/lecturers';
  static const String semestersPath = '/semesters';

  ///
  /// Paths for roomfinder endpoint
  ///
  static const String roomfinderPath = '/freerooms';
  static const String nearestRoomfinderPath = '/nearestfreerooms';

  ///
  /// Paths for event calendar endpoint
  ///
  static const String calendarCategory = '/eventcalendar/category';
  static const String calendarEvent = '/eventcalendar/event';
  static const String calendarOrganizer = '/eventcalendar/organizer';

  ///
  /// Paths for job market endpoint
  ///
  static const String jobMarketInfo = '/jobmarket';
  static const String jobMarketListJobs = '/jobmarket/job';
  static const String jobMarketNewJobs = '/jobmarket/new';

  ///
  /// Paths for feedback endpoint
  ///
  static const String feedbackPath = '/feedback';

  ///
  /// URL for canteen plan
  ///
  static const String openMensaApi = 'https://openmensa.org/api/v2/canteens';
  static const String openMensaMealPlansApi =
      'https://www.stwno.de/infomax/daten-extern/html/speiseplan-render.php';

  ///
  /// URL for bus connection plan
  ///
  static const String busConnectionApi =
      'https://www.bayern-fahrplan.de/xhr_departures_monitor?limit=50&zope_command=dm_next&nameInfo_dm=';
  static const String busConnectionLineApi =
      'https://www.bayern-fahrplan.de/xhr_stopseq_leg?';

  ///
  /// URL for election
  ///
  static const String electionInfoApi = '/election';
  static const String electionCandidatesApi = '/candidates';

  // Election SoSe 2022 (Change for upcoming elections)
  static const String electionGeneralInfoUrl =
      'https://www.oth-regensburg.de/die-oth/organisation/hochschulwahl';
  static const String electionOrganisationInfoUrl =
      'https://stuv.othr.de/wp-content/uploads/2021/09/Organigramm-StuV.pdf';

  ///
  /// URL for UR Walking
  ///
  static const String urWalkingUrl =
      'https://urwalking.uni-regensburg.de/navi/';

  ///
  /// URL for useful links
  ///
  static const String usefulLinksContainerPath = '/usefulLinks';
}

enum ApiMode {
  prod,
  stg,
}
