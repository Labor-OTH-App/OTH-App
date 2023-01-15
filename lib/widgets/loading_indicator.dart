import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class LoadingIndicator {
  final BuildContext context;
  bool _hasPopped = false;

  LoadingIndicator(this.context);

  void showV2() {
    _hasPopped = false;
    unawaited(
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => WillPopScope(
          onWillPop: _setHasPopped,
          child: Center(
            child: get(),
          ),
        ),
      ),
    );
  }

  Future<bool> _setHasPopped() async {
    _hasPopped = true;
    return true;
  }

  void hide() {
    if (!_hasPopped) {
      Navigator.pop(context);
    }
  }

  Future<void> show(BuildContext context) async => showDialog(
        context: context,
        barrierDismissible: true,
        builder: (c) => Center(
          child: get(),
        ),
      );

  Widget get() {
    final bool isAndroid = Platform.isAndroid;
    return isAndroid
        ? CircularProgressIndicator(
            backgroundColor: Theme.of(context).primaryColor,
          )
        : const CupertinoActivityIndicator();
  }
}
