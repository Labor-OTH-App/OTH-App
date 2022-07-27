/// Stores config data for the debug mode (development only)
class DebugConfig {

  /// Activates the Hochschulwahlen screen in flutter debug mode,
  /// even when there are no elections at the moment.
  /// Note: The Hochschulwahl button in the main menu is only displayed if the
  /// backend provides data for it
  static const bool _ACTIVATE_ELECTION_SCREEN = false;  // Change to (de)activate


  /// Returns true if app is not is release mode and election screen is activated in DebugConfig
  static bool activeElectionScreenInDebug(bool isReleaseMode) =>
      _ACTIVATE_ELECTION_SCREEN && !isReleaseMode;
}
