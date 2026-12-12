import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/save_manager.dart';
import '../../core/theme/design_tokens.dart';
import '../../core/layout/app_breakpoints.dart';
import '../../core/services/voice_manager.dart';
import '../../data/subjects.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/adaptive_subject_grid.dart';
import '../subject/subject_screen.dart';
import '../olympiads/olympiads_screen.dart';
import '../exams/exams_screen.dart';
import '../games/games_screen.dart';
import '../mistakes/mistakes_screen.dart';
import '../settings/settings_screen.dart';
import '../preschool/preschool_screen.dart';
import '../discovery/discovery_screen.dart';

class HomeScreen extends StatefulWidget {
 const HomeScreen({super.key});
 @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen>{
 int _class=7,_tab=0;
 @override void initState(){super.initState();_class=SaveManager.instance.schoolClass;}
 void _open(Widget page)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page)).then((_){if(mounted)setState((){});});
 void _openExams()=>_open(ExamsScreen(schoolClass:_class,onClassChanged:(value){if(mounted)setState(()=>_class=value);}));
 void _startLearning(){
  final available=subjects.where((subject)=>subject.isAvailableFor(_class)).toList();
  if(available.isEmpty){
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Для выбранного класса учебные предметы пока не добавлены.')));
   return;
  }
  _open(SubjectScreen(subject:available.first,schoolClass:_class));
 }
 @override Widget build(BuildContext context){
  final pages=<Widget>[
   _school(),
   OlympiadsScreen(schoolClass:_class,onClassChanged:(v)async{await SaveManager.instance.setSchoolClass(v);if(mounted)setState(()=>_class=v);}),
   const GamesScreen(),const MistakesScreen(),const SettingsScreen(),const DiscoveryScreen()
  ];
  return PopScope<void>(
   canPop:false,
   onPopInvokedWithResult:(didPop,result){if(!didPop)_confirmExit();},
   child:LayoutBuilder(builder:(context,viewport){
    final wide=viewport.maxWidth>=AppBreakpoints.desktop;
    final tablet=viewport.maxWidth>=AppBreakpoints.tablet && !wide;
    final narrowPhone=viewport.maxWidth<420;
    final background=BoxDecoration(
     gradient:LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:_class<=4
       ?[const Color(0xFFEAF5FF),const Color(0xFFF3F5FF),const Color(0xFFFFF3F4)]
       :[const Color(0xFFEAF2FA),const Color(0xFFE9F0F8),const Color(0xFFF4F6FA)],
     ),
    );
    return Scaffold(
     drawer:(wide||tablet)?null:_drawer(),
     appBar:wide?null:AppBar(
      title:narrowPhone
       ?const Text('Знайка',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF153E80)))
       :Row(children:[
        const Text('Знайка',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF153E80))),
        const SizedBox(width:9),
        Flexible(child:Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),decoration:BoxDecoration(color:const Color(0xFFE8F3FF),borderRadius:BorderRadius.circular(20)),child:Text(['Школа','Олимпиады','Игры','Мои ошибки','Настройки','Открытия'][_tab],maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:Color(0xFF347BC0))))),
       ]),
      actions:[
       IconButton(tooltip:'Уведомления',onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Новых уведомлений пока нет'))),icon:const Icon(Icons.notifications_none_rounded,color:Color(0xFF24558D))),
       Padding(padding:const EdgeInsets.only(right:14),child:Center(child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),boxShadow:const[BoxShadow(color:Color(0x14335D91),blurRadius:9,offset:Offset(0,3))]),child:Text('⭐ ${SaveManager.instance.stars}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF244B7D)))))),
      ],
     ),
     body:Container(
      decoration:background,
      child:Stack(
       fit:StackFit.expand,
       children:[
        Positioned.fill(
         child:Image.asset(
          'assets/images/bg.png',
          fit:BoxFit.cover,
          alignment:Alignment.center,
          filterQuality:FilterQuality.high,
          errorBuilder:(_,__,___)=>CustomPaint(painter:_ZnaykaWorldBackgroundPainter()),
         ),
        ),
        Positioned.fill(
         child:DecoratedBox(
          decoration:BoxDecoration(
           gradient:LinearGradient(
            begin:Alignment.topCenter,end:Alignment.bottomCenter,
            colors:[Colors.white.withOpacity(.04),Colors.white.withOpacity(.10),Colors.white.withOpacity(.04)],
           ),
          ),
         ),
        ),
        if(wide)
         Row(children:[
          _desktopSidebar(),
          Expanded(child:Column(children:[
           _wideTopBar(),
           Expanded(child:pages[_tab]),
          ])),
         ])
        else if(tablet)
         Row(children:[
          viewport.maxHeight < 500 ? _compactTabletNavigationRail() : _tabletNavigationRail(),
          Expanded(child:pages[_tab]),
         ])
        else
         pages[_tab],
       ],
      ),
     ),
     // The compact bottom bar has four destinations; settings and discovery live in the drawer/rail.
      // Hide it on those pages so selectedIndex can never exceed destinations.length - 1.
      bottomNavigationBar:(wide||tablet||_tab>=4)?null:NavigationBar(
      height:72,
      elevation:12,
      backgroundColor:Colors.white.withOpacity(.97),
      indicatorColor:const Color(0xFFDCEBFF),
      labelBehavior:NavigationDestinationLabelBehavior.alwaysShow,
      selectedIndex:_tab,
      onDestinationSelected:(v)=>setState(()=>_tab=v),
      destinations:const[
       NavigationDestination(icon:Image(image:AssetImage('assets/images/icon_12.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_12.png'),width:31,height:31),label:'Школа'),
       NavigationDestination(icon:Image(image:AssetImage('assets/images/icon_14.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_14.png'),width:31,height:31),label:'Олимпиады'),
       NavigationDestination(icon:Image(image:AssetImage('assets/images/icon_16.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_16.png'),width:31,height:31),label:'Игры'),
       NavigationDestination(icon:Image(image:AssetImage('assets/images/icon_17.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_17.png'),width:31,height:31),label:'Ошибки'),
      ],
     ),
    );
   }),
  );
 }
 Widget _tabletNavigationRail(){
  final landscape=MediaQuery.orientationOf(context)==Orientation.landscape;
  return Container(
  width:landscape?108:88,
  margin:const EdgeInsets.fromLTRB(12,12,0,12),
  decoration:BoxDecoration(color:Colors.white.withOpacity(.94),borderRadius:BorderRadius.circular(ZnaykaTokens.radiusLarge),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x18345D91),blurRadius:20,offset:Offset(0,7))]),
  child:ClipRRect(
   borderRadius:BorderRadius.circular(ZnaykaTokens.radiusLarge),
   child:NavigationRail(
    backgroundColor:Colors.transparent,minWidth:84,groupAlignment:-.82,
    selectedIndex:_tab,onDestinationSelected:(value)=>setState(()=>_tab=value),
    labelType:NavigationRailLabelType.all,indicatorColor:const Color(0xFFDCEBFF),
    selectedIconTheme:const IconThemeData(color:Color(0xFF216FD0),size:25),
    unselectedIconTheme:const IconThemeData(color:Color(0xFF7190B5),size:23),
    selectedLabelTextStyle:TextStyle(fontSize:landscape?9:10,fontWeight:FontWeight.w900,color:const Color(0xFF245A9C)),
    unselectedLabelTextStyle:TextStyle(fontSize:landscape?9:10,fontWeight:FontWeight.w700,color:const Color(0xFF7186A2)),
    leading:Padding(padding:const EdgeInsets.only(top:14,bottom:18),child:Tooltip(message:'Знайка — главная',child:Material(color:const Color(0xFFEAF4FF),borderRadius:BorderRadius.circular(18),child:InkWell(borderRadius:BorderRadius.circular(18),onTap:()=>setState(()=>_tab=0),child:const SizedBox(width:54,height:54,child:Icon(Icons.auto_awesome_rounded,color:Color(0xFF347DE0),size:29)))))),
    destinations:const[
     NavigationRailDestination(icon:Image(image:AssetImage('assets/images/icon_12.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_12.png'),width:31,height:31),label:Text('Школа')),
     NavigationRailDestination(icon:Image(image:AssetImage('assets/images/icon_14.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_14.png'),width:31,height:31),label:Text('Олимпиады')),
     NavigationRailDestination(icon:Image(image:AssetImage('assets/images/icon_16.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_16.png'),width:31,height:31),label:Text('Игры')),
     NavigationRailDestination(icon:Image(image:AssetImage('assets/images/icon_17.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_17.png'),width:31,height:31),label:Text('Ошибки')),
     NavigationRailDestination(icon:Image(image:AssetImage('assets/images/icon_18.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_18.png'),width:31,height:31),label:Text('Настройки')),
     NavigationRailDestination(icon:Image(image:AssetImage('assets/images/icon_11.png'),width:29,height:29),selectedIcon:Image(image:AssetImage('assets/images/icon_11.png'),width:31,height:31),label:Text('Открытия')),
    ],
   ),
  ),
 );
 }
 Widget _desktopSidebar()=>Container(
  key:const ValueKey('desktop-sidebar'),
  width:262,
  margin:const EdgeInsets.fromLTRB(14,14,0,14),
  padding:const EdgeInsets.fromLTRB(8,8,8,10),
  decoration:BoxDecoration(
   color:const Color(0xE0DEF2FF),
   borderRadius:BorderRadius.circular(30),
   border:Border.all(color:const Color(0xFF8CD6FF),width:2.2),
   boxShadow:const[
    BoxShadow(color:Color(0x57052E9E),blurRadius:20,offset:Offset(0,8)),
    BoxShadow(color:Color(0x88FFFFFF),blurRadius:4,offset:Offset(0,-1),spreadRadius:-1),
   ],
  ),
  child:SingleChildScrollView(
   child:Column(children:[
    Padding(
     padding:const EdgeInsets.only(bottom:8),
     child:Column(mainAxisSize:MainAxisSize.min,children:[
      SizedBox(height:66,width:78,child:Image.asset('assets/images/logo_book.png',fit:BoxFit.contain)),
      const SizedBox(height:1),
      const Text('Знайка',maxLines:1,softWrap:false,style:TextStyle(fontSize:44,fontWeight:FontWeight.w900,color:Color(0xFF0D59F5),height:1.0)),
      const SizedBox(height:5),
      const Text('Учись. Играй. Развивайся!',maxLines:1,softWrap:false,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:12,fontWeight:FontWeight.w900,color:Color(0xFF0A1F6B))),
     ]),
    ),
    const SizedBox(height:8),
    Column(children:[
     _desktopNavItem('Главная','assets/images/icon_11.png',Icons.home_rounded,0,active:_tab==0),
     _desktopNavItem('Школа','assets/images/icon_12.png',Icons.menu_book_rounded,0),
     _desktopNavItem('Классы','assets/images/icon_13.png',Icons.grid_view_rounded,0,onTap:_chooseClass),
     _desktopNavItem('Олимпиады','assets/images/icon_14.png',Icons.emoji_events_rounded,1),
     _desktopNavItem('Экзамены','assets/images/icon_15.png',Icons.assignment_rounded,1,onTap:_openExams),
     _desktopNavItem('Игры','assets/images/icon_16.png',Icons.sports_esports_rounded,2),
     _desktopNavItem('Избранное','assets/images/icon_12.png',Icons.favorite_rounded,0,onTap:()=>_open(_FavoritesScreen(schoolClass:_class))),
     _desktopNavItem('Быстрый доступ','assets/images/icon_14.png',Icons.bolt_rounded,0,onTap:()=>_open(const _QuickAccessScreen())),
     _desktopNavItem('Достижения','assets/images/icon_17.png',Icons.workspace_premium_rounded,0,onTap:_openProfileAchievements),
     _desktopNavItem('Профиль','assets/images/avatar_boy.png',Icons.person_rounded,0,onTap:_openProfileAchievements),
     _desktopNavItem('Настройки','assets/images/icon_18.png',Icons.settings_rounded,4),
     _desktopNavItem('Помощь','assets/images/icon_01.png',Icons.support_agent_rounded,5,
      onTap:_showHelp),
    ]),
    const SizedBox(height:8),
    Material(
     color:Colors.transparent,
     child:InkWell(
      borderRadius:BorderRadius.circular(24),
      onTap:_showRewards,
      child:Ink(
       height:66,
       padding:const EdgeInsets.symmetric(horizontal:12),
       decoration:BoxDecoration(
        gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF5736E8),Color(0xFF3521C9)]),
        borderRadius:BorderRadius.circular(24),
        border:Border.all(color:const Color(0xFF8CD9FF),width:1.8),
        boxShadow:const[BoxShadow(color:Color(0x55051F85),blurRadius:10,offset:Offset(0,5))],
       ),
       child:const Row(children:[
        Icon(Icons.card_giftcard_rounded,color:Color(0xFFFFE18A),size:29),
        SizedBox(width:9),
        Expanded(child:Text('Бонусы и награды',style:TextStyle(color:Colors.white,fontSize:14,fontWeight:FontWeight.w900))),
        Icon(Icons.chevron_right_rounded,color:Colors.white,size:22),
       ]),
      ),
     ),
    ),
   ]),
  ),
 );
 Widget _desktopNavItem(String title,String artwork,IconData fallback,int tab,{bool active=false,VoidCallback? onTap}){
  return Padding(
   padding:const EdgeInsets.only(bottom:7),
   child:Material(
    color:active?const Color(0xFF0557FF):Colors.transparent,
    borderRadius:BorderRadius.circular(23),
    child:InkWell(
     borderRadius:BorderRadius.circular(23),
     onTap:onTap??()=>setState(()=>_tab=tab),
     child:Container(
      height:58,
      padding:const EdgeInsets.symmetric(horizontal:10),
      decoration:BoxDecoration(
       borderRadius:BorderRadius.circular(23),
       border:active?Border.all(color:const Color(0xFF57E5FF),width:2):null,
       boxShadow:active?const[
        BoxShadow(color:Color(0x4D051F85),blurRadius:8,offset:Offset(0,5)),
        BoxShadow(color:Color(0x66088CFF),blurRadius:18,spreadRadius:-3),
       ]:null,
      ),
      child:Row(children:[
       SizedBox(
        width:40,height:40,
        child:Image.asset(artwork,fit:BoxFit.contain,filterQuality:FilterQuality.high,
         errorBuilder:(_,__,___)=>Icon(fallback,color:active?Colors.white:const Color(0xFF0A1F6B),size:28)),
       ),
       const SizedBox(width:12),
       Expanded(child:Text(title,maxLines:1,overflow:TextOverflow.ellipsis,
        style:TextStyle(color:active?Colors.white:const Color(0xFF0A1F6B),fontSize:22,fontWeight:FontWeight.w900))),
       if(active)const Icon(Icons.chevron_right_rounded,color:Colors.white,size:21),
      ]),
     ),
    ),
   ),
  );
 }
 Widget _desktopClassSelector()=>Material(
  color:const Color(0xFFEAF4FF),
  borderRadius:BorderRadius.circular(17),
  child:InkWell(
   borderRadius:BorderRadius.circular(17),
   onTap:_chooseClass,
   child:Padding(
    padding:const EdgeInsets.symmetric(horizontal:11,vertical:10),
    child:Row(children:[
     const Icon(Icons.school_rounded,color:Color(0xFF347BC0),size:21),
     const SizedBox(width:9),
     Expanded(child:Text('$_class класс',style:const TextStyle(color:Color(0xFF1C3D68),fontSize:12,fontWeight:FontWeight.w900))),
     const Icon(Icons.expand_more_rounded,color:Color(0xFF347BC0)),
    ]),
   ),
  ),
 );
 Widget _desktopProfile()=>Container(
  padding:const EdgeInsets.symmetric(horizontal:10,vertical:9),
  decoration:BoxDecoration(color:const Color(0xFFF4F7FC),borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFE1EAF6))),
  child:Row(children:[
   ClipOval(child:Image.asset('assets/images/avatar_boy.png',width:38,height:38,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.face_rounded,color:Color(0xFFB97828),size:23))),
   const SizedBox(width:9),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Мой профиль',style:TextStyle(fontSize:11,fontWeight:FontWeight.w900,color:Color(0xFF1C3D68))),
    Text('⭐ ${SaveManager.instance.stars} звёзд',style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:Color(0xFF6D7F98))),
   ])),
  ]),
 );
 Widget _sideItem(String title,IconData icon,int tab,{VoidCallback? onTap}){
  final active=_tab==tab && !const {'Классы','Экзамены','Избранное','Быстрый доступ','Профиль и достижения'}.contains(title);
  return Padding(
   padding:const EdgeInsets.only(bottom:7),
   child:Material(
    color:active?const Color(0xFF1689F5):Colors.transparent,
    borderRadius:BorderRadius.circular(17),
    child:InkWell(
     borderRadius:BorderRadius.circular(17),
     onTap:onTap??()=>setState(()=>_tab=tab),
     child:Padding(
      padding:const EdgeInsets.symmetric(horizontal:11,vertical:11),
      child:Row(children:[
       Icon(icon,color:active?Colors.white:const Color(0xFF3676B8),size:22),
       const SizedBox(width:11),
       Expanded(child:Text(title,style:TextStyle(color:active?Colors.white:const Color(0xFF1C3D68),fontSize:12,fontWeight:FontWeight.w900))),
       if(active)const Icon(Icons.chevron_right_rounded,color:Colors.white,size:19),
      ]),
     ),
    ),
   ),
  );
 }
 Widget _wideTopBar()=>Padding(
  padding:const EdgeInsets.fromLTRB(24,10,26,4),
  child:Row(children:[
   const Spacer(),
   Container(
    padding:const EdgeInsets.symmetric(horizontal:13,vertical:6),
    decoration:BoxDecoration(color:Colors.white.withOpacity(.96),borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFB8E3FF),width:1.4),boxShadow:const[BoxShadow(color:Color(0x18052980),blurRadius:8,offset:Offset(0,3))]),
    child:DropdownButton<int>(
     value:_class,underline:const SizedBox.shrink(),borderRadius:BorderRadius.circular(14),
     items:[for(var grade=1;grade<=11;grade++)DropdownMenuItem(value:grade,child:Text('$grade класс'))],
     onChanged:(value)async{if(value!=null){await SaveManager.instance.setSchoolClass(value);if(mounted)setState(()=>_class=value);}},
    ),
   ),
   const SizedBox(width:10),
   Container(
    padding:const EdgeInsets.symmetric(horizontal:14,vertical:10),
    decoration:BoxDecoration(color:Colors.white.withOpacity(.96),borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFB8E3FF),width:1.4),boxShadow:const[BoxShadow(color:Color(0x18052980),blurRadius:8,offset:Offset(0,3))]),
    child:Row(children:[
     const Icon(Icons.stars_rounded,color:Color(0xFFFFB82E),size:22),
     const SizedBox(width:6),
     Text('${SaveManager.instance.stars}',style:const TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:Color(0xFF244B7D))),
    ]),
   ),
   const SizedBox(width:10),
   Container(
    padding:const EdgeInsets.all(4),
    decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFB8E3FF),width:1.4)),
    child:CircleAvatar(radius:20,backgroundColor:const Color(0xFFFFE4A3),child:ClipOval(child:Image.asset('assets/images/avatar_boy.png',fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.face_rounded,color:Color(0xFFB97828))))),
   ),
  ]),
 );
 Widget _drawer()=>Drawer(width:292,child:Container(
  decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFF9FCFF),Color(0xFFE1EDFF),Color(0xFFF0E8FF)])),
  child:SafeArea(child:ListView(padding:const EdgeInsets.all(14),children:[
   Container(padding:const EdgeInsets.symmetric(vertical:13),decoration:BoxDecoration(color:Colors.white.withOpacity(.86),borderRadius:BorderRadius.circular(24),boxShadow:const[BoxShadow(color:Color(0x223A68A5),blurRadius:15,offset:Offset(0,6))]),
    child:Column(children:[SizedBox(height:72,child:Image.asset('assets/images/logo_book.png',fit:BoxFit.contain)),const Text('Знайка',style:TextStyle(fontSize:29,fontWeight:FontWeight.w900,color:Color(0xFF123A80))),const Text('Учиться интересно!',style:TextStyle(color:Color(0xFF60789E),fontWeight:FontWeight.w700))])),
   const SizedBox(height:14),
   Material(
    color:Colors.white.withOpacity(.9),
    borderRadius:BorderRadius.circular(18),
    child:InkWell(
     borderRadius:BorderRadius.circular(18),
     onTap:_chooseClass,
     child:Padding(
      padding:const EdgeInsets.symmetric(horizontal:13,vertical:11),
      child:Row(children:[
       const Icon(Icons.school_rounded,color:Color(0xFF347BC0),size:23),
       const SizedBox(width:10),
       Expanded(child:Text('Выбранный класс: $_class',style:const TextStyle(fontSize:13,fontWeight:FontWeight.w900,color:Color(0xFF1C3D68)))),
       const Icon(Icons.expand_more_rounded,color:Color(0xFF347BC0)),
      ]),
     ),
    ),
   ),
   const SizedBox(height:14),
   _drawerItem('Школа','📚',0),
   _drawerItem('Классы','🔢',5,onTap:_chooseClass),
   _drawerItem('Дошкольникам','🧸',7,onTap:()=>_openFromDrawer(const PreschoolScreen())),
   _drawerItem('Олимпиады','🏆',1),
   _drawerItem('Экзамены','📝',-1,onTap:()=>_openFromDrawer(ExamsScreen(schoolClass:_class,onClassChanged:(value){if(mounted)setState(()=>_class=value);}))),
   _drawerItem('Игры','🎮',2),
   _drawerItem('Мир открытий','🌈',5,onTap:()=>_openFromDrawer(const DiscoveryScreen())),
   _drawerItem('Настройки','⚙️',4),
   _drawerItem('Работа над ошибками','🎯',3),
   const SizedBox(height:10),
   _drawerItem('Избранное','💙',0,onTap:()=>_openFromDrawer(_FavoritesScreen(schoolClass:_class))),
   _drawerItem('Быстрый доступ','⚡',0,onTap:()=>_openFromDrawer(const _QuickAccessScreen())),
   _drawerItem('Профиль и достижения','🏅',0,onTap:()=>_openFromDrawer(_ProfileAchievementsScreen(stars:SaveManager.instance.stars,mistakes:SaveManager.instance.mistakes.length))),
   const SizedBox(height:10),
   Container(
    padding:const EdgeInsets.all(12),
    decoration:BoxDecoration(color:Colors.white.withOpacity(.86),borderRadius:BorderRadius.circular(20)),
    child:Row(children:[
     const CircleAvatar(radius:21,backgroundColor:Color(0xFFFFE7AE),child:Icon(Icons.face_rounded,color:Color(0xFFB97828))),
     const SizedBox(width:10),
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Мой профиль',style:TextStyle(fontSize:13,fontWeight:FontWeight.w900,color:Color(0xFF1C3D68))),
      Text('⭐ ${SaveManager.instance.stars} звёзд',style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:Color(0xFF71829B))),
     ])),
    ]),
   ),
  ]))));
 Widget _drawerItem(String title,String emoji,int tab,{VoidCallback? onTap}){
  final active=_tab==tab && !const {'Классы','Дошкольникам','Экзамены','Мир открытий','Избранное','Быстрый доступ','Профиль и достижения'}.contains(title);
  final artwork=switch(title){
   'Школа'=>'assets/images/icon_12.png',
   'Классы'=>'assets/images/icon_13.png',
   'Дошкольникам'=>'assets/images/icon_16.png',
   'Олимпиады'=>'assets/images/icon_14.png',
   'Экзамены'=>'assets/images/icon_15.png',
   'Игры'=>'assets/images/icon_16.png',
   'Мир открытий'=>'assets/images/icon_11.png',
   'Настройки'=>'assets/images/icon_18.png',
   'Работа над ошибками'=>'assets/images/icon_17.png',
   'Избранное'=>'assets/images/icon_12.png',
   'Быстрый доступ'=>'assets/images/icon_14.png',
   'Профиль и достижения'=>'assets/images/icon_17.png',
   _=>'assets/images/icon_01.png',
  };
  return Padding(
   padding:const EdgeInsets.only(bottom:8),
   child:Material(
    color:active?const Color(0xFF0557FF):Colors.white.withOpacity(.72),
    borderRadius:BorderRadius.circular(21),
    elevation:active?5:1,
    child:InkWell(
     borderRadius:BorderRadius.circular(21),
     onTap:onTap??(){
      if(tab<0||tab>=6)return;
      setState(()=>_tab=tab);
      Navigator.pop(context);
     },
     child:Container(
      padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(21),border:active?Border.all(color:const Color(0xFF57E5FF),width:1.7):null),
      child:Row(children:[
       SizedBox(width:44,height:44,child:Image.asset(artwork,fit:BoxFit.contain,filterQuality:FilterQuality.high,errorBuilder:(_,__,___)=>Center(child:Text(emoji,style:const TextStyle(fontSize:25))))),
       const SizedBox(width:12),
       Expanded(child:Text(title,maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:active?Colors.white:const Color(0xFF18345F)))),
       if(active)const Icon(Icons.chevron_right_rounded,color:Colors.white),
      ]),
     ),
    ),
   ),
  );
 }
 void _openFromDrawer(Widget page){
  Navigator.pop(context);
  WidgetsBinding.instance.addPostFrameCallback((_) { if(mounted) _open(page); });
 }
 void _openProfileAchievements()=>_open(_ProfileAchievementsScreen(stars:SaveManager.instance.stars,mistakes:SaveManager.instance.mistakes.length));

 Widget _compactTabletNavigationRail()=>Container(
  width:76,
  margin:const EdgeInsets.fromLTRB(8,8,0,8),
  decoration:BoxDecoration(color:Colors.white.withOpacity(.96),borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x18345D91),blurRadius:14,offset:Offset(0,5))]),
  child:ClipRRect(
   borderRadius:BorderRadius.circular(20),
   child:SingleChildScrollView(
    padding:const EdgeInsets.symmetric(vertical:8),
    child:Column(children:[
     for(final item in <({String title,String asset,int tab})>[
      (title:'Школа',asset:'assets/images/icon_12.png',tab:0),
      (title:'Олимпиады',asset:'assets/images/icon_14.png',tab:1),
      (title:'Игры',asset:'assets/images/icon_16.png',tab:2),
      (title:'Ошибки',asset:'assets/images/icon_17.png',tab:3),
      (title:'Настройки',asset:'assets/images/icon_18.png',tab:4),
      (title:'Открытия',asset:'assets/images/icon_11.png',tab:5),
     ])
      Padding(
       padding:const EdgeInsets.symmetric(horizontal:5,vertical:3),
       child:Material(
        color:_tab==item.tab?const Color(0xFFDCEBFF):Colors.transparent,
        borderRadius:BorderRadius.circular(14),
        child:InkWell(
         borderRadius:BorderRadius.circular(14),
         onTap:()=>setState(()=>_tab=item.tab),
         child:Padding(
          padding:const EdgeInsets.symmetric(vertical:7,horizontal:2),
          child:Column(children:[
           Image.asset(item.asset,width:30,height:30,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.auto_awesome_rounded,size:25,color:Color(0xFF347BC0))),
           const SizedBox(height:2),
           Text(item.title, maxLines:1,overflow:TextOverflow.clip,style:TextStyle(fontSize:8,fontWeight:FontWeight.w800,color:_tab==item.tab?const Color(0xFF245A9C):const Color(0xFF7186A2))),
          ]),
         ),
        ),
       ),
      ),
    ]),
   ),
  ),
 );

 Future<void> _chooseClass()async{
  if(Scaffold.maybeOf(context)?.isDrawerOpen??false)Navigator.pop(context);
  final selected=await showModalBottomSheet<int>(context:context,backgroundColor:Colors.transparent,builder:(ctx)=>Container(padding:const EdgeInsets.all(20),decoration:const BoxDecoration(color:Color(0xFFF3F8FF),borderRadius:BorderRadius.vertical(top:Radius.circular(28))),
   child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Выбери класс',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const SizedBox(height:14),Wrap(spacing:9,runSpacing:9,children:[for(var g=1;g<=11;g++)ChoiceChip(label:Text('$g класс'),selected:_class==g,onSelected:(_)=>Navigator.pop(ctx,g))])])));
  if(selected!=null){await SaveManager.instance.setSchoolClass(selected);if(mounted)setState(()=>_class=selected);}
 }
 void _showHelp(){
  showDialog<void>(
   context:context,
   builder:(dialogContext)=>AlertDialog(
    title:const Text('Как пользоваться Знайкой'),
    content:const Text('Выбери класс, открой нужный предмет и проходи темы по порядку. В разделе «Игры» можно тренироваться, а в «Работе над ошибками» — повторять задания, которые вызвали трудности.'),
    actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Понятно'))],
   ),
  );
 }
 void _showRewards(){
  showDialog<void>(
   context:context,
   builder:(dialogContext)=>AlertDialog(
    title:const Text('Твои звёзды'),
    content:Text('Сейчас у тебя ${SaveManager.instance.stars} звёзд. Звёзды начисляются за выполненные задания. Продолжай учиться и открывай новые темы!'),
    actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('Продолжить'))],
   ),
  );
 }
 Future<void> _confirmExit()async{
  final exit=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Выйти из Знайки?'),content:const Text('Ты можешь вернуться к занятиям в любое время.'),actions:[
   TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Остаться')),
   FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Выйти'))]));
  if(exit==true)await SystemNavigator.pop();
 }
 Widget _school()=>LayoutBuilder(builder:(context,c){
  // The app shell reserves horizontal space for its desktop sidebar.
  // Use the remaining content width, not the full-screen desktop breakpoint,
  // so a 1440px viewport still receives the intended three-column composition.
  if(c.maxWidth>=AppBreakpoints.desktop-56){
   return Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Expanded(child:_figmaDesktopMain(c.maxWidth-310)),
    SizedBox(width:286,child:_figmaRightDashboard()),
   ]);
  }
  return _schoolMain(c.maxWidth);
 });
 Widget _figmaDesktopMain(double width){
  final available=subjects.where((s)=>s.isAvailableFor(_class)).toList();
  return LayoutBuilder(builder:(context,constraints){
   final w=constraints.maxWidth;
   final heroWidth=(w-404).clamp(430.0,600.0).toDouble();
   const columns=5;
   final rows=(available.length+columns-1)~/columns;
   final cardWidth=(w-48)/columns;
   final gridHeight=rows==0?0.0:rows*(cardWidth/1.12)+(rows-1)*12;
   final featureTop=(360+gridHeight+20).clamp(752.0,1100.0).toDouble();
   final cardTop=360.0;
   return SingleChildScrollView(
    padding:const EdgeInsets.fromLTRB(0,0,0,24),
    child:SizedBox(
     height:featureTop+170,
     width:w,
     child:Stack(clipBehavior:Clip.none,children:[
      Positioned(left:10,top:28,width:370,child:_welcomePanel()),
      Positioned(left:404,top:4,width:heroWidth,height:432,child:_figmaHeroScene(heroWidth)),
      Positioned(left:90,top:270,child:_figmaStartButton()),
      const Positioned(
       left:0,top:316,
       child:Text('Открой свой предмет',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),
      ),
      if(available.isNotEmpty)Positioned(left:0,right:0,top:cardTop,height:gridHeight,child:
       AdaptiveSubjectGrid(
        subjects:available,
        columnsOverride:columns,
        onSubjectTap:(subject)=>_open(SubjectScreen(subject:subject,schoolClass:_class)),
       ),
      ),
      Positioned(left:0,right:0,top:featureTop,child:_figmaFeatureCards()),
     ]),
    ),
   );
  });
 }
 Widget _figmaHeroScene(double width)=>Container(
  height:432,
  decoration:BoxDecoration(
   borderRadius:BorderRadius.circular(54),
   border:Border.all(color:const Color(0xFF8CDBFF),width:3),
   boxShadow:const[BoxShadow(color:Color(0x44306AC2),blurRadius:20,offset:Offset(0,8))],
  ),
  child:ClipRRect(
   borderRadius:BorderRadius.circular(51),
   child:Stack(fit:StackFit.expand,children:[
    Image.asset('assets/images/bg_sky.png',fit:BoxFit.cover,alignment:Alignment.centerRight,
     errorBuilder:(_,__,___)=>Image.asset('assets/images/bg.png',fit:BoxFit.cover)),
    Positioned(
     right:-8,bottom:-10,width:width*.72,height:445,
     child:Image.asset('assets/images/mascot_boy_robot.png',fit:BoxFit.contain,alignment:Alignment.bottomRight,
      filterQuality:FilterQuality.high,errorBuilder:(_,__,___)=>const SizedBox.shrink()),
    ),
   ]),
  ),
 );
 Widget _figmaStartButton()=>Material(
  color:Colors.transparent,
  child:InkWell(
   borderRadius:BorderRadius.circular(42),
   onTap:_startLearning,
   child:Ink(
    padding:const EdgeInsets.symmetric(horizontal:20,vertical:15),
    decoration:BoxDecoration(
     gradient:const LinearGradient(colors:[Color(0xFFFFC12B),Color(0xFFFF8A12)]),
     borderRadius:BorderRadius.circular(42),
     border:Border.all(color:const Color(0xFFFFE59E),width:2),
     boxShadow:const[BoxShadow(color:Color(0x55051F61),blurRadius:12,offset:Offset(0,5))],
    ),
    child:const Row(mainAxisSize:MainAxisSize.min,children:[
     Icon(Icons.play_circle_fill_rounded,color:Colors.white,size:34),
     SizedBox(width:10),
     Text('Начать обучение  →',style:TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w900)),
    ]),
   ),
  ),
 );
 Widget _figmaFeatureCards()=>LayoutBuilder(builder:(context,c){
  final gap=12.0;
  final itemWidth=(c.maxWidth-gap*2)/3;
  final entries=<({String title,String subtitle,String image,List<Color> colors,VoidCallback tap})>[
   (title:'Олимпиады и соревнования',subtitle:'Покажи свои знания!',image:'assets/images/banner_cup.png',colors:[const Color(0xFF8C2BE7),const Color(0xFF6325C9)],tap:()=>setState(()=>_tab=1)),
   (title:'Игровые задания',subtitle:'Учись играя!',image:'assets/images/banner_gamepad.png',colors:[const Color(0xFF20B83F),const Color(0xFF159A38)],tap:()=>setState(()=>_tab=2)),
   (title:'Развивающие игры',subtitle:'Весело и полезно!',image:'assets/images/banner_chest.png',colors:[const Color(0xFFFF7416),const Color(0xFFE95B0B)],tap:()=>setState(()=>_tab=2)),
  ];
  return Row(children:[for(var i=0;i<entries.length;i++)Padding(
   padding:EdgeInsets.only(right:i==2?0:gap),
   child:SizedBox(width:itemWidth,height:146,child:Material(
    color:Colors.transparent,
    child:InkWell(onTap:entries[i].tap,borderRadius:BorderRadius.circular(28),child:Ink(
     padding:const EdgeInsets.all(13),
     decoration:BoxDecoration(
      gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:entries[i].colors),
      borderRadius:BorderRadius.circular(28),
      border:Border.all(color:Colors.white,width:2),
      boxShadow:const[BoxShadow(color:Color(0x332D5CA4),blurRadius:12,offset:Offset(0,5))],
     ),
     child:Row(children:[
      SizedBox(width:88,height:112,child:Image.asset(entries[i].image,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.auto_awesome,color:Colors.white,size:44))),
      const SizedBox(width:9),
      Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
       Text(entries[i].title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900,height:1.12)),
       const SizedBox(height:8),
       Text(entries[i].subtitle,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w700)),
      ])),
     ]),
    )),
   )),
  )]);
 });
 Widget _figmaRightDashboard()=>SingleChildScrollView(
  padding:const EdgeInsets.fromLTRB(8,42,20,24),
  child:Column(children:[
   Container(
    width:double.infinity,constraints:const BoxConstraints(minHeight:252),padding:const EdgeInsets.all(16),
    decoration:BoxDecoration(
     color:const Color(0xFFE5F5FF),
     borderRadius:BorderRadius.circular(27),
     border:Border.all(color:const Color(0xFFB8E3FF),width:2),
     boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:13,offset:Offset(0,5))],
    ),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Row(children:[
      ClipOval(child:Image.asset('assets/images/avatar_boy.png',width:62,height:62,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const CircleAvatar(radius:31,child:Icon(Icons.face_rounded)))),
      const SizedBox(width:11),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       const Text('Мой профиль',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF0A1F6B))),
       Text('$_class класс',style:const TextStyle(fontSize:14,fontWeight:FontWeight.w700,color:Color(0xFF183D7A))),
      ])),
     ]),
     const SizedBox(height:18),
     Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
      const Text('Мои звёзды',style:TextStyle(fontSize:13,fontWeight:FontWeight.w800,color:Color(0xFF183D7A))),
      Text('⭐ ${SaveManager.instance.stars}',style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF0A1F6B))),
     ]),
     const SizedBox(height:10),
     Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
      const Text('На повторение',style:TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:Color(0xFF526C91))),
      Text('${SaveManager.instance.mistakes.length}',style:const TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:Color(0xFF0A1F6B))),
     ]),
    ]),
   ),
   const SizedBox(height:22),
   Container(
    width:double.infinity,constraints:const BoxConstraints(minHeight:300),padding:const EdgeInsets.fromLTRB(16,18,16,16),
    decoration:BoxDecoration(
     color:const Color(0xFFE5F5FF),borderRadius:BorderRadius.circular(27),
     border:Border.all(color:const Color(0xFFB8E3FF),width:2),
     boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:13,offset:Offset(0,5))],
    ),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const Text('Твоя учебная активность',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:Color(0xFF0A1F6B))),
     const SizedBox(height:16),
     _dashboardMetric(Icons.menu_book_rounded,'Предметы для $_class класса','${subjects.where((subject)=>subject.isAvailableFor(_class)).length}'),
     const SizedBox(height:12),
     _dashboardMetric(Icons.stars_rounded,'Заработано звёзд','${SaveManager.instance.stars}'),
     const SizedBox(height:12),
     _dashboardMetric(Icons.replay_rounded,'Задания на повторение','${SaveManager.instance.mistakes.length}'),
     const SizedBox(height:18),
     SizedBox(width:double.infinity,child:FilledButton.icon(
      onPressed:_startLearning,
      icon:const Icon(Icons.play_arrow_rounded),
      label:const Text('Продолжить обучение'),
     )),
     const SizedBox(height:8),
     SizedBox(width:double.infinity,child:OutlinedButton.icon(
      onPressed:()=>setState(()=>_tab=3),
      icon:const Icon(Icons.refresh_rounded),
      label:const Text('Повторить ошибки'),
     )),
    ]),
   ),
   const SizedBox(height:20),
   Container(
    width:double.infinity,constraints:const BoxConstraints(minHeight:228),
    decoration:BoxDecoration(color:const Color(0xFFE5F5FF),borderRadius:BorderRadius.circular(27),border:Border.all(color:const Color(0xFFB8E3FF),width:2),boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:13,offset:Offset(0,5))]),
    child:Column(children:[
     SizedBox(height:130,child:Padding(padding:const EdgeInsets.all(8),child:Image.asset('assets/images/mascot_cat.png',fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.pets_rounded,size:72,color:Color(0xFF347BC0))))),
     Container(width:double.infinity,padding:const EdgeInsets.symmetric(vertical:12),decoration:const BoxDecoration(color:Color(0xFFEAF5FF),borderRadius:BorderRadius.vertical(bottom:Radius.circular(25))),child:const Text('Ты можешь больше!',textAlign:TextAlign.center,style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF0A1F6B)))),
    ]),
   ),
  ]),
 );
 Widget _dashboardMetric(IconData icon,String label,String value)=>Row(children:[
  Container(width:38,height:38,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(13)),child:Icon(icon,color:const Color(0xFF347BC0),size:21)),
  const SizedBox(width:10),
  Expanded(child:Text(label,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:Color(0xFF526C91)))),
  Text(value,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF0A1F6B))),
 ]);
 Widget _schoolMain(double width){
  final available=subjects.where((s)=>s.isAvailableFor(_class)).toList();
  final compact=width<560;
  final contentWidth=width-(compact?28.0:44.0);
  // Start the two-column welcome/hero composition earlier on landscape tablets.
  // The old 900px threshold left 10-inch tablets in a tall phone-style layout
  // even when there was enough room for the approved side-by-side design.
  final desktopComposition=contentWidth>=760;
  final sideWidth=desktopComposition?(contentWidth*.34).clamp(270.0,330.0).toDouble():0.0;
  return SingleChildScrollView(
   padding:EdgeInsets.fromLTRB(compact?14:22,compact?12:16,compact?14:22,28),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    if(desktopComposition)
     Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
      SizedBox(width:sideWidth,child:_welcomePanel()),
      const SizedBox(width:14),
      Expanded(child:_hero(contentWidth-sideWidth-14,showGreeting:false)),
     ])
    else
     _hero(width),
    if(!desktopComposition && (compact || width < 1050))...[const SizedBox(height:12),_heroStats()],
    const SizedBox(height:20),
    Row(children:[
     const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Открой свой предмет',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),
      SizedBox(height:3),
      Text('Учись, исследуй и собирай свои достижения',style:TextStyle(fontSize:11,color:Color(0xFF71829B),fontWeight:FontWeight.w600)),
     ])),
     Container(
      padding:EdgeInsets.symmetric(horizontal:compact?5:10,vertical:compact?1:3),
      decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFDCE7F5))),
      child:DropdownButton<int>(
       value:_class,underline:const SizedBox.shrink(),borderRadius:BorderRadius.circular(16),
       icon:const Icon(Icons.keyboard_arrow_down_rounded,color:Color(0xFF367EC7)),
       style:TextStyle(fontSize:compact?12:14,fontWeight:FontWeight.w700,color:const Color(0xFF263746)),
       items:[for(int i=1;i<=11;i++)DropdownMenuItem(value:i,child:Text('$i класс'))],
       onChanged:(v)async{if(v!=null){await SaveManager.instance.setSchoolClass(v);if(mounted)setState(()=>_class=v);}},
      ),
     ),
    ]),
    const SizedBox(height:14),
    AdaptiveSubjectGrid(
     subjects:available,
     onSubjectTap:(subject)=>_open(SubjectScreen(subject:subject,schoolClass:_class)),
    ),
    const SizedBox(height:18),
    _olympiadBanner(),
    const SizedBox(height:13),
    _featureCards(),
    if(width<AppBreakpoints.desktop)...[
     const SizedBox(height:16),
     _compactDashboard(width),
    ],
   ]),
  );
 }
 Widget _welcomePanel()=>Container(
  constraints:const BoxConstraints(minHeight:142),
  width:double.infinity,
  padding:const EdgeInsets.fromLTRB(20,17,18,14),
  decoration:BoxDecoration(
   color:const Color(0xFFE5F5FF),
   borderRadius:BorderRadius.circular(28),
   border:Border.all(color:const Color(0xFFB8E3FF),width:1.8),
   boxShadow:const[BoxShadow(color:Color(0x33052980),blurRadius:13,offset:Offset(0,5))],
  ),
  child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
   Row(children:[const Expanded(child:Text('Привет, Знайка!',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:26,fontWeight:FontWeight.w900,color:Color(0xFF0A1F6B)))),const SizedBox(width:7),Image.asset('assets/images/logo_book.png',width:42,height:42,fit:BoxFit.contain)],),
   const SizedBox(height:8),
   const Text('Сегодня отличный день для новых открытий!',maxLines:3,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:15,height:1.25,fontWeight:FontWeight.w800,color:Color(0xFF183D7A))),
  ]),
 );
 Widget _rightDashboard()=>SingleChildScrollView(
  padding:const EdgeInsets.fromLTRB(8,14,20,24),
  child:Column(children:[
   Container(
    width:double.infinity,padding:const EdgeInsets.all(17),
    decoration:BoxDecoration(
     gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFFFFFFF),Color(0xFFEAF4FF)]),
     borderRadius:BorderRadius.circular(25),
     border:Border.all(color:const Color(0xFFDCEBFA)),
     boxShadow:const[BoxShadow(color:Color(0x1A345B91),blurRadius:17,offset:Offset(0,6))],
    ),
    child:Column(children:[
     Container(
      width:82,height:82,
      decoration:BoxDecoration(
       shape:BoxShape.circle,
       gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFFFF0C9),Color(0xFFFFD98B)]),
       border:Border.all(color:Colors.white,width:3),
       boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:12,offset:Offset(0,4))],
      ),
      child:ClipOval(child:Image.asset('assets/images/avatar_boy.png',fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.face_rounded,color:Color(0xFFB97828),size:43))),
     ),
     const SizedBox(height:9),
     const Text('Мой профиль',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     Text('$_class класс • Знайка',style:const TextStyle(fontSize:11,color:Color(0xFF71829B),fontWeight:FontWeight.w700)),
     const SizedBox(height:14),
     Container(
      padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),
      decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFE4EDF7))),
      child:Row(children:[
       const Icon(Icons.stars_rounded,color:Color(0xFFFFB82E),size:27),
       const SizedBox(width:7),
       const Expanded(child:Text('Мои звёзды',style:TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:Color(0xFF375575)))),
       Text('${SaveManager.instance.stars}',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF244B7D))),
      ]),
     ),
    ]),
   ),
   const SizedBox(height:13),
   Container(
    width:double.infinity,padding:const EdgeInsets.all(17),
    decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(25),border:Border.all(color:const Color(0xFFE1EAF6)),boxShadow:const[BoxShadow(color:Color(0x14345B91),blurRadius:15,offset:Offset(0,5))]),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const Text('Твоя активность',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     const SizedBox(height:5),
     const Text('Здесь только сохранённые результаты',style:TextStyle(fontSize:10,fontWeight:FontWeight.w600,color:Color(0xFF8494AA))),
     const SizedBox(height:13),
     _activityMetric(Icons.stars_rounded,'Заработано звёзд',SaveManager.instance.stars.toString(),const Color(0xFFFFB82E)),
     const SizedBox(height:9),
     _activityMetric(Icons.replay_rounded,'Заданий на повторение',SaveManager.instance.mistakes.length.toString(),const Color(0xFF4C9BE8)),
    ]),
   ),
   const SizedBox(height:13),
   Container(
    width:double.infinity,padding:const EdgeInsets.all(16),
    decoration:BoxDecoration(color:Colors.white.withOpacity(.96),borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0xFFE1EAF6)),boxShadow:const[BoxShadow(color:Color(0x14345B91),blurRadius:15,offset:Offset(0,5))]),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const Text('Быстрый доступ',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     const SizedBox(height:10),
     _quickAction('Олимпиады','Проверь свои знания',Icons.emoji_events_rounded,const Color(0xFF9460D8),()=>setState(()=>_tab=1)),
     const SizedBox(height:8),
     _quickAction('Игры','Учись в игровом мире',Icons.sports_esports_rounded,const Color(0xFF22A77B),()=>setState(()=>_tab=2)),
     const SizedBox(height:8),
     _quickAction('Работа над ошибками','Повтори сложные задания',Icons.auto_fix_high_rounded,const Color(0xFFE39A35),()=>setState(()=>_tab=3)),
    ]),
   ),
   const SizedBox(height:13),
   Container(
    width:double.infinity,padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFFFF2CF),Color(0xFFFFE3A0)]),borderRadius:BorderRadius.circular(24),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x1F9A6B24),blurRadius:12,offset:Offset(0,5))]),
    child:Row(children:[
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Ты молодец!',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF8B5715))),
      const SizedBox(height:4),
      const Text('Каждый новый шаг открывает новые возможности',style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:Color(0xFF946B31))),
     ])),
     Image.asset('assets/images/mascot_cat.png',width:82,height:82,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const SizedBox(width:82,height:82)),
    ]),
   ),
  ]),
 );
 Widget _compactDashboard(double width){
  final columns=width>=AppBreakpoints.tablet?3:2;
  final gap=8.0;
  final itemWidth=(width- (columns-1)*gap).clamp(120.0,900.0)/columns;
  return Container(
   width:double.infinity,
   padding:EdgeInsets.all(width<560?13:17),
   decoration:BoxDecoration(
    color:Colors.white.withOpacity(.96),
    borderRadius:BorderRadius.circular(25),
    border:Border.all(color:const Color(0xFFDCE9F8)),
    boxShadow:const[BoxShadow(color:Color(0x18345B91),blurRadius:16,offset:Offset(0,6))],
   ),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Row(children:[
     Container(
      width:width<560?52:62,height:width<560?52:62,
      decoration:BoxDecoration(
       shape:BoxShape.circle,
       gradient:const LinearGradient(colors:[Color(0xFFFFF0C9),Color(0xFFFFD98B)]),
       border:Border.all(color:Colors.white,width:3),
       boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:9,offset:Offset(0,3))],
      ),
      child:ClipOval(child:Image.asset('assets/images/avatar_boy.png',fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.face_rounded,color:Color(0xFFB97828),size:30))),
     ),
     const SizedBox(width:12),
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Мой профиль',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
      Text('$_class класс • Знайка',style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:Color(0xFF71829B))),
      const SizedBox(height:4),
      Text('⭐ ${SaveManager.instance.stars} звёзд',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900,color:Color(0xFF94651D))),
     ])),
     Container(
      padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),
      decoration:BoxDecoration(color:const Color(0xFFEAF4FF),borderRadius:BorderRadius.circular(14)),
      child:const Icon(Icons.person_rounded,color:Color(0xFF347BC0),size:21),
     ),
    ]),
    const SizedBox(height:14),
    Wrap(spacing:gap,runSpacing:gap,children:[
     SizedBox(width:itemWidth,child:_activityMetric(Icons.stars_rounded,'Звёзды',SaveManager.instance.stars.toString(),const Color(0xFFFFB82E))),
     SizedBox(width:itemWidth,child:_activityMetric(Icons.replay_rounded,'На повторение',SaveManager.instance.mistakes.length.toString(),const Color(0xFF4C9BE8))),
    ]),
    const SizedBox(height:16),
    const Text('Быстрый доступ',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
    const SizedBox(height:10),
    Wrap(spacing:gap,runSpacing:gap,children:[
     SizedBox(width:itemWidth,child:_quickAction('Олимпиады','Проверь знания',Icons.emoji_events_rounded,const Color(0xFF9460D8),()=>setState(()=>_tab=1))),
     SizedBox(width:itemWidth,child:_quickAction('Игры','Учись играя',Icons.sports_esports_rounded,const Color(0xFF22A77B),()=>setState(()=>_tab=2))),
     SizedBox(width:itemWidth,child:_quickAction('Мои ошибки','Повтори задания',Icons.auto_fix_high_rounded,const Color(0xFFE39A35),()=>setState(()=>_tab=3))),
    ]),
   ]),
  );
 }
 Widget _activityMetric(IconData icon,String label,String value,Color accent)=>Row(children:[
  Container(width:37,height:37,decoration:BoxDecoration(color:accent.withOpacity(.14),borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:accent,size:22)),
  const SizedBox(width:10),
  Expanded(child:Text(label,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:Color(0xFF536B89)))),
  Text(value,style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF244B7D))),
 ]);
 Widget _quickAction(String title,String subtitle,IconData icon,Color accent,VoidCallback onTap)=>Material(
  color:Colors.transparent,
  child:InkWell(
   borderRadius:BorderRadius.circular(16),
   onTap:onTap,
   child:Ink(
    padding:const EdgeInsets.symmetric(horizontal:10,vertical:10),
    decoration:BoxDecoration(color:accent.withOpacity(.08),borderRadius:BorderRadius.circular(16),border:Border.all(color:accent.withOpacity(.16))),
    child:Row(children:[
     Container(width:37,height:37,decoration:BoxDecoration(color:accent.withOpacity(.16),borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:accent,size:21)),
     const SizedBox(width:9),
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(title,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w900,color:Color(0xFF24466F))),
      Text(subtitle,style:const TextStyle(fontSize:9,fontWeight:FontWeight.w600,color:Color(0xFF788BA5))),
     ])),
     const Icon(Icons.chevron_right_rounded,color:Color(0xFF7891B1),size:20),
    ]),
   ),
  ),
 );
 Widget _featureCards()=>LayoutBuilder(builder:(context,c){
  final compact=c.maxWidth<560;
  final cards=<Widget>[
   _featureCard('Олимпиады и соревнования','Покажи свои знания!','assets/images/banner_cup.png',[const Color(0xFF9B4DE8),const Color(0xFF5424B9)],()=>setState(()=>_tab=1)),
   _featureCard('Игровые задания','Учись, играя!','assets/images/banner_gamepad.png',[const Color(0xFF24C77A),const Color(0xFF078A68)],()=>setState(()=>_tab=2)),
   _featureCard('Развивающие игры','Весело и полезно!','assets/images/banner_chest.png',[const Color(0xFFFFA51E),const Color(0xFFE66B13)],()=>setState(()=>_tab=2)),
  ];
  return compact?Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[for(var i=0;i<cards.length;i++)Padding(padding:EdgeInsets.only(bottom:i==cards.length-1?0:10),child:cards[i])]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[for(var i=0;i<cards.length;i++)Expanded(child:Padding(padding:EdgeInsets.only(right:i==cards.length-1?0:10),child:cards[i]))]);
 });
 Widget _featureCard(String title,String subtitle,String artwork,List<Color> colors,VoidCallback onTap)=>Material(
  color:Colors.transparent,
  child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(23),child:Ink(
   padding:const EdgeInsets.all(15),
   decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:colors),borderRadius:BorderRadius.circular(23),boxShadow:const[BoxShadow(color:Color(0x283D4D9A),blurRadius:13,offset:Offset(0,6))]),
   child:Row(children:[
    Container(width:58,height:58,padding:const EdgeInsets.all(2),decoration:BoxDecoration(color:Colors.white.withOpacity(.18),borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white.withOpacity(.25))),child:Image.asset(artwork,fit:BoxFit.contain,filterQuality:FilterQuality.high)),
    const SizedBox(width:11),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text(title,style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w900)),
     const SizedBox(height:3),
     Text(subtitle,style:TextStyle(color:Colors.white.withOpacity(.9),fontSize:10,fontWeight:FontWeight.w600)),
    ])),
    const Icon(Icons.arrow_forward_rounded,color:Colors.white,size:19),
   ]),
  )),
 );
 Widget _olympiadBanner()=>Material(
  color:Colors.transparent,
  child:InkWell(
   key:const ValueKey('home-olympiad-banner'),
   borderRadius:BorderRadius.circular(26),
   onTap:()=>setState(()=>_tab=1),
   child:Ink(
    decoration:BoxDecoration(
     gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF173C78),Color(0xFF286CC0),Color(0xFF684DC4)]),
     borderRadius:BorderRadius.circular(26),
     boxShadow:const[BoxShadow(color:Color(0x332D5CA4),blurRadius:17,offset:Offset(0,8))],
    ),
    child:Stack(children:[
     Positioned(right:-12,top:-28,child:Icon(Icons.emoji_events_rounded,size:150,color:Colors.white.withOpacity(.10))),
     Padding(
      padding:const EdgeInsets.all(19),
      child:Row(children:[
       Container(
        width:58,height:58,
        decoration:BoxDecoration(color:Colors.white.withOpacity(.16),borderRadius:BorderRadius.circular(19),border:Border.all(color:Colors.white.withOpacity(.22))),
        child:Padding(padding:const EdgeInsets.all(3),child:Image.asset('assets/images/banner_cup.png',fit:BoxFit.contain,filterQuality:FilterQuality.high)),
       ),
       const SizedBox(width:14),
       const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Олимпиады и соревнования',style:TextStyle(color:Colors.white,fontSize:16,fontWeight:FontWeight.w900)),
        SizedBox(height:5),
        Text('Проверь свои знания и попробуй решить задачи повышенной сложности',style:TextStyle(color:Color(0xFFE4EDFF),fontSize:11.5,fontWeight:FontWeight.w600,height:1.25)),
       ])),
       const SizedBox(width:8),
       const Icon(Icons.arrow_forward_rounded,color:Colors.white,size:23),
      ]),
     ),
    ]),
   ),
  ),
 );
 Widget _progressCard()=>ClayCard(
  padding:const EdgeInsets.all(ZnaykaTokens.space16),
  radius:ZnaykaTokens.radiusLarge,
  depth:6,
  animate:false,
  child:Row(children:[
   Container(
    width:48,height:48,
    decoration:BoxDecoration(
     color:const Color(0xFFEAF4FF),
     borderRadius:BorderRadius.circular(ZnaykaTokens.radiusMedium),
    ),
    child:const Icon(Icons.insights_rounded,color:ZnaykaTokens.brandBlue,size:27),
   ),
   const SizedBox(width:ZnaykaTokens.space12),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Твои достижения',style:TextStyle(fontWeight:FontWeight.w900,fontSize:15,color:ZnaykaTokens.textPrimary)),
    const SizedBox(height:ZnaykaTokens.space4),
    Text('${SaveManager.instance.stars} звёзд  •  $_class класс',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12,color:ZnaykaTokens.textSecondary)),
   ])),
   const Icon(Icons.chevron_right_rounded,color:ZnaykaTokens.textSecondary,size:25),
  ]),
 );
 Widget _hero(double width,{bool showGreeting=true}){
  final compact=width<560;
  final landscape=MediaQuery.orientationOf(context)==Orientation.landscape;
  final screenHeight=MediaQuery.sizeOf(context).height;
  final heroHeight=landscape
   ?(screenHeight*.34).clamp(112.0,240.0).toDouble()
   :(compact?300.0:(width>=560?432.0:380.0));
  final younger=_class<=7;
  final title=younger?'Привет, Знайка!':_class<=9?'Твоя территория знаний':'Персональный учебный центр';
  final subtitle=younger?'Сегодня отличный день для новых открытий! 🚀':_class<=9?'Исследуй темы, тренируйся и достигай целей':'Планируй подготовку и отслеживай результат';
  return Container(
   height:heroHeight,
   decoration:BoxDecoration(
    borderRadius:BorderRadius.circular(30),
    border:Border.all(color:Colors.white,width:2),
    boxShadow:const[BoxShadow(color:Color(0x44306AC2),blurRadius:24,offset:Offset(0,10))],
    gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF1688F4),Color(0xFF376EEB),Color(0xFF7A5BE8)]),
   ),
   child:ClipRRect(
    borderRadius:BorderRadius.circular(28),
    child:Stack(children:[
     Positioned.fill(
      child:younger
       ?Image.asset(
        'assets/images/bg_sky.png',
        fit:BoxFit.cover,
        alignment:Alignment.centerRight,
        filterQuality:FilterQuality.high,
        errorBuilder:(_,__,___)=>CustomPaint(painter:_ZnaykaSkyPainter()),
       )
       :CustomPaint(painter:_ZnaykaSkyPainter()),
     ),
     Positioned.fill(
      child:DecoratedBox(
       decoration:BoxDecoration(
        gradient:LinearGradient(
         begin:Alignment.centerLeft,end:Alignment.centerRight,
         colors:[const Color(0x66305EB8),Colors.transparent,Colors.transparent],
         stops:const[0,.48,1],
        ),
       ),
      ),
     ),
     if(younger)
      Positioned(
       right:compact?-12:-8,
       bottom:compact?-8:-12,
       width:compact?(landscape?heroHeight*1.12:205):width<760?280:350,
       height:compact?(landscape?heroHeight*1.12:205):width<760?300:heroHeight+18,
       child:IgnorePointer(
        child:Image.asset(
         'assets/images/mascot_boy_robot.png',
         fit:BoxFit.contain,
         alignment:Alignment.bottomRight,
         filterQuality:FilterQuality.high,
         errorBuilder:(_,__,___)=>const SizedBox.shrink(),
        ),
       ),
      ),
     if(showGreeting)Positioned(left:compact?13:22,top:compact?14:20,right:compact?118:width<760?170:220,
      child:Container(
       padding:EdgeInsets.symmetric(horizontal:compact?13:18,vertical:compact?12:16),
       decoration:BoxDecoration(color:Colors.white.withOpacity(.94),borderRadius:BorderRadius.circular(23),border:Border.all(color:Colors.white,width:1.5),boxShadow:const[BoxShadow(color:Color(0x30304C83),blurRadius:14,offset:Offset(0,5))]),
       child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(title,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?18:25,fontWeight:FontWeight.w900,color:const Color(0xFF123A80),height:1.1)),
        const SizedBox(height:6),
        Text(subtitle,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?11:14,fontWeight:FontWeight.w800,color:const Color(0xFF183D7A),height:1.25)),
       ]),
      )),
     Positioned(left:compact?13:22,bottom:compact?14:22,
      child:Material(
       color:Colors.transparent,
       child:InkWell(
        borderRadius:BorderRadius.circular(30),
        onTap:_startLearning,
        child:Ink(
         padding:EdgeInsets.symmetric(horizontal:compact?15:22,vertical:compact?11:14),
         decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFC52F),Color(0xFFFF8517)]),borderRadius:BorderRadius.circular(30),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x663C4B8A),blurRadius:12,offset:Offset(0,5))]),
         child:Row(mainAxisSize:MainAxisSize.min,children:[
          Icon(Icons.play_circle_fill_rounded,color:Colors.white,size:compact?22:27),
          const SizedBox(width:8),
          Text('Начать обучение',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:compact?12:15)),
          const SizedBox(width:6),const Icon(Icons.arrow_forward_rounded,color:Colors.white,size:18),
         ]),
        ),
       ),
      )),
     if(!compact)Positioned(right:16,top:15,child:Container(
      padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),
      decoration:BoxDecoration(color:Colors.white.withOpacity(.9),borderRadius:BorderRadius.circular(17)),
      child:Column(children:[
       Text('$_class',style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:Color(0xFF164B9A))),
       const Text('КЛАСС',style:TextStyle(fontSize:8,fontWeight:FontWeight.w900,color:Color(0xFF5476A8),letterSpacing:1)),
      ]),
     )),
     Positioned(right:compact?9:18,bottom:compact?8:13,child:Icon(Icons.auto_awesome_rounded,color:Colors.white.withOpacity(.8),size:compact?22:32)),
    ]),
   ),
  );
 }
 Widget _heroStats()=>Row(children:[
  Expanded(child:_stat('⭐','Накоплено звёзд',SaveManager.instance.stars.toString())),
  const SizedBox(width:10),
  Expanded(child:_stat('🎓','Твой класс','$_class класс')),
 ]);
 Widget _stat(String icon,String title,String value,{double? width})=>Container(
  width:width,
  padding:const EdgeInsets.symmetric(horizontal:10,vertical:9),
  decoration:BoxDecoration(color:Colors.white.withOpacity(.96),borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFE4EDF7)),boxShadow:const[BoxShadow(color:Color(0x223A5F94),blurRadius:9,offset:Offset(0,3))]),
  child:Row(children:[
   Text(icon,style:const TextStyle(fontSize:20)),
   const SizedBox(width:7),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:9,fontWeight:FontWeight.w800,color:Color(0xFF6D7F98))),
    Text(value,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w900,color:Color(0xFF1D3F6C))),
   ])),
  ]),
 );
}

