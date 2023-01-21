import 'package:logger/logger.dart';

class AppLogger {
  static final _logger = Logger(
    printer: PrettyPrinter(
      lineLength: 90,
      colors: false,
      printTime: true,
    ),
  );

  static void v(String message, [Exception error, StackTrace stackTrace]) {
    _logger.v(message, error, stackTrace);
  }

  static void d(String message, [Exception error, StackTrace stackTrace]) {
    _logger.d(message, error, stackTrace);
  }

  static void i(String message, [Exception error, StackTrace stackTrace]) {
    _logger.i(message, error, stackTrace);
  }

  static void w(String message, [Exception error, StackTrace stackTrace]) {
    _logger.w(message, error, stackTrace);
  }

  static void e(String message, [Exception error, StackTrace stackTrace]) {
    _logger.e(message, error, stackTrace);
  }

  AppLogger._();
}
