import 'package:advance_pdf_viewer/advance_pdf_viewer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:oth_app/logger/logger.dart';
import 'package:oth_app/models/pdf_data_screen_arguments.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfFromDataScreen extends StatelessWidget {
  static const routeName = '/show_pdf_from_data_screen';

  const PdfFromDataScreen({Key key}) : super(key: key);

  Future<void> _sharePdf(
    BuildContext context,
    PDFDocument pdfDocument,
    AppLocalizations loc,
  ) async {
    try {
      await Share.shareXFiles(
        [XFile(pdfDocument.filePath)],
        subject: 'Job Details',
      );
    } on Exception catch (error, stacktrace) {
      AppLogger.e('Error while sharing pdf.', error, stacktrace);

      // Display Error SnackBar
      final SnackBar errorSnackBar = SnackBar(
        content: Text(loc.pdf_from_data_error),
      );
      ScaffoldMessenger.of(context).showSnackBar(errorSnackBar);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations loc = AppLocalizations.of(context);
    final PdfDataScreenArguments arguments =
        ModalRoute.of(context).settings.arguments;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(loc.pdf_from_data_title),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () async {
              await _sharePdf(context, arguments.pdf, loc);
            },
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
