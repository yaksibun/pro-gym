import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// The app's single logger (same setup as Eshikchi mobile).
/// Logs show in the console and in the in-app log screen: long-press
/// anywhere to show the bug button, tap it to open the logs.
final appTalker = TalkerFlutter.init(
  logger: TalkerLogger(output: (message) => debugPrint(message)),
);
