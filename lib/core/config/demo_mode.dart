import 'package:flutter/foundation.dart' show kIsWeb;

/// The public web demo runs entirely on the sample data in
/// `lib/data/demo/demo_data.dart`.
///
/// The real API lives at fcihub.onrender.com, does not send CORS headers and is
/// deployed from a teammate's account, so a browser build cannot reach it. Web
/// builds therefore skip every network call and serve bundled sample data.
/// Android and iOS builds are unaffected and still call the real API.
class DemoMode {
  DemoMode._();

  /// True for every web build, false everywhere else.
  static const bool enabled = kIsWeb;

  /// Prefilled on the login screen so the demo opens with one tap.
  static const String email = 'demo@student.example';
  static const String password = 'demo1234';
}
