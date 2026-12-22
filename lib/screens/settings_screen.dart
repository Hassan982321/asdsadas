import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../native/launcher_bridge.dart';

const launcherThemes = <({String name, Color color})>[
  (name:'Ocean Blue', color:Color(0xff3978e8)),
  (name:'Midnight Purple', color:Color(0xff805ad5)),
  (name:'Emerald Green', color:Color(0xff159570)),
  (name:'Sunset Orange', color:Color(0xffe47745)),
  (name:'Rose Pink', color:Color(0xffd94f83)),
];

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key,required this.prefs,required this.onThemeChanged});
  final SharedPreferences prefs; final ValueChanged<bool> onThemeChanged;
  @override State<SettingsScreen> createState()=>_SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen>{
  late bool dark=widget.prefs.getBool('dark')??false;
  late bool island=widget.prefs.getBool('island')??true;
  late bool animations=widget.prefs.getBool('animations')??true;
  late int columns=widget.prefs.getInt('columns')??4;
  late int themeIndex=widget.prefs.getInt('themeIndex')??0;

  Future<void> _applyTheme(int index) async {
    setState(()=>themeIndex=index);
    await widget.prefs.setInt('themeIndex',index);
    widget.onThemeChanged(dark);
    if(mounted) ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content:Text('${launcherThemes[index].name} applied')));
  }

  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Launcher Settings')),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      _section('Appearance'),
      const Padding(padding:EdgeInsets.fromLTRB(8,4,8,10),child:Text('Choose a color theme and tap Apply.')),
      ...List.generate(launcherThemes.length,(i){
        final theme=launcherThemes[i];
        return Card(child:ListTile(
          leading:CircleAvatar(backgroundColor:theme.color,child:const Icon(Icons.palette,color:Colors.white)),
          title:Text(theme.name),
          trailing:themeIndex==i?const Icon(Icons.check_circle,color:Colors.green):OutlinedButton(
            onPressed:()=>_applyTheme(i),child:const Text('Apply')),
          selected:themeIndex==i,
          onTap:()=>_applyTheme(i),
        ));
      }),
      SwitchListTile(title:const Text('Dark appearance'),value:dark,onChanged:(v)async{setState(()=>dark=v);await widget.prefs.setBool('dark',v);widget.onThemeChanged(v);}),
      SwitchListTile(title:const Text('Dynamic Island'),subtitle:const Text('Show the simulated launcher pill'),value:island,onChanged:(v)async{setState(()=>island=v);await widget.prefs.setBool('island',v);}),
      SwitchListTile(title:const Text('Smooth animations'),value:animations,onChanged:(v)async{setState(()=>animations=v);await widget.prefs.setBool('animations',v);}),
      ListTile(title:const Text('Home grid columns'),subtitle:Text('$columns columns'),trailing:DropdownButton<int>(value:columns,items:[3,4,5,6].map((v)=>DropdownMenuItem(value:v,child:Text('$v'))).toList(),
        onChanged:(v)async{if(v!=null){setState(()=>columns=v);await widget.prefs.setInt('columns',v);}})),
      _section('Android integration'),
      ListTile(leading:const Icon(Icons.home_outlined),title:const Text('Set as default launcher'),subtitle:const Text('Open Android Home app selection'),onTap:()async{
        try{await LauncherBridge.openHomeSettings();}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Could not open Home settings: $e')));}
      }),
      ListTile(leading:const Icon(Icons.notifications_active_outlined),title:const Text('Enable notification access'),subtitle:const Text('Allow notification access for the custom notification feature'),onTap:()async{
        try { await LauncherBridge.openNotificationAccess(); if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Select iOS Launcher Pro and enable notification access.')));
        } catch (e) { if (!context.mounted) return; ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Could not open notification settings: $e'))); }
      }),
      ListTile(leading:const Icon(Icons.query_stats),title:const Text('Usage access'),subtitle:const Text('Optional permission for recently used app ranking'),onTap:LauncherBridge.openUsageAccess),
      ListTile(leading:const Icon(Icons.settings),title:const Text('Android system settings'),onTap:LauncherBridge.openSystemSettings),
      _section('About'),
      const ListTile(title:Text('iOS Launcher Pro'),subtitle:Text('Version 1.0.1 • Android launcher shell')),
      const Padding(padding:EdgeInsets.all(12),child:Text('Notification access is optional and must be enabled by you in Android settings. This starter build does not yet display a custom notification center and cannot replace Android’s system notification shade or secure lock screen.',style:TextStyle(fontSize:12)))
    ]));
  Widget _section(String s)=>Padding(padding:const EdgeInsets.fromLTRB(8,18,8,8),child:Text(s.toUpperCase(),style:TextStyle(color:Theme.of(context).colorScheme.primary,fontWeight:FontWeight.bold,letterSpacing:1)));
}