class _ZnaykaWorldBackgroundPainter extends CustomPainter {
 const _ZnaykaWorldBackgroundPainter();

 @override
 void paint(Canvas canvas,Size size){
  final w=size.width,h=size.height;
  final hillBack=Paint()..shader=const LinearGradient(
   begin:Alignment.topCenter,end:Alignment.bottomCenter,
   colors:[Color(0x668FC8EF),Color(0x338BC9B5)],
  ).createShader(Rect.fromLTWH(0,h*.66,w,h*.34));
  final hillFront=Paint()..shader=const LinearGradient(
   begin:Alignment.topCenter,end:Alignment.bottomCenter,
   colors:[Color(0x5589D6B0),Color(0x3381BFA8)],
  ).createShader(Rect.fromLTWH(0,h*.78,w,h*.22));
  final back=Path()
   ..moveTo(0,h*.82)
   ..cubicTo(w*.18,h*.62,w*.30,h*.76,w*.48,h*.70)
   ..cubicTo(w*.67,h*.62,w*.83,h*.77,w,h*.65)
   ..lineTo(w,h)..lineTo(0,h)..close();
  final front=Path()
   ..moveTo(0,h*.91)
   ..cubicTo(w*.20,h*.76,w*.34,h*.91,w*.55,h*.83)
   ..cubicTo(w*.75,h*.75,w*.87,h*.89,w,h*.80)
   ..lineTo(w,h)..lineTo(0,h)..close();
  canvas.drawPath(back,hillBack);
  canvas.drawPath(front,hillFront);
  final cloud=Paint()..color=const Color(0x55FFFFFF);
  for(final p in <Offset>[
   Offset(w*.12,h*.18),Offset(w*.73,h*.12),Offset(w*.91,h*.40),
   Offset(w*.42,h*.34),
  ]){
   final r=w<600?12.0:20.0;
   canvas.drawCircle(p, r, cloud);
   canvas.drawCircle(p+Offset(r*.85,-r*.25),r*1.12,cloud);
   canvas.drawCircle(p+Offset(r*1.8,0),r*.9,cloud);
  }
  final island=Paint()..color=const Color(0x4478B9E8);
  final islandEdge=Paint()..color=const Color(0x5577A6D8);
  for(final p in <Offset>[Offset(w*.13,h*.57),Offset(w*.88,h*.56)]){
   canvas.drawOval(Rect.fromCenter(center:p,width:w*.11,height:h*.025),islandEdge);
   final rock=Path()
    ..moveTo(p.dx-w*.045,p.dy)
    ..lineTo(p.dx-w*.025,p.dy+h*.025)
    ..lineTo(p.dx,p.dy+h*.065)
    ..lineTo(p.dx+w*.026,p.dy+h*.025)
    ..lineTo(p.dx+w*.045,p.dy)
    ..close();
   canvas.drawPath(rock,island);
  }
  final sparkle=Paint()..color=const Color(0x667BA8D8);
  for(final p in <Offset>[
   Offset(w*.24,h*.28),Offset(w*.59,h*.18),Offset(w*.81,h*.72),
   Offset(w*.37,h*.58),Offset(w*.94,h*.25),
  ]){
   canvas.drawCircle(p,2.2,sparkle);
  }
 }
 @override
 bool shouldRepaint(covariant _ZnaykaWorldBackgroundPainter oldDelegate)=>false;
}

