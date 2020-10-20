import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share/share.dart';


class ShowPdfFromDataScreen extends StatelessWidget {
  static const routeName = "/show_pdf_from_data_screen";

  void _sharePdf(PDFDocument pdfDocument) async {
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detail PDF"),
        actions: [
          IconButton(
            icon: Icon(Icons.share),
            onPressed: () {},
          ),
        ],
      ),
      body: PDFViewer(document: ModalRoute.of(context).settings.arguments)
    );
  }
}
