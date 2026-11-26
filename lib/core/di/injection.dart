import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/dio_client.dart';
import '../routing/app_router.dart';
import '../theme/theme_provider.dart';
import '../localization/locale_provider.dart';

/// Central registry documentation for core providers.
///
/// Riverpod is the DI mechanism for this project.
/// Feature-specific providers live inside each feature module.
///
/// Core providers:
/// - [dioProvider] — HTTP client
/// - [appRouterProvider] — navigation
/// - [themeModeProvider] — theme mode
/// - [localeProvider] — locale / RTL-LTR
///
/// Register feature repositories & use cases as providers when implementing
/// each feature, e.g.:
/// ```dart
/// final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
///   return LoginUseCase(ref.watch(authRepositoryProvider));
/// });
/// ```
abstract final class Injection {
  /// Override providers in tests / flavors.
  static List<Override> testingOverrides({
    List<Override> extra = const [],
  }) {
    return [
      ...extra,
    ];
  }
}
