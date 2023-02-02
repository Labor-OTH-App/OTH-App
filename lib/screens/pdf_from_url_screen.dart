import 'package:flutter/material.dart';
import 'package:oth_app/models/pdf_screen_arguments.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfFromUrlScreen extends StatelessWidget {
  const PdfFromUrlScreen({Key key}) : super(key: key);

  static const routeName = '/show_pdf_from_url_screen';

  @override
  Widget build(BuildContext context) {
    final PdfScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;

    return Scaffold(
      appBar: AppBar(
        title: Text(arguments.title),
      ),
      body: SfPdfViewer.network(arguments.pdfUrl, key: GlobalKey()),
    );
  }
}
