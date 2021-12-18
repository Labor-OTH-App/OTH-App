import 'package:flutter/material.dart';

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
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
      title: Text(title),
      content: Text(contentText),
      actions: [
        TextButton(
          child: Text(
            'Abbrechen',
            style: TextStyle(color: Theme.of(context).primaryColor),
          ),
          onPressed: onCancel ?? () {
                  Navigator.of(context).pop();
                },
        ),
        TextButton(
          child: const Text(
            'Löschen',
            style: TextStyle(color: Colors.red),
          ),
          onPressed: onDelete,
        )
      ],
    );
  }
}
