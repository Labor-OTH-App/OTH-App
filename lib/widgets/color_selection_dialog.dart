import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:oth_app/helpers/theme_helper.dart';
import 'package:oth_app/providers/config.dart';
import 'package:provider/provider.dart';

class ColorSelectionDialog extends StatefulWidget {
  const ColorSelectionDialog({
    Key key,
  }) : super(key: key);

  @override
  State<StatefulWidget> createState() => _ColorSelectionDialogState();
}

class _ColorSelectionDialogState extends State<ColorSelectionDialog> {
  Config _config;

  @override
  void initState() {
    super.initState();
    _config = Provider.of<Config>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(loc.color_change),
      content: SingleChildScrollView(
        child: BlockPicker(
          pickerColor: _config.themeData.appBarTheme.backgroundColor,
          onColorChanged: (color) async {
            final faculty = _config.getSelectedFaculty();
            final reversedMap =
                ThemeHelper.primaryColorsMap.map((k, v) => MapEntry(v, k));
            final colorString = reversedMap[color];

            await _config.storeConfigData(
              newFaculty: faculty,
              color: colorString,
            );

            // Reload themeData to change color
            setState(() {});

            // Dismiss BlockPicker dialog
            // ignore: use_build_context_synchronously
            Navigator.of(context).pop();
          },
          availableColors: ThemeHelper.primaryColorsMap.values.toList(),
        ),
      ),
    );
  }
}
