import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:oth_app/screens/info/acknowledgements_screen.dart';
import 'package:oth_app/screens/info/copyright_screen.dart';
import 'package:oth_app/screens/info/dsgvo_statement_screen.dart';
import 'package:oth_app/screens/info/feedback_screen.dart';
import 'package:oth_app/screens/info/help_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({Key key}) : super(key: key);

  static const routeName = '/info-screen';

  Widget _buildInfosEntry(
    String title,
    Color textColor,
    Color backgroundColor,
    Function onPressed,
  ) =>
      Semantics(
        label: title,
        child: Card(
          elevation: 4,
          child: MaterialButton(
            minWidth: double.infinity,
            height: 48,
            onPressed: onPressed,
            color: backgroundColor,
            textColor: textColor,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20),
            ),
          ),
        ),
      );

  /// Shows an iOS / Android system dialog where you can directly rate the app
  /// in the App Store / Google Play or redirects to the page if not available
  /// NOTE: - The dialog only appears in RELEASE MODE
  ///       - On Android the dialog only appears if the time limit has not been
  ///         exceeded
  ///         (See Quotas:
  ///         https://developer.android.com/guide/playcore/in-app-review )
  Future<void> showRatingDialogOrRedirect() async {
    final inAppReview = InAppReview.instance;

    if (await inAppReview.isAvailable()) {
      unawaited(inAppReview.requestReview());
    } else {
      unawaited(
        inAppReview.openStoreListing(
          appStoreId: '1524480890',
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final boxColor = Theme.of(context).primaryColor;
    final textColor = Theme.of(context).colorScheme.secondary;

    Future<String> getVersionNumber() async {
      final packageInfo = await PackageInfo.fromPlatform();
      return packageInfo.version;
    }

    return Scaffold(
      appBar: AppBar(title: Text(loc.info_title.toUpperCase())),
      body: Center(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          width: MediaQuery.of(context).size.width * 0.9,
          child: Column(
            children: <Widget>[
              const SizedBox(
                height: 10,
              ),
              _buildInfosEntry(
                loc.info_btn_imprint,
                textColor,
                boxColor,
                () async =>
                    Navigator.of(context).pushNamed(CopyrightScreen.routeName),
              ),
              const SizedBox(
                height: 10,
              ),
              _buildInfosEntry(
                loc.info_btn_privacy_policy,
                textColor,
                boxColor,
                () async => Navigator.of(context)
                    .pushNamed(DsgvoStatementScreen.routeName),
              ),
              const SizedBox(
                height: 10,
              ),
              _buildInfosEntry(
                loc.info_btn_acknowledgements,
                textColor,
                boxColor,
                () async => Navigator.of(context)
                    .pushNamed(AcknowledgementsScreen.routeName),
              ),
              _buildInfosEntry(
                loc.info_btn_help,
                textColor,
                boxColor,
                () async =>
                    Navigator.of(context).pushNamed(HelpScreen.routeName),
              ),
              const Divider(
                color: Colors.black54,
                thickness: 4,
                indent: 20,
                endIndent: 20,
              ),
              _buildInfosEntry(
                loc.info_btn_rate_app,
                textColor,
                boxColor,
                showRatingDialogOrRedirect,
              ),
              _buildInfosEntry(
                loc.info_btn_feedback,
                textColor,
                boxColor,
                () async =>
                    Navigator.of(context).pushNamed(FeedbackScreen.routeName),
              ),
              FutureBuilder(
                // Future has to be used for the FutureBuilder
                // ignore: discarded_futures
                future: getVersionNumber(),
                builder: (context, snapshot) => Expanded(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: MaterialButton(
                      onPressed: () {},
                      child: Text(
                        snapshot.hasData
                            ? '${loc.info_app_version} ${snapshot.data}'
                            : loc.info_app_version_loading,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.black38,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
