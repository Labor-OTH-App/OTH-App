import 'package:flutter/material.dart';

class PdfScreenArguments {
  final String title;
  final String pdfUrl;
  final String errorMessage;

  PdfScreenArguments(
      {@required this.title,
      @required this.pdfUrl,
      @required this.errorMessage});
}
