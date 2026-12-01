import 'package:flutter/foundation.dart';

class DemoConfig {
  static const bool enableDemoMenu = false;

  static bool get isDemoMenuVisible => kDebugMode && enableDemoMenu;
}
