import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:esys_flutter_share/esys_flutter_share.dart';
import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:oth_app/models/pdf_data_screen_arguments.dart';

class ShowPdfFromDataScreen extends StatelessWidget {
  static const routeName = "/show_pdf_from_data_screen";

  const ShowPdfFromDataScreen({Key key}) : super(key: key);

  void _sharePdf(String pdfUrl) async {
    var url = Uri.parse(pdfUrl);
    var request = await HttpClient().getUrl(url);
    var response = await request.close();
    Uint8List bytes = await consolidateHttpClientResponseBytes(response);
    await Share.file(
        'Job Details', 'job_details.pdf', bytes, 'application/pdf');
  }

  @override
  Widget build(BuildContext context) {
    PdfDataScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Detail PDF"),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _sharePdf(arguments.pdfUrl),
          )
        ],
      ),
      body: PDFViewer(document: arguments.pdf),
    );
  }
}