class _ZnaykaSkyPainter extends CustomPainter {
 @override
 void paint(Canvas canvas,Size size){
  // Floating islands and a distant fairytale castle echo the approved Znayka world.
  final islandTop=Paint()..color=const Color(0xFF83DDAA);
  final islandSide=Paint()..shader=const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFF65A9E8),Color(0xFF4569B9)]).createShader(Rect.fromLTWH(0,0,size.width,size.height));
  void island(double x,double y,double w,double h){
   final top=Path()..moveTo(x-w*.5,y)..quadraticBezierTo(x,y-h*.34,x+w*.5,y)..lineTo(x+w*.31,y+h*.18)..lineTo(x,y+h)..lineTo(x-w*.31,y+h*.18)..close();
   canvas.drawPath(top,islandSide);
   canvas.drawOval(Rect.fromCenter(center:Offset(x,y),width:w,height:h*.35),islandTop);
   canvas.drawCircle(Offset(x-w*.22,y-h*.04),h*.07,Paint()..color=const Color(0xFFFFE08A));
  }
  island(size.width*.17,size.height*.60,size.width*.20,size.height*.20);
  island(size.width*.83,size.height*.64,size.width*.17,size.height*.18);
  final castle=Paint()..color=const Color(0x99FFF0D5);
  final castleEdge=Paint()..color=const Color(0x88FFFFFF)..style=PaintingStyle.stroke..strokeWidth=1.4;
  final cx=size.width*.69, cy=size.height*.36;
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx-size.width*.085,cy-size.height*.19,size.width*.17,size.height*.22),const Radius.circular(5)),castle);
  for(var i=0;i<3;i++){
   final tx=cx-size.width*.075+i*size.width*.055;
    final towerExtra = i == 1 ? .10 : 0.0;
    canvas.drawRect(Rect.fromLTWH(tx,cy-size.height*(.30+towerExtra),size.width*.035,size.height*(.31+towerExtra)),castle);
    final roof=Path()..moveTo(tx-size.width*.008,cy-size.height*(.30+towerExtra))..lineTo(tx+size.width*.0175,cy-size.height*(.39+towerExtra))..lineTo(tx+size.width*.043,cy-size.height*(.30+towerExtra))..close();
   canvas.drawPath(roof,Paint()..color=const Color(0xFFFFD78B));
  }
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx-size.width*.012,cy-size.height*.10,size.width*.024,size.height*.13),const Radius.circular(12)),Paint()..color=const Color(0xFF7A91D8));
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(cx-size.width*.085,cy-size.height*.19,size.width*.17,size.height*.22),const Radius.circular(5)),castleEdge);
  final cloud=Paint()..color=const Color(0x55FFFFFF);
  for(final p in <Offset>[Offset(size.width*.12,size.height*.83),Offset(size.width*.43,size.height*.90),Offset(size.width*.88,size.height*.86)]){
   canvas.drawCircle(p, size.width*.045, cloud);
   canvas.drawCircle(p+Offset(size.width*.035,-size.width*.012),size.width*.052,cloud);
   canvas.drawCircle(p+Offset(size.width*.075,0),size.width*.04,cloud);
  }
  final glow=Paint()..shader=const RadialGradient(colors:[Color(0x66FFFFFF),Color(0x00FFFFFF)]).createShader(Rect.fromCircle(center:Offset(size.width*.78,size.height*.22),radius:size.width*.34));
  canvas.drawCircle(Offset(size.width*.78,size.height*.22),size.width*.34,glow);
  final star=Paint()..color=const Color(0xCCFFFFFF);
  final points=<Offset>[
   Offset(size.width*.08,size.height*.18),Offset(size.width*.42,size.height*.12),
   Offset(size.width*.62,size.height*.30),Offset(size.width*.91,size.height*.44),
   Offset(size.width*.52,size.height*.78),Offset(size.width*.12,size.height*.72),
   Offset(size.width*.72,size.height*.88),Offset(size.width*.31,size.height*.42),
  ];
  for(var i=0;i<points.length;i++){
   final p=points[i];final r=i.isEven?2.8:1.8;
   canvas.drawCircle(p,r,star);
   if(i%3==0){
    final shine=Paint()..color=const Color(0x77FFFFFF)..strokeWidth=1.2;
    canvas.drawLine(Offset(p.dx-r*2.2,p.dy),Offset(p.dx+r*2.2,p.dy),shine);
    canvas.drawLine(Offset(p.dx,p.dy-r*2.2),Offset(p.dx,p.dy+r*2.2),shine);
   }
  }
  final planet=Paint()..color=const Color(0x55FFC8F2);
  canvas.drawCircle(Offset(size.width*.88,size.height*.17),size.height*.055,planet);
  final orbit=Paint()..color=const Color(0x88FFFFFF)..style=PaintingStyle.stroke..strokeWidth=2;
  canvas.drawOval(Rect.fromCenter(center:Offset(size.width*.88,size.height*.17),width:size.height*.20,height:size.height*.065),orbit);
 }
 @override
 bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}


