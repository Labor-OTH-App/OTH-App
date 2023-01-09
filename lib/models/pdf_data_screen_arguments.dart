import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:flutter/material.dart';

class PdfDataScreenArguments {
  final PDFDocument pdf;
  final String pdfUrl;

  PdfDataScreenArguments({@required this.pdf, @required this.pdfUrl});
}
