import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/theme_helper.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';

class ColorSelectionDialog extends StatelessWidget {
  const ColorSelectionDialog({
    Key key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final config = Provider.of<Config>(context, listen: false);
    return AlertDialog(
      title: Text(loc.color_change),
      content: SingleChildScrollView(
        child: BlockPicker(
          pickerColor: config.themeData.appBarTheme.backgroundColor,
          onColorChanged: (color) async {
            final reversedMap =
                ThemeHelper.primaryColorsMap.map((k, v) => MapEntry(v, k));
            final colorString = reversedMap[color];

            await config.storeColorConfigData(
              colorString,
            );
            // ignore: use_build_context_synchronously
            Navigator.of(context).pop();
          },
          availableColors: ThemeHelper.primaryColorsMap.values.toList(),
        ),
      ),
    );
  }
}
