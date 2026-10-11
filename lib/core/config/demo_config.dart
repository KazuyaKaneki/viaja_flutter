import 'package:flutter/foundation.dart';

class DemoConfig {
  static const bool enableDemoMenu = true;

  static bool get isDemoMenuVisible => kDebugMode && enableDemoMenu;
}
