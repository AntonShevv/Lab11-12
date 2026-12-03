import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/hiveService.dart';
import 'screens/homeShell.dart';
import 'screens/userSelectScreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        textTheme: GoogleFonts.ralewayTextTheme(),
        primaryTextTheme: GoogleFonts.ralewayTextTheme(),
      ),
      home: const RootGate(),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: HiveService.instance.revision,
      builder: (context, _, _) {
        final user = HiveService.instance.currentUser;
        if (user == null) return const UserSelectScreen();
        return const HomeShell();
      },
    );
  }
}
