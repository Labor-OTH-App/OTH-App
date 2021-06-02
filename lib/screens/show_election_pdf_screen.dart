import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:esys_flutter_share/esys_flutter_share.dart';
import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:oth_app/models/pdf_data_screen_arguments.dart';
import 'package:flutter/cupertino.dart';
import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:oth_app/models/pdf_screen_arguments.dart';

class ShowElectionPdfScreen extends StatelessWidget {
  static const routeName = "/show_election_pdf_screen";

  /*
  Widget _buildPdfContent(BuildContext context, String pdfUrl, String errorMessage) {
    return FutureBuilder(
      future: PDFDocument.fromURL("assets/Infografik_Wahlzeitung.pdf"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError && snapshot.hasData) {
            return PDFViewer(document: PDFDocument.fromAsset("assets/Infografik_Wahlzeitung.pdf"));
          }
          else {
            return Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.75,
                child: Text(errorMessage, textAlign: TextAlign.center, style: TextStyle(fontSize: 20),),
              ),
            );
          }
        }
        else {
          if (Platform.isAndroid)
            return Center(child: CircularProgressIndicator(backgroundColor: Theme.of(context).primaryColor));
          else
            return Center(child: CupertinoActivityIndicator());
        }
      },
    );
  }
  */
  final pdfController = PdfController(
    document: PdfDocument.openAsset('assets/Infografik_Wahlzeitung.pdf'),
  );

  @override
  Widget build(BuildContext context) {
    //PdfScreenArguments arguments = ModalRoute.of(context).settings.arguments;

    return Scaffold(
      appBar: AppBar(
        title: Text("ORG. STUD. MITBESTIMMUNG"),
      ),
      body: PdfView(
        controller: pdfController,
      )
    );
  }
}