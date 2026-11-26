import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import '../config/env_config.dart';

/// App-wide logger. Prefer this over raw `print` / `debugPrint`.
class LoggerService {
  LoggerService({Logger? logger})
      : _logger = logger ??
            Logger(
              level: EnvConfig.enableLogging ? Level.debug : Level.off,
              printer: PrettyPrinter(
                methodCount: 0,
                errorMethodCount: 8,
                lineLength: 80,
                colors: true,
                printEmojis: false,
              ),
            );

  final Logger _logger;

  void debug(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.d(message, error: error, stackTrace: stackTrace);
  }

  void info(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.i(message, error: error, stackTrace: stackTrace);
  }

  void warning(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.w(message, error: error, stackTrace: stackTrace);
  }

  void error(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error: error, stackTrace: stackTrace);
  }
}

final loggerServiceProvider = Provider<LoggerService>((ref) {
  return LoggerService();
});
