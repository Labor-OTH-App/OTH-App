import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/config/api_config.dart';

String buildUrWalkingUrl(
  AppLocalizations loc, {
  String start,
  String startLabel,
  String dest,
  String destLabel,
}) {
  final buffer = StringBuffer('${APIConfig.urWalkingUrl}?');

  if (start != null && start.isNotEmpty) {
    buffer.write('start=$start&');

    if (startLabel != null && startLabel.isNotEmpty) {
      buffer.write('startlabel=$startLabel&');
    }
  }
  if (dest != null && dest.isNotEmpty) {
    buffer.write('dest=$dest&');

    if (destLabel != null && destLabel.isNotEmpty) {
      buffer.write('destlabel=$destLabel&');
    }
  }

  buffer.write('v=ur&lang=${loc.localeName}');
  return buffer.toString();
}
