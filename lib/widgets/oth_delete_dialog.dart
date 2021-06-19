import 'package:flutter/material.dart';

class OthDeleteDialog extends StatelessWidget {
  final String title;
  final String contentText;
  final VoidCallback onCancel;
  final VoidCallback onDelete;

  OthDeleteDialog({this.title, this.contentText, this.onCancel, this.onDelete});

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
          onPressed: onCancel != null
              ? onCancel
              : () {
                  Navigator.of(context).pop();
                },
        ),
        TextButton(
          child: Text(
            'Löschen',
            style: TextStyle(color: Colors.red),
          ),
          onPressed: onDelete,
        )
      ],
    );
  }
}
