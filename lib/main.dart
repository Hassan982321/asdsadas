import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(LauncherApp(prefs: prefs));
}

class LauncherApp extends StatefulWidget {
  const LauncherApp({super.key, required this.prefs});
  final SharedPreferences prefs;
  @override State<LauncherApp> createState() => LauncherAppState();
}

class LauncherAppState extends State<LauncherApp> {
  late bool dark = widget.prefs.getBool('dark') ?? false;
  @override Widget build(BuildContext context) {
    final index=widget.prefs.getInt('themeIndex')??0;
    final safeIndex=index.clamp(0,launcherThemes.length-1) as int;\n    final seed=launcherThemes[safeIndex].color;
    return MaterialApp(
      title:'iOS Launcher Pro',
      debugShowCheckedModeBanner:false,
      themeMode:dark?ThemeMode.dark:ThemeMode.light,
      theme:ThemeData(useMaterial3:true,brightness:Brightness.light,fontFamily:'Roboto',
        colorSchemeSeed:seed,scaffoldBackgroundColor:const Color(0xffedf1f8)),
      darkTheme:ThemeData(useMaterial3:true,brightness:Brightness.dark,colorSchemeSeed:seed),
      home:HomeScreen(prefs:widget.prefs,onThemeChanged:(v)=>setState(()=>dark=v)),
    );
  }
}
