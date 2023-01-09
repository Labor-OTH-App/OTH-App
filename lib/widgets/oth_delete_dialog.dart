import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class OthDeleteDialog extends StatelessWidget {
  final String title;
  final String contentText;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  const OthDeleteDialog(
      {Key key, this.title, this.contentText, this.onCancel, this.onDelete})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      title: Text(title),
      content: Text(contentText),
      actions: [
        TextButton(
          onPressed: onCancel ??
              () {
                Navigator.of(context).pop();
              },
          child: Text(
            loc.dialog_oth_delete_cancel,
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
        ),
        TextButton(
          onPressed: onDelete,
          child: Text(
            loc.dialog_oth_delete_delete,
            style: const TextStyle(color: Colors.red),
          ),
        )
      ],
    );
  }
}