class _ZnaykaRobot extends StatefulWidget {
 const _ZnaykaRobot();

 @override
 State<_ZnaykaRobot> createState() => _ZnaykaRobotState();
}

class _ZnaykaRobotState extends State<_ZnaykaRobot>
    with SingleTickerProviderStateMixin {
 late final AnimationController _floatController;
 late final Animation<double> _float;

 @override
 void initState() {
  super.initState();
  _floatController = AnimationController(
   vsync: this,
   duration: const Duration(milliseconds: 1900),
  )..forward();
  // A finite entrance float keeps widget tests and route transitions settleable.
  _float = TweenSequence<double>([
   TweenSequenceItem(
    tween: Tween<double>(begin: 0, end: -5).chain(
     CurveTween(curve: Curves.easeInOutSine),
    ),
    weight: 1,
   ),
   TweenSequenceItem(
    tween: Tween<double>(begin: -5, end: 4).chain(
     CurveTween(curve: Curves.easeInOutSine),
    ),
    weight: 1,
   ),
   TweenSequenceItem(
    tween: Tween<double>(begin: 4, end: 0).chain(
     CurveTween(curve: Curves.easeInOutSine),
    ),
    weight: 1,
   ),
  ]).animate(_floatController);
 }

 @override
 void dispose() {
  _floatController.dispose();
  super.dispose();
 }

 @override
 Widget build(BuildContext context) => AnimatedBuilder(
  animation: _float,
  builder: (context, child) => Transform.translate(
   offset: Offset(0, _float.value),
   child: Transform.rotate(
    angle: _float.value * .003,
    child: child,
   ),
  ),
  child: Stack(alignment: Alignment.center, children: [
   Positioned(
    top: 0,
    child: Container(
     width: 5,
     height: 18,
     decoration: BoxDecoration(
      color: const Color(0xFFBDEBFF),
      borderRadius: BorderRadius.circular(4),
     ),
    ),
   ),
   Positioned(
    top: 15,
    child: Container(
     width: 82,
     height: 68,
     decoration: BoxDecoration(
      gradient: const LinearGradient(
       colors: [Color(0xFFFFFFFF), Color(0xFFB7DFFF)],
      ),
      borderRadius: BorderRadius.circular(25),
      border: Border.all(color: const Color(0xFF67B8F4), width: 3),
      boxShadow: const [
       BoxShadow(
        color: Color(0x55315EA0),
        blurRadius: 12,
        offset: Offset(0, 6),
       ),
      ],
     ),
     child: Center(
      child: Container(
       width: 62,
       height: 42,
       decoration: BoxDecoration(
        color: const Color(0xFF071C4A),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0xFF20BFFF), blurRadius: 8)],
       ),
       child: const Center(
        child: Text(
         '⌣  ⌣',
         style: TextStyle(
          color: Color(0xFF42E7FF),
          fontSize: 17,
          fontWeight: FontWeight.w900,
         ),
        ),
       ),
      ),
     ),
    ),
   ),
   Positioned(
    top: 77,
    child: Container(
     width: 68,
     height: 76,
     decoration: BoxDecoration(
      gradient: const LinearGradient(
       colors: [Color(0xFFFFFFFF), Color(0xFF9CCDF6)],
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xFF68B7F1), width: 2),
      boxShadow: const [
       BoxShadow(
        color: Color(0x55315EA0),
        blurRadius: 10,
        offset: Offset(0, 5),
       ),
      ],
     ),
     child: const Center(
      child: Text(
       'Z',
       style: TextStyle(
        color: Color(0xFF17BDEB),
        fontSize: 29,
        fontWeight: FontWeight.w900,
       ),
      ),
     ),
    ),
   ),
   Positioned(
    left: 0,
    top: 89,
    child: Container(
     width: 14,
     height: 43,
     decoration: BoxDecoration(
      color: const Color(0xFFB8E4FF),
      borderRadius: BorderRadius.circular(10),
     ),
    ),
   ),
   Positioned(
    right: 0,
    top: 89,
    child: Container(
     width: 14,
     height: 43,
     decoration: BoxDecoration(
      color: const Color(0xFFB8E4FF),
      borderRadius: BorderRadius.circular(10),
     ),
    ),
   ),
   Positioned(
    bottom: 0,
    left: 24,
    child: Container(
     width: 14,
     height: 15,
     decoration: BoxDecoration(
      color: const Color(0xFF3A8DE1),
      borderRadius: BorderRadius.circular(7),
     ),
    ),
   ),
   Positioned(
    bottom: 0,
    right: 24,
    child: Container(
     width: 14,
     height: 15,
     decoration: BoxDecoration(
      color: const Color(0xFF3A8DE1),
      borderRadius: BorderRadius.circular(7),
     ),
    ),
   ),
  ]),
 );
}


