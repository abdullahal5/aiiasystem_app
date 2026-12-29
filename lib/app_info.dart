import 'package:flutter/foundation.dart';

abstract final class AppInfo {
  /// Shown wherever the design says "APP NAME".
  static const name = 'Titra';

  /// Lets visitors skip every form, using sample answers for what is missing.
  ///
  /// This bypasses the age check and dose confirmations, so it is off in
  /// release builds. To share a release build as a demo, use
  /// `--dart-define=TOUR_MODE=true`.
  static const tourMode = bool.fromEnvironment(
    'TOUR_MODE',
    defaultValue: !kReleaseMode,
  );
}
