import 'package:flutter/foundation.dart';

abstract final class AppLogger {
  static void error(Object? error, [StackTrace? stackTrace]) {
    final log = StringBuffer(
      '${DateTime.now().toIso8601String()} [ERROR] $error',
    );
    if (stackTrace != null) {
      log.write('\n$stackTrace');
    }
    debugPrint(log.toString());
  }
}