class _QuickAccessScreen extends StatelessWidget {
 const _QuickAccessScreen();
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Быстрый доступ')),
  body:Container(
   decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFEAF5FF),Color(0xFFF3F0FF)])),
   child:GridView.count(padding:const EdgeInsets.all(18),crossAxisCount:MediaQuery.sizeOf(context).width>650?3:2,crossAxisSpacing:14,mainAxisSpacing:14,childAspectRatio:1.15,children:[
    _quickTile(context,'Избранное',Icons.favorite_rounded,_FavoritesScreen(schoolClass:SaveManager.instance.schoolClass)),
    _quickTile(context,'Олимпиады',Icons.emoji_events_rounded,OlympiadsScreen(schoolClass:SaveManager.instance.schoolClass,onClassChanged:(_){ })),
    _quickTile(context,'Экзамены',Icons.assignment_rounded,ExamsScreen(schoolClass:SaveManager.instance.schoolClass,onClassChanged:(_){ })),
    _quickTile(context,'Игры',Icons.sports_esports_rounded,const GamesScreen()),
    _quickTile(context,'Мир открытий',Icons.explore_rounded,const DiscoveryScreen()),
    _quickTile(context,'Мои ошибки',Icons.replay_rounded,const MistakesScreen()),
    _quickTile(context,'Настройки',Icons.settings_rounded,const SettingsScreen()),
   ]),
  ),
 );
 Widget _quickTile(BuildContext context,String title,IconData icon,Widget page)=>Material(
  color:Colors.white,borderRadius:BorderRadius.circular(24),elevation:4,
  child:InkWell(borderRadius:BorderRadius.circular(24),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page)),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,size:42,color:const Color(0xFF287BD0)),const SizedBox(height:10),Text(title,style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF1C3D68)))])),
 );
}

