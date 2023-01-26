class APIConfig {
  ///
  /// Base API Url and Version Path
  ///
  static const ApiMode API_MODE = ApiMode.Stg;

  static const String PROD_API_URL =
      "https://im-vm-103-production.hs-regensburg.de";
  static const String STG_API_URL =
      "https://im-vm-103-staging.hs-regensburg.de";

  static const String API_VERSION_PATH = "/v1";

  ///
  /// Paths for university endpoint
  ///
  static const String UNIVERSITY_PATH = "/university/info";
  static const String ROOMS_PATH = "/university/room";

  ///
  /// Paths for faculty endpoint
  ///
  static const String FACULTY_PATH = "/faculty";
  static const String LECTURES_PATH = "/lectures";

  ///
  /// Paths for roomfinder endpoint
  ///
  static const String ROOMFINDER_PATH = "/freerooms";
  static const String NEAREST_ROOMFINDER_PATH = "/nearestfreerooms";

  ///
  /// Paths for event calendar endpoint
  ///
  static const String CALENDAR_CATEGORY = "/eventcalendar/category";
  static const String CALENDAR_EVENT = "/eventcalendar/event";
  static const String CALENDAR_ORGANIZER = "/eventcalendar/organizer";

  ///
  /// Paths for job market endpoint
  ///
  static const String JOB_MARKET_INFO = "/jobmarket";
  static const String JOB_MARKET_LIST_JOBS = "/jobmarket/job";
  static const String JOB_MARKET_NEW_JOBS = "/jobmarket/new";

  ///
  /// Paths for feedback endpoint
  ///
  static const String FEEDBACK_PATH = "/feedback";

  ///
  /// URL for canteen plan
  ///
  static const String OPEN_MENSA_API = "https://openmensa.org/api/v2/canteens";
  static const String OPEN_MENSA_MEAL_PLANS_API =
      "https://www.stwno.de/infomax/daten-extern/html/speiseplan-render.php";

  ///
  /// URL for bus connection plan
  ///
  static const String BUS_CONNECTION_API =
      "https://www.bayern-fahrplan.de/xhr_departures_monitor?limit=50&zope_command=dm_next&nameInfo_dm=";
  static const String BUS_CONNECTION_LINE_API =
      "https://www.bayern-fahrplan.de/xhr_stopseq_leg?";

  ///
  /// URL for election
  ///
  static const String ELECTION_INFO_API = "/election";
  static const String ELECTION_CANDIDATES_API = "/candidates";
  // Election SoSe 2022 (Change for upcoming elections)
  static const String ELECTION_GENERAL_INFO_URL =
      "https://www.oth-regensburg.de/de/hochschule/organisation/hochschulwahl-2022.html";
  static const String ELECTION_ORGANISATION_INFO_URL =
      "https://www.oth-regensburg.de/fileadmin/media/studium/campus-leben/studierendenvertretung/Hochschulwahl/infografik_studentische_mitbestimmung_neu.pdf";

  ///
  /// URL for UR Walking
  ///
  static const String UR_WALKING_URL =
      "https://urwalking.ur.de/navi/?dest=%5B156,6,Zentralbibliothek%5D&destlabel=Auskunft-Information&v=ur";
}

enum ApiMode {
  Prod,
  Stg,
}
