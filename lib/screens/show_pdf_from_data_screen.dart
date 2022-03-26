import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:oth_app/models/pdf_data_screen_arguments.dart';
import 'package:oth_app/services/base_service.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ShowPdfFromDataScreen extends StatelessWidget {
  static const routeName = "/show_pdf_from_data_screen";

  const ShowPdfFromDataScreen({Key key}) : super(key: key);

  // TODO migrate to share_plus library
  void _sharePdf(String pdfUrl) async {
    // Download PFD to temporary directory
    // String fileName = "job_details.pdf";
    // Directory tempDir = await getTemporaryDirectory();
    // String tempFilePath = "${tempDir.path}/$fileName";
    // Dio().download(pdfUrl, tempFilePath, onReceiveProgress: (rec, total) {
    //   // TODO add progress indicator
    // });
    //
    // try {
    //   await Share.shareFiles([tempFilePath], text: "Job Details");
    // } catch (ex) {
    //   print(ex.toString());
    // }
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
