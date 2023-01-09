import 'package:flutter/material.dart';

class PdfScreenArguments {

  PdfScreenArguments(
      {@required this.title,
      @required this.pdfUrl,
      @required this.errorMessage});
  final String title;
  final String pdfUrl;
  final String errorMessage;
}