class _ProfileAchievementsScreen extends StatelessWidget {
 const _ProfileAchievementsScreen({required this.stars,required this.mistakes});
 final int stars; final int mistakes;
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Профиль и достижения')),
  body:Container(
   decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFEAF5FF),Color(0xFFF3F0FF)])),
   child:ListView(padding:const EdgeInsets.all(20),children:[
    Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(28),boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:18,offset:Offset(0,7))]),child:Column(children:[
     Image.asset('assets/images/avatar_boy.png',width:104,height:104,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.face_rounded,size:90,color:Color(0xFF347BC0))),
     const SizedBox(height:8),const Text('Мой профиль',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),
     const SizedBox(height:14),
     Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[_metric('⭐','$stars','Звёзды'),_metric('📚','$mistakes','На повторение')]),
    ])),
    const SizedBox(height:18),
    Container(padding:const EdgeInsets.all(18),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(24)),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Твои достижения',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),SizedBox(height:8),Text('Новые награды будут появляться здесь по мере прохождения уроков и игровых заданий.',style:TextStyle(color:Color(0xFF60789E),height:1.4))])),
   ]),
  ),
 );
 Widget _metric(String icon,String value,String label)=>Column(children:[Text(icon,style:const TextStyle(fontSize:28)),Text(value,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),Text(label,style:const TextStyle(fontSize:12,color:Color(0xFF60789E))) ]);
}


