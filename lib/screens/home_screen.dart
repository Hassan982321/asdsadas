import 'dart:async';\nimport 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../native/launcher_bridge.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.prefs, required this.onThemeChanged});
  final SharedPreferences prefs;
  final ValueChanged<bool> onThemeChanged;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  List<Map<String,dynamic>> apps = [];
  bool drawer = false, islandExpanded = false, control = false;
  int page = 0, columns = 4;
  bool animations = true, island = true;
  late final PageController pages = PageController();
  Timer? clock;
  DateTime now = DateTime.now();
  @override
  void initState() {
    super.initState();
    columns = widget.prefs.getInt('columns') ?? 4;
    animations = widget.prefs.getBool('animations') ?? true;
    island = widget.prefs.getBool('island') ?? true;
    _loadApps();
    clock = Timer.periodic(const Duration(seconds: 1), (_) { if(mounted) setState(()=>now=DateTime.now()); });
  }
  Future<void> _loadApps() async {
    try { final list = await LauncherBridge.getApps(); if(mounted) setState(()=>apps=list); }
    catch (_) { if(mounted) setState(()=>apps=[]); }
  }
  @override
  void dispose() { clock?.cancel(); pages.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragEnd: (d) { if (!drawer && !control && d.primaryVelocity != null) {
          final next=(page+(d.primaryVelocity!<0?1:-1)).clamp(0,1);
          setState(()=>page=next); pages.animateToPage(next,duration:Duration(milliseconds:animations?260:0),curve:Curves.easeOut);
        }},
        onVerticalDragEnd: (d) {
          if (d.primaryVelocity == null) return;
          if (d.primaryVelocity! < -350) setState(()=>drawer=true);
          if (d.primaryVelocity! > 350) setState(()=>drawer=false);
        },
        child: Stack(children: [
          Positioned.fill(child: _wallpaper()),
          SafeArea(child: Column(children: [
            SizedBox(height: 8, child: Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
              Padding(padding:const EdgeInsets.only(left:25),child:Text(_time(),style:const TextStyle(fontWeight:FontWeight.w700))),
              Row(children:[const Icon(Icons.signal_cellular_alt,size:16),IconButton(icon:const Icon(Icons.tune,size:18,color:Colors.white),onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SettingsScreen(prefs:widget.prefs,onThemeChanged:widget.onThemeChanged))))])
            ])),
            if(island) GestureDetector(onTap:()=>setState(()=>islandExpanded=!islandExpanded),
              child: AnimatedContainer(duration:Duration(milliseconds:animations?280:0),margin:const EdgeInsets.only(top:5),
                width:islandExpanded?size.width*.68:126,height:islandExpanded?76:34,
                decoration:BoxDecoration(color:Colors.black,borderRadius:BorderRadius.circular(30)),
                child:Center(child: islandExpanded
                  ? const Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
                    Icon(Icons.music_note,color:Colors.white),Text('Dynamic Island',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w600)),Icon(Icons.battery_charging_full,color:Colors.green)])
                  : Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
                    Container(width:8,height:8,decoration:const BoxDecoration(color:Colors.white24,shape:BoxShape.circle)),
                    const Icon(Icons.circle,color:Colors.white,size:7)]))),
            ),
            Expanded(child: drawer ? _appDrawer() : PageView(controller:pages,onPageChanged:(v)=>setState(()=>page=v),
              children:[_homePage(0),_homePage(1)])),
            if(!drawer) Padding(
              padding: const EdgeInsets.only(top: 5),
              child: FilledButton.icon(
                onPressed: () async {
                  try {
                    await LauncherBridge.requestDefaultHome();\n                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose iOS Launcher Pro in the Home app settings, then tap Always.')));
                  } catch (e) {
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Could not open Home app selection: $e')),
                    );
                  }
                },
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Apply iOS Home Screen'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xff2457d6),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                ),
              ),
            ),
            if(!drawer) _dock(),
            Padding(padding:const EdgeInsets.only(bottom:10,top:6),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[
              Icon(Icons.circle,size:7,color:page==0?Colors.white:Colors.white54),
              const SizedBox(width:8),Icon(Icons.circle,size:7,color:page==1?Colors.white:Colors.white54)
            ]))
          ])),
          if(control) _controlCenter(),
          Positioned(right:0,top:0,width:100,height:115,child:GestureDetector(onVerticalDragEnd:(d){
            if(d.primaryVelocity!=null && d.primaryVelocity!>100) setState(()=>control=true);
          },onTap:()=>setState(()=>control=!control))),
        ]),
      ),
    );
  }

  String _time()=> '${now.hour%12==0?12:now.hour%12}:${now.minute.toString().padLeft(2,'0')}';
  Widget _wallpaper()=>Container(decoration:const BoxDecoration(gradient:LinearGradient(
    begin:Alignment.topLeft,end:Alignment.bottomRight,
    colors:[Color(0xff78a9e8),Color(0xffb9c8ed),Color(0xffe7b8d1),Color(0xfff2d6c4)])));
  Widget _homePage(int p) {
    final visible=apps.where((a)=>!['com.android.settings'].contains(a['packageName'])).toList();
    final chunk=(visible.length/2).ceil();
    final selected=p==0?visible.take(chunk).toList():visible.skip(chunk).toList();
    return Padding(padding:const EdgeInsets.fromLTRB(18,22,18,8),child:GridView.builder(
      physics:const NeverScrollableScrollPhysics(),itemCount:selected.length.clamp(0,columns*4),
      gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:columns,mainAxisSpacing:16,crossAxisSpacing:8,childAspectRatio:.78),
      itemBuilder:(context,i)=>_appIcon(selected[i])));
  }
  Widget _appIcon(Map<String,dynamic> app) {
    final name=(app['name']??'App').toString();
    return GestureDetector(onTap:()=>LauncherBridge.launchApp(app['packageName'].toString()),
      onLongPress:()=>showModalBottomSheet(context:context,builder:(c)=>SafeArea(child:ListTile(
        leading:const Icon(Icons.info_outline),title:Text(name),subtitle:Text(app['packageName'].toString()),
        trailing:TextButton(onPressed:()=>Navigator.pop(c),child:const Text('Close'))))),
      child:Column(children:[
        Container(width:58,height:58,decoration:BoxDecoration(color:Colors.white.withValues(alpha: .92),borderRadius:BorderRadius.circular(17),
          boxShadow:[BoxShadow(color:Colors.black.withValues(alpha: .12),blurRadius:8,offset:const Offset(0,3))]),
          child: app['icon'] is Uint8List
            ? ClipRRect(borderRadius:BorderRadius.circular(17),child:Image.memory(app['icon'] as Uint8List,fit:BoxFit.cover))
            : Center(child:Text(name.isEmpty?'?':name.characters.first.toUpperCase(),style:const TextStyle(fontSize:25,fontWeight:FontWeight.w700,color:Color(0xff4774bd))))),
        const SizedBox(height:5),Text(name,maxLines:1,overflow:TextOverflow.ellipsis,
          style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w600,shadows:[Shadow(color:Colors.black54,blurRadius:3)]))
      ]));
  }
  Widget _dock() {
    final picks=apps.take(4).toList();
    return Container(margin:const EdgeInsets.symmetric(horizontal:18),padding:const EdgeInsets.symmetric(vertical:12,horizontal:9),
      decoration:BoxDecoration(color:Colors.white.withValues(alpha: .28),borderRadius:BorderRadius.circular(28),border:Border.all(color:Colors.white.withValues(alpha: .25))),
      child:Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:List.generate(4,(i)=> picks.length>i
        ? GestureDetector(onTap:()=>LauncherBridge.launchApp(picks[i]['packageName'].toString()),child:_dockIcon(picks[i]))
        : GestureDetector(onTap:()=>setState(()=>drawer=true),child:_dockIcon({'name':'Apps'})))));
  }
  Widget _dockIcon(Map<String,dynamic> a)=>Container(width:52,height:52,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(15)),
    child: a['icon'] is Uint8List
      ? ClipRRect(borderRadius:BorderRadius.circular(15),child:Image.memory(a['icon'] as Uint8List,fit:BoxFit.cover))
      : Center(child:Text((a['name']??'A').toString().characters.first.toUpperCase(),style:const TextStyle(fontSize:23,fontWeight:FontWeight.bold,color:Color(0xff3978e8)))));
  Widget _appDrawer() {
    return Container(margin:const EdgeInsets.all(16),padding:const EdgeInsets.all(14),
      decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface.withValues(alpha: .94),borderRadius:BorderRadius.circular(28)),
      child:Column(children:[
        Row(children:[const Expanded(child:Text('App Library',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold))),
          IconButton(onPressed:()=>setState(()=>drawer=false),icon:const Icon(Icons.close))]),
        TextField(decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:'Search apps',filled:true,
          fillColor:Theme.of(context).colorScheme.surfaceContainerHighest,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none)),
          onChanged:(v)=>setState(()=>_query=v)),
        const SizedBox(height:10),
        Expanded(child:ListView(children:(apps.where((a)=>(a['name']??'').toString().toLowerCase().contains(_query.toLowerCase())).toList()
          ..sort((a,b)=>(a['name']??'').toString().compareTo((b['name']??'').toString())))
          .map((a)=>ListTile(leading: a['icon'] is Uint8List ? Image.memory(a['icon'] as Uint8List,width:40,height:40) : CircleAvatar(child:Text((a['name']??'A').toString().characters.first)),title:Text(a['name']??'App'),
            onTap:()=>LauncherBridge.launchApp(a['packageName'].toString()))).toList())),
      ]));
  }
  String _query='';

  Widget _controlCenter() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => control = false),
        child: Container(
          color: Colors.black.withValues(alpha: .35),
          alignment: Alignment.topRight,
          padding: const EdgeInsets.fromLTRB(22, 70, 18, 0),
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: MediaQuery.sizeOf(context).width * .82,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xffe9edf4).withValues(alpha: .97),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      _tile(
                        Icons.wifi,
                        'Wi-Fi',
                            () => LauncherBridge.openWifiSettings(),
                      ),
                      _tile(
                        Icons.bluetooth,
                        'Bluetooth',
                            () => LauncherBridge.openBluetoothSettings(),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      _tile(
                        Icons.airplanemode_active,
                        'Airplane',
                            () => LauncherBridge.openSystemSettings(),
                      ),
                      _tile(
                        Icons.flashlight_on,
                        'Flashlight',
                            () => LauncherBridge.openSystemSettings(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Brightness'),
                  Slider(
                    value: .7,
                    onChanged: (_) {},
                  ),
                  const Text('Volume'),
                  Slider(
                    value: .65,
                    onChanged: (_) {},
                  ),
                  Row(
                    children: [
                      _tile(
                        Icons.screen_rotation,
                        'Rotation',
                            () => LauncherBridge.openRotationSettings(),
                      ),
                      _tile(
                        Icons.settings,
                        'Settings',
                            () => LauncherBridge.openSystemSettings(),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => setState(() => control = false),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile(IconData icon,String label,VoidCallback action)=>Expanded(child:Padding(padding:const EdgeInsets.all(5),
    child:InkWell(onTap:action,borderRadius:BorderRadius.circular(16),child:Container(height:68,
      decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Column(mainAxisAlignment:MainAxisAlignment.center,
      children:[Icon(icon,color:const Color(0xff2766c7)),Text(label,style:const TextStyle(color:Colors.black,fontSize:12))])))));
}
