import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:io' show Platform;


class JobItemDetailPdfScreen extends StatelessWidget {
  static const routeName = "/job_item_detail_pdf_screen";

  Widget _buildPdfContent(BuildContext context) {
    String pdfUrl = ModalRoute.of(context).settings.arguments;

    return FutureBuilder(
      future: PDFDocument.fromURL(pdfUrl),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (!snapshot.hasError && snapshot.hasData) {
            return PDFViewer(document: snapshot.data);
          }
          else {
            return Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.75,
                child: Text("Ups, das PDF konnte nicht geladen werden. Unter Umständen hat der Ersteller des Jobs kein PDF hinterlegt.", textAlign: TextAlign.center, style: TextStyle(fontSize: 20),),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Details"),
      ),
      body: _buildPdfContent(context),
    );
  }
}
