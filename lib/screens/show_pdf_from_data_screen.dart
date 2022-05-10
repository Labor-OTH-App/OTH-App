import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:flutter/material.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/pdf_data_screen_arguments.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class ShowPdfFromDataScreen extends StatelessWidget {
  static const routeName = "/show_pdf_from_data_screen";

  const ShowPdfFromDataScreen({Key key}) : super(key: key);

  void _sharePdf(BuildContext context, PDFDocument pdfDocument) async {
    try {
      await Share.shareFiles([pdfDocument.filePath], text: "Job Details");
    } catch (error, stacktrace) {
      AppLogger.e("Error while sharing pdf.", error, stacktrace);

      // Display Error SnackBar
      const errorSnackBar = SnackBar(
        content: Text('Ups! Beim Teilen ist ein Fehler aufgetreten'),
      );
      ScaffoldMessenger.of(context).showSnackBar(errorSnackBar);
    }
  }

  @override
  Widget build(BuildContext context) {
    PdfDataScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Job PDF"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _sharePdf(context, arguments.pdf),
          )
        ],
      ),
      body: SfPdfViewer.network(
        arguments.pdfUrl,
        key: GlobalKey(),
      ),
    );
  }
}
