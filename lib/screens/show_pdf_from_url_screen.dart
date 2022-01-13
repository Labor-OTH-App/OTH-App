import 'dart:io' show Platform;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:oth_app/models/pdf_screen_arguments.dart';

class ShowPdfFromUrlScreen extends StatelessWidget {
  static const routeName = "/show_pdf_from_url_screen";

  const ShowPdfFromUrlScreen({Key key}) : super(key: key);

  Widget _buildPdfContent(
      BuildContext context, String pdfUrl, String errorMessage) {
    return FutureBuilder(
      future: PDFDocument.fromURL(pdfUrl),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError && snapshot.hasData) {
            return PDFViewer(document: snapshot.data);
          } else {
            return Center(
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.75,
                child: Text(
                  errorMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
            );
          }
        } else {
          if (Platform.isAndroid) {
            return Center(
                child: CircularProgressIndicator(
                    backgroundColor: Theme.of(context).primaryColor));
          } else {
            return const Center(child: CupertinoActivityIndicator());
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    PdfScreenArguments arguments = ModalRoute.of(context).settings.arguments;

    return Scaffold(
      appBar: AppBar(
        title: Text(arguments.title),
      ),
      body: _buildPdfContent(context, arguments.pdfUrl, arguments.errorMessage),
    );
  }
}
