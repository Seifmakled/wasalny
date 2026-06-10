import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'screens/shell.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Cached fonts keep working offline after the first launch.
  GoogleFonts.config.allowRuntimeFetching = true;
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: W.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const WasalnyApp());
}

class WasalnyApp extends StatelessWidget {
  const WasalnyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wasalny',
      debugShowCheckedModeBanner: false,
      theme: buildWasalnyTheme(),
      home: const Shell(),
    );
  }
}
