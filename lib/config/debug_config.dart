/// Stores config data for the debug mode (development only)
library debug_config;

/// Activates the Hochschulwahlen screen in flutter debug mode,
/// even when there are no elections at the moment.
/// Note: The Hochschulwahl button in the main menu is only displayed if the
/// backend provides data for it
const bool _activateElectionScreen = false; // Change to (de)activate

/// Returns true if app is not is release mode and election screen is activated
///  in DebugConfig
bool activeElectionScreenInDebug({bool isReleaseMode}) =>
    _activateElectionScreen && !isReleaseMode;
