import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/config/api_config.dart';
import 'package:oth_app/models/urwalking_screen_arguments.dart';

String buildUrWalkingUrl(
  AppLocalizations loc,
  UrWalkingScreenArguments arguments,
) {
  final buffer = StringBuffer('${APIConfig.urWalkingUrl}?');

  if (arguments.start.isNotEmpty) {
    buffer.write('start=${arguments.start}&');

    if (arguments.startLabel.isNotEmpty) {
      buffer.write('startlabel=${arguments.startLabel}&');
    }
  }
  if (arguments.dest.isNotEmpty) {
    buffer.write('dest=${arguments.dest}&');

    if (arguments.destLabel.isNotEmpty) {
      buffer.write('destlabel=${arguments.destLabel}&');
    }
  }

  buffer.write('v=ur&lang=${loc.localeName}');
  return buffer.toString();
}
