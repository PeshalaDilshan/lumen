import 'package:flutter/painting.dart';

/// Elevation shadows shared by Lumen surfaces and overlays.
class LumenShadows {
  const LumenShadows({
    this.level1 = const [
      BoxShadow(
        color: Color(0x0A000000),
        blurRadius: 4,
        offset: Offset(0, 1),
      ),
    ],
    this.level2 = const [
      BoxShadow(
        color: Color(0x12000000),
        blurRadius: 10,
        offset: Offset(0, 4),
      ),
    ],
    this.level3 = const [
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
    ],
  });

  final List<BoxShadow> level1;
  final List<BoxShadow> level2;
  final List<BoxShadow> level3;
}
