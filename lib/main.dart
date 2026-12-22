import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'native/launcher_bridge.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(LauncherApp(prefs: prefs));
}

class LauncherApp extends StatefulWidget {
  const LauncherApp({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override
  State<LauncherApp> createState() => LauncherAppState();
}

class LauncherAppState extends State<LauncherApp> {
  late bool dark = widget.prefs.getBool('dark') ?? false;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'iOS Launcher Pro',
    debugShowCheckedModeBanner: false,
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    theme: ThemeData(useMaterial3: true, brightness: Brightness.light,
      fontFamily: 'Roboto', colorSchemeSeed: const Color(0xff3978e8),
      scaffoldBackgroundColor: const Color(0xffedf1f8)),
    darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark,
      colorSchemeSeed: const Color(0xff75a5ff)),
    home: HomeScreen(prefs: widget.prefs, onThemeChanged: (v) {
      setState(() => dark = v);
    }),
  );
}
