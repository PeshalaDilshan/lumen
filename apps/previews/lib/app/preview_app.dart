import 'package:flutter/widgets.dart';
import 'package:lumen_flutter/lumen_flutter.dart';

import '../previews/button_preview.dart';

class PreviewApp extends StatelessWidget {
  const PreviewApp({super.key});

  @override
  Widget build(BuildContext context) => LumenApp(
    theme: LumenThemeData.dark(),
    darkTheme: LumenThemeData.dark(),
    themeMode: LumenThemeMode.dark,
    home: const ColoredBox(color: Color(0xFF0B0C0F), child: ButtonPreview()),
  );
}