class _FavoritesScreen extends StatelessWidget {
 const _FavoritesScreen({required this.schoolClass});
 final int schoolClass;
 @override Widget build(BuildContext context){
  final favorites=subjects.where((subject)=>SaveManager.instance.isFavoriteSubject(subject.title)).toList();
  return Scaffold(
   appBar:AppBar(title:const Text('Избранные предметы')),
   body:Container(
    decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFEAF5FF),Color(0xFFF3F0FF)])),
    child:favorites.isEmpty
     ?Center(child:Padding(padding:const EdgeInsets.all(24),child:Container(padding:const EdgeInsets.all(24),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(28),boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:18,offset:Offset(0,7))]),child:const Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.favorite_border_rounded,size:58,color:Color(0xFFE8799B)),SizedBox(height:12),Text('Пока нет избранных предметов',textAlign:TextAlign.center,style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),SizedBox(height:8),Text('Открой предмет и нажми на сердечко вверху, чтобы добавить его сюда.',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF60789E),height:1.4))]))))
     :ListView.separated(
      padding:const EdgeInsets.all(18),
      itemCount:favorites.length,
      separatorBuilder:(_,__)=>const SizedBox(height:12),
      itemBuilder:(context,index){
       final subject=favorites[index];
       return Material(color:Colors.white,borderRadius:BorderRadius.circular(24),elevation:4,child:InkWell(borderRadius:BorderRadius.circular(24),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>SubjectScreen(subject:subject,schoolClass:schoolClass))),child:Padding(padding:const EdgeInsets.all(16),child:Row(children:[Container(width:58,height:58,decoration:BoxDecoration(color:subject.color.withOpacity(.16),borderRadius:BorderRadius.circular(18)),child:Icon(subject.icon,color:subject.color,size:31)),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(subject.title,style:const TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),const SizedBox(height:4),Text(subject.description,style:const TextStyle(fontSize:12,color:Color(0xFF60789E)))])),const Icon(Icons.arrow_forward_ios_rounded,size:17,color:Color(0xFF60789E))]))));
      },
     ),
   ),
  );
 }
}
