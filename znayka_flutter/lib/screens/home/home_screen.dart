import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../data/subjects.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/widgets/responsive_page_frame.dart';
import '../../core/widgets/glass_card.dart';
import '../../core/widgets/floating_glass_nav.dart';
import '../../core/theme/app_theme.dart';
import '../subject/subject_screen.dart';
import '../olympiads/olympiads_screen.dart';
import '../exams/exams_screen.dart';
import '../games/games_screen.dart';
import '../mistakes/mistakes_screen.dart';
import '../mistakes/favorites_screen.dart';
import '../settings/settings_screen.dart';
import '../preschool/preschool_screen.dart';
import '../discovery/discovery_screen.dart';

const Map<String,String> _figmaSubjectAssets = {
 'Математика':'assets/images/figma/26ea0ba3e3c292db775cfb59f53a65d6adf80990.png',
 'Геометрия':'assets/images/figma/26ea0ba3e3c292db775cfb59f53a65d6adf80990.png',
 'Русский язык':'assets/images/figma/46c07f9032845d7e0a96da2e7b6565066459eca0.png',
 'Литературное чтение':'assets/images/figma/e205c10634b5c4b4e0ddc9f411290cbd551edd21.png',
 'Литература':'assets/images/figma/7fbc50d4a96e6e9d1632905ed24de77b06f4c56d.png',
 'Татарский язык':'assets/images/figma/4507fa495ba66eb2a9cc5d754692254259b8622e.png',
 'Татарская литература':'assets/images/figma/e205c10634b5c4b4e0ddc9f411290cbd551edd21.png',
 'История':'assets/images/figma/9a2cbf6efb06ad19047562c2e8c6c883733ae530.png',
 'География':'assets/images/figma/eeedb6d08f0731fa8e3297ab24fd1b2397833b16.png',
 'Биология':'assets/images/figma/15465201af62597d21e619521111ab27b00d0dfe.png',
 'Физика':'assets/images/figma/37fec71ad6343286899b7e25d1e39d2de0e69c4c.png',
 'Информатика':'assets/images/figma/40f87411d1af646584f066c46eac2667a79cf9b0.png',
 'Химия':'assets/images/figma/fa58b801baa971501f34de1fb27dcff37574a5f0.png',
 'Окружающий мир':'assets/images/figma/6cf29dea27352b193a3fdb79a08aef1d64f43c69.png',
 'Труд (технология)':'assets/images/figma/147365ea40a8f4a56ac728d6ce2c0028ba64a61e.png',
};

/// Сгенерированные 3D-иконки предметов (pollinations.ai, пост-обработка).
/// Порядок фолбэков в UI: 3D -> figma PNG -> иконка-пузырь.
const Map<String,String> _subject3dAssets = {
 'Математика':'assets/images/3d/subj_math.png',
 'Русский язык':'assets/images/3d/subj_russian.png',
 'Литературное чтение':'assets/images/3d/subj_reading.png',
 'Литература':'assets/images/3d/subj_literature.png',
 'Окружающий мир':'assets/images/3d/subj_nature.png',
 'Иностранный язык':'assets/images/3d/subj_foreign.png',
 'Татарский язык':'assets/images/3d/subj_tatar_lang.png',
 'Татарская литература':'assets/images/3d/subj_tatar_lit.png',
 'История':'assets/images/3d/subj_history.png',
 'Обществознание':'assets/images/3d/subj_society.png',
 'География':'assets/images/3d/subj_geography.png',
 'Биология':'assets/images/3d/subj_biology.png',
 'Физика':'assets/images/3d/subj_physics.png',
 'Геометрия':'assets/images/3d/subj_geometry.png',
 'Информатика':'assets/images/3d/subj_informatics.png',
 'Химия':'assets/images/3d/subj_chemistry.png',
 'Труд (технология)':'assets/images/3d/subj_tech.png',
 'Музыка':'assets/images/3d/subj_music.png',
 'Изобразительное искусство':'assets/images/3d/subj_art.png',
 'Физическая культура':'assets/images/3d/subj_pe.png',
};

class HomeScreen extends StatefulWidget {
 const HomeScreen({super.key});
 @override State<HomeScreen> createState()=>_HomeScreenState();
}
class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin{
 int _class=7,_tab=0;
 final GlobalKey<ScaffoldState> _scaffoldKey=GlobalKey<ScaffoldState>();
  late final AnimationController _heroFloat=AnimationController(vsync:this,duration:const Duration(seconds:4));
 @override void initState(){
  super.initState();
  _class=SaveManager.instance.schoolClass;
   _heroFloat.repeat(reverse:true,count:20);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
 }
 @override void dispose(){
  _heroFloat.dispose();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  super.dispose();
 }
 void _open(Widget page){
  if(_scaffoldKey.currentState?.isDrawerOpen??false){
   _scaffoldKey.currentState?.closeDrawer();
  }
  Navigator.push(context,MaterialPageRoute(builder:(_)=>page)).then((_){
   if(mounted)setState((){});
  });
 }
 @override Widget build(BuildContext context){
  final pages=<Widget>[
   _school(),
   OlympiadsScreen(schoolClass:_class,onClassChanged:(v)async{await SaveManager.instance.setSchoolClass(v);if(mounted)setState(()=>_class=v);}),
   const GamesScreen(),const MistakesScreen(),const SettingsScreen(),const DiscoveryScreen(),
   _quickAccessPage(),_profileAchievementsPage()
  ];
  return PopScope<void>(
   canPop:false,
   onPopInvokedWithResult:(didPop,result){if(!didPop)_confirmExit();},
   child:LayoutBuilder(builder:(context,viewport){
    // Landscape phones use the approved full Figma composition; portrait phones keep the compact app navigation.
    final landscapePhone = viewport.maxHeight <= 500 && viewport.maxWidth >= 600 && viewport.maxWidth / viewport.maxHeight >= 1.35;
    // Tablet/desktop layout activates on wide screens (>=1050 logical px) without changing the approved Figma composition.
    final wide = viewport.maxWidth >= 1050;
    final background=BoxDecoration(
     gradient:LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:_class<=4
       ?[const Color(0xFFEAF5FF),const Color(0xFFF3F5FF),const Color(0xFFFFF3F4)]
       :[const Color(0xFFEAF2FA),const Color(0xFFE9F0F8),const Color(0xFFF4F6FA)],
     ),
    );
    return Scaffold(
     key:_scaffoldKey,
     drawer:wide?null:_drawer(),
     appBar:(wide || landscapePhone)?null:AppBar(
      title:const Text('Знайка',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF153E80),fontFamily:'Fredoka',fontFamilyFallback:AppTheme.displayFallback)),
      actions:[
       IconButton(tooltip:'Быстрый доступ',onPressed:()=>_selectTab(6),icon:const Icon(Icons.bolt_rounded,color:Color(0xFF24558D))),
       IconButton(tooltip:'Профиль и достижения',onPressed:()=>_selectTab(7),icon:const Icon(Icons.account_circle_outlined,color:Color(0xFF24558D))),
       Padding(padding:const EdgeInsets.only(right:14),child:Center(child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),decoration:BoxDecoration(gradient:LinearGradient(colors:[Colors.white.withOpacity(.94),Colors.white.withOpacity(.72)]),border:Border.all(color:Colors.white,width:1.2),borderRadius:BorderRadius.circular(18),boxShadow:const[BoxShadow(color:Color(0x14335D91),blurRadius:9,offset:Offset(0,3))]),child:Text('⭐ ${SaveManager.instance.stars}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF244B7D)))))),
      ],
     ),
     body:Container(
      decoration:background,
      child:landscapePhone
       ?(_tab==0?_figmaWideHome():_landscapePage(pages[_tab]))
       :wide
       ?(_tab==0
          ?_figmaWideHome()
          :Row(children:[
            _desktopSidebar(),
            Expanded(child:Column(children:[
             _wideTopBar(),
             Expanded(child:pages[_tab]),
            ])),
           ]))
       :pages[_tab],
     ),
     bottomNavigationBar:(wide || landscapePhone)?null:FloatingGlassNav(
      selectedIndex:_bottomNavigationIndex(),
      onDestinationSelected:(v)=>setState(()=>_tab=(SaveManager.instance.gamesHidden?[0,1,5]:[0,1,2,5])[v]),
      destinations:[
       const NavigationDestination(icon:Icon(Icons.school_outlined),label:'Школа'),
       const NavigationDestination(icon:Icon(Icons.emoji_events_outlined),label:'Олимпиады'),
       if(!SaveManager.instance.gamesHidden)
         const NavigationDestination(icon:Icon(Icons.sports_esports_outlined),label:'Игры'),
       const NavigationDestination(icon:Icon(Icons.explore_outlined),label:'Открытия'),
      ],
     ),
    );
   }),
  );
 }


 Widget _landscapeIconSidebar()=>Container(
  key:const ValueKey('home-landscape-sidebar'),
  width:64,
  padding:const EdgeInsets.symmetric(horizontal:8,vertical:8),
  decoration:BoxDecoration(
   color:Colors.white.withOpacity(.94),
   border:const Border(right:BorderSide(color:Color(0xFFDCE7F5))),
   boxShadow:const[BoxShadow(color:Color(0x12345D91),blurRadius:12,offset:Offset(2,0))],
  ),
  child:SafeArea(child:Column(children:[
   Container(
    width:40,height:40,
    decoration:BoxDecoration(
     gradient:const LinearGradient(colors:[Color(0xFFEAF5FF),Color(0xFFF3EDFF)]),
     borderRadius:BorderRadius.circular(14),
    ),
    child:const Icon(Icons.school_rounded,color:Color(0xFF347BC0),size:27),
   ),
   const SizedBox(height:8),
   Expanded(child:SingleChildScrollView(
    child:Column(children:[
     _landscapeIconItem('Школа',Icons.menu_book_rounded,0),
     _landscapeIconItem('Олимпиады',Icons.emoji_events_rounded,1),
     _landscapeIconItem('Экзамены',Icons.assignment_rounded,null,onTap:()=>_open(ExamsScreen(schoolClass:_class))),
     if(!SaveManager.instance.gamesHidden)_landscapeIconItem('Игры',Icons.sports_esports_rounded,2),
     _landscapeIconItem('Работа над ошибками',Icons.assignment_late_rounded,3),
     _landscapeIconItem('Мир открытий',Icons.explore_rounded,5),
     _landscapeIconItem('Быстрый доступ',Icons.bolt_rounded,6),
     _landscapeIconItem('Профиль и достижения',Icons.account_circle_rounded,7),
     _landscapeIconItem('Настройки',Icons.settings_rounded,4),
     _landscapeIconItem('Выбрать класс',Icons.school_outlined,null,onTap:_chooseClass),
    ]),
   )),
  ])),
 );
 Widget _landscapeIconItem(String title,IconData icon,int? tab,{VoidCallback? onTap}){
  final active=tab!=null && _tab==tab;
  return Padding(
   padding:const EdgeInsets.only(bottom:2),
   child:IconButton(
    key:ValueKey('home-landscape-nav-${tab ?? 'class'}'),
    tooltip:title,
    onPressed:onTap??(tab==null?null:()=>setState(()=>_tab=tab)),
    icon:Icon(icon,size:21),
    padding:EdgeInsets.zero,
    constraints:const BoxConstraints.tightFor(width:38,height:38),
    visualDensity:VisualDensity.compact,
    style:IconButton.styleFrom(
     foregroundColor:active?Colors.white:const Color(0xFF3676B8),
     backgroundColor:active?const Color(0xFF1689F5):Colors.transparent,
     shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)),
    ),
   ),
  );
 }

 Widget _figmaWideHome()=>LayoutBuilder(builder:(context,constraints){
  // Keep the exported reference at its native 16:9 proportions.
  // Remove only the 280px brand rail; never stretch the remaining artwork.
  const sourceWidth=1600.0, railWidth=280.0, designHeight=900.0;
  const designWidth=sourceWidth-railWidth;
  double x(double sourceX)=>sourceX-railWidth;
  double w(double sourceW)=>sourceW;
  return ColoredBox(
   color:const Color(0xFF8FD8F5),
   child:Center(child:FittedBox(
   fit:BoxFit.contain,
   child:SizedBox(width:designWidth,height:designHeight,child:Stack(clipBehavior:Clip.hardEdge,children:[
    Positioned(
     left:-railWidth,top:0,width:sourceWidth,height:designHeight,
     child:Image.asset('assets/images/figma_home_reference.png',fit:BoxFit.fill,filterQuality:FilterQuality.high),
    ),
    // Replace the framed hero artwork with the Figma scene:
    // navy-suited schoolboy, white-blue robot and orange kitten.
    Positioned(
     left:x(670),top:0,width:580,height:350,
     child:ShaderMask(
      blendMode:BlendMode.dstIn,
      shaderCallback:(bounds)=>const RadialGradient(
       center:Alignment.center,radius:1.0,
       colors:[Colors.white,Colors.white,Colors.transparent],
       stops:[0.68,0.86,1.0],
      ).createShader(bounds),
      child:Image.asset(
       'assets/images/figma/b927293c8fcb9b9220269ffafee11a2218dacebe.png',
       fit:BoxFit.cover,filterQuality:FilterQuality.high,
      ),
     ),
    ),
    // Orange kitten on the lower-right encouragement card.
    Positioned(
     left:x(1320),top:650,width:260,height:135,
     child:ClipRRect(
      borderRadius:BorderRadius.circular(14),
      child:Image.asset(
       'assets/images/figma/b927293c8fcb9b9220269ffafee11a2218dacebe.png',
       fit:BoxFit.cover,alignment:const Alignment(1.0,0.15),
       filterQuality:FilterQuality.high,
      ),
     ),
    ),
    // Crown, points and green bonus badge.
    Positioned(
     left:x(1334),top:140,width:226,height:38,
     child:Container(
      padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),
      decoration:BoxDecoration(color:const Color(0xFFE8F4FF),borderRadius:BorderRadius.circular(12)),
      child:Row(children:[
       const Icon(Icons.workspace_premium_rounded,color:Color(0xFFFFB928),size:23),
       const SizedBox(width:5),
       const Text('1280',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
       const Spacer(),
       Container(
        padding:const EdgeInsets.symmetric(horizontal:9,vertical:5),
        decoration:BoxDecoration(color:const Color(0xFF20B86A),borderRadius:BorderRadius.circular(10)),
        child:const Text('+50',style:TextStyle(fontSize:12,fontWeight:FontWeight.w900,color:Colors.white)),
       ),
      ]),
     ),
    ),
    Positioned(
     left:x(1334),top:184,width:226,height:42,
     child:Container(
      padding:const EdgeInsets.symmetric(horizontal:8,vertical:4),
      decoration:BoxDecoration(color:const Color(0xFFE8F4FF),borderRadius:BorderRadius.circular(12)),
      child:Row(children:[
       const Icon(Icons.star_rounded,color:Color(0xFFFFB928),size:20),
       const SizedBox(width:5),
       Expanded(child:ClipRRect(
        borderRadius:BorderRadius.circular(8),
        child:const LinearProgressIndicator(
         value:.85,minHeight:7,backgroundColor:Color(0xFFD4E3F4),
         valueColor:AlwaysStoppedAnimation(Color(0xFFFFB928)),
        ),
       )),
       const SizedBox(width:8),
       const Text('85%',style:TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
      ]),
     ),
    ),
    Positioned(
     left:x(1532),top:320,
     child:const Icon(Icons.insights_rounded,color:Color(0xFF347BC0),size:23),
    ),
    Positioned(left:12,top:12,child:Material(
     color:Colors.white.withOpacity(.94),borderRadius:BorderRadius.circular(14),
     child:IconButton(
      key:const ValueKey('landscape-open-drawer'),
      tooltip:'Открыть меню',
      onPressed:()=>_scaffoldKey.currentState?.openDrawer(),
      icon:const Icon(Icons.menu_rounded,color:Color(0xFF0753B7),size:26),
     ),
    )),
    // Hit areas are shifted with the cropped reference; the removed brand rail
    // no longer reserves width or intercepts taps.
    _figmaHit(x(378),260,w(345),84,()=>_open(SubjectScreen(subject:subjects.firstWhere((s)=>s.isAvailableFor(_class)),schoolClass:_class))),
    _figmaHit(x(291),350,w(1017),354,()=>setState(()=>_tab=0)),
    _figmaHit(x(292),730,w(1013),143,()=>_selectTab(6),key:const ValueKey('figma-home-quick-access')),
    _figmaHit(x(1320),40,w(260),250,()=>_selectTab(7),key:const ValueKey('figma-home-profile')),
    _figmaHit(x(1320),310,w(260),320,()=>_selectTab(7),key:const ValueKey('figma-home-achievements')),
   ])),
   )),
  );
 });
 Widget _landscapePage(Widget page)=>SafeArea(
  child:Column(children:[
   SizedBox(
    height:48,
    child:Row(children:[
     IconButton(
      tooltip:'Открыть меню',
      onPressed:()=>_scaffoldKey.currentState?.openDrawer(),
      icon:const Icon(Icons.menu_rounded,color:Color(0xFF24558D)),
     ),
     ClayButton(onPressed:()=>_selectTab(0),child:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.home_rounded,size:19),SizedBox(width:6),Text('Школа')])),
     const Spacer(),
     Padding(
      padding:const EdgeInsets.only(right:14),
      child:Text('⭐ ${SaveManager.instance.stars}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF244B7D))),
     ),
    ]),
   ),
   Expanded(child:page),
  ]),
 );
 Widget _figmaHit(double left,double top,double width,double height,VoidCallback onTap,{Key? key})=>Positioned(
  left:left,top:top,
  width:width<105?105:width,
  height:height<105?105:height,
  child:Material(key:key,color:Colors.transparent,child:InkWell(
   onTap:onTap,
   splashColor:const Color(0x332B82FF),
   highlightColor:const Color(0x110A55CC),
   borderRadius:BorderRadius.circular(18),
  )),
 );
 Widget _desktopSidebar()=>Container(
  width:260,
  margin:const EdgeInsets.fromLTRB(14,14,0,14),
  padding:const EdgeInsets.all(14),
  decoration:BoxDecoration(
   color:Colors.white.withOpacity(.88),
   borderRadius:BorderRadius.circular(30),
   border:Border.all(color:Colors.white,width:2),
   boxShadow:const[BoxShadow(color:Color(0x18345D91),blurRadius:22,offset:Offset(0,8))],
  ),
  child:Column(children:[
   Container(
    padding:const EdgeInsets.symmetric(vertical:14),
    decoration:BoxDecoration(
     gradient:const LinearGradient(colors:[Color(0xFFEAF5FF),Color(0xFFF3EDFF)]),
     borderRadius:BorderRadius.circular(23),
    ),
    child:Column(children:[
     const SizedBox(height:65,child:Icon(Icons.school_rounded,size:54,color:Color(0xFF347BC0))),
     const Text('Знайка',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900,color:Color(0xFF123A80))),
     const Text('Учись. Играй. Развивайся!',style:TextStyle(fontSize:10,color:Color(0xFF60789E),fontWeight:FontWeight.w700)),
    ]),
   ),
   const SizedBox(height:18),
   _sideItem('Главная',Icons.home_rounded,0),
   _sideItem('Школа',Icons.menu_book_rounded,0),
   _sideItem('Классы',Icons.grid_view_rounded,0,onTap:_chooseClass),
   _sideItem('Олимпиады',Icons.emoji_events_rounded,1),
   _sideItem('Экзамены',Icons.assignment_rounded,1,onTap:()=>_open(ExamsScreen(schoolClass:_class))),
   if(!SaveManager.instance.gamesHidden)_sideItem('Игры',Icons.sports_esports_rounded,2),
   _sideItem('Достижения',Icons.workspace_premium_rounded,7),
   _sideItem('Быстрый доступ',Icons.bolt_rounded,6),
   _sideItem('Настройки',Icons.settings_rounded,4),
   _sideItem('Помощь',Icons.support_agent_rounded,5,onTap:_openHelp),
   const Spacer(),
   Material(
    color:Colors.transparent,
    child:InkWell(
     borderRadius:BorderRadius.circular(20),
     onTap:_openBonuses,
     child:Ink(
      padding:const EdgeInsets.all(12),
      decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF4A8FFF),Color(0xFF7654E8)]),borderRadius:BorderRadius.circular(20),boxShadow:const[BoxShadow(color:Color(0x443C70D2),blurRadius:12,offset:Offset(0,5))]),
      child:const Row(children:[
       Icon(Icons.card_giftcard_rounded,color:Color(0xFFFFE18A),size:29),
       SizedBox(width:9),
       Expanded(child:Text('Бонусы и награды',style:TextStyle(color:Colors.white,fontSize:12,fontWeight:FontWeight.w900))),
       Icon(Icons.chevron_right_rounded,color:Colors.white),
      ]),
     ),
    ),
   ),
  ]),
 );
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
   const CircleAvatar(radius:18,backgroundColor:Color(0xFFFFE7AE),child:Icon(Icons.face_rounded,color:Color(0xFFB97828),size:23)),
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
  padding:const EdgeInsets.fromLTRB(24,18,26,8),
  child:Row(children:[
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(_tab>=6?(_tab==6?'БЫСТРЫЙ ДОСТУП':'ПРОФИЛЬ И ДОСТИЖЕНИЯ'):['ТВОЯ УЧЕБНАЯ ВСЕЛЕННАЯ','ОЛИМПИАДЫ И ПОБЕДЫ','ВРЕМЯ ИГРАТЬ И УЧИТЬСЯ','РАБОТАЕМ НАД ОШИБКАМИ','НАСТРОЙКИ','МИР ОТКРЫТИЙ'][_tab],style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.1,color:Color(0xFF6480A4))),
    const SizedBox(height:3),
    Text(_tab>=6?(_tab==6?'Всё важное рядом':'Твои успехи и награды'):['Привет, Знайка!','Покажи, на что ты способен!','Прокачай свои навыки!','Каждая ошибка — шаг вперёд!','Всё под твоим контролем','Исследуй новое каждый день'][_tab],style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
   ])),
   Container(
    padding:const EdgeInsets.symmetric(horizontal:13,vertical:7),
    decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFDCE9F8))),
    child:DropdownButton<int>(
     value:_class,underline:const SizedBox.shrink(),borderRadius:BorderRadius.circular(14),
     items:[for(var grade=1;grade<=11;grade++)DropdownMenuItem(value:grade,child:Text('$grade класс'))],
     onChanged:(value)async{if(value!=null){await SaveManager.instance.setSchoolClass(value);if(mounted)setState(()=>_class=value);}},
    ),
   ),
   const SizedBox(width:12),
   CircleAvatar(radius:23,backgroundColor:const Color(0xFFFFE4A3),child:Text('⭐',style:const TextStyle(fontSize:23))),
   const SizedBox(width:9),
   Text('${SaveManager.instance.stars}',style:const TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:Color(0xFF244B7D))),
  ]),
 );
 Widget _drawer()=>Drawer(width:292,child:Container(
  decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFF9FCFF),Color(0xFFE1EDFF),Color(0xFFF0E8FF)])),
  child:SafeArea(child:ListView(padding:const EdgeInsets.all(14),children:[
   Container(padding:const EdgeInsets.symmetric(vertical:13),decoration:BoxDecoration(color:Colors.white.withOpacity(.86),borderRadius:BorderRadius.circular(24),boxShadow:const[BoxShadow(color:Color(0x223A68A5),blurRadius:15,offset:Offset(0,6))]),
    child:Column(children:[ClipOval(child:Image.asset('assets/images/3d/boy_avatar.png',width:72,height:72,fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.school_rounded,size:58,color:Color(0xFF347BC0)))),const Text('Знайка',style:TextStyle(fontSize:29,fontWeight:FontWeight.w900,color:Color(0xFF123A80))),const Text('Учиться интересно!',style:TextStyle(color:Color(0xFF60789E),fontWeight:FontWeight.w700))])),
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
   _drawerItem('Классы','🔢',-1,onTap:_chooseClass),
   _drawerItem('Дошкольникам','🧸',-1,onTap:(){Navigator.pop(context);_open(const PreschoolScreen());}),
   _drawerItem('Олимпиады','🏆',1),
   _drawerItem('Экзамены','📝',1,onTap:()=>_open(ExamsScreen(schoolClass:_class))),
   if(!SaveManager.instance.gamesHidden)_drawerItem('Игры','🎮',2),
   _drawerItem('Мир открытий','🌈',5),
   _drawerItem('Настройки','⚙️',4),
   _drawerItem('Работа над ошибками','🎯',3),
   const SizedBox(height:10),
   _drawerItem('Избранное','💙',-1,onTap:(){Navigator.pop(context);_open(const FavoritesScreen());}),
   _drawerItem('Быстрый доступ','⚡',6),
   _drawerItem('Профиль и достижения','🏅',7),
   _drawerItem('Помощь','❓',-1,onTap:_openHelp),
   _drawerItem('Бонусы и награды','🎁',-1,onTap:_openBonuses),
   const SizedBox(height:10),
   Material(color:Colors.transparent,borderRadius:BorderRadius.circular(20),child:InkWell(key:const ValueKey('drawer-profile-card'),borderRadius:BorderRadius.circular(20),onTap:()=>_selectTab(7),child:Container(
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
   ))),
  ]))));
 Widget _drawerItem(String title,String emoji,int tab,{VoidCallback? onTap}){
  final active=_tab==tab && title!='Экзамены';
  return Padding(padding:const EdgeInsets.only(bottom:8),child:Material(color:active?const Color(0xFF1689F5):Colors.white.withOpacity(.5),borderRadius:BorderRadius.circular(21),elevation:active?7:1,
   child:InkWell(borderRadius:BorderRadius.circular(21),onTap:onTap??(){
    HapticFeedback.lightImpact().ignore();_selectTab(tab);
   },child:Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),child:Row(children:[
    Container(width:44,height:44,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Colors.white,Color(0xFFE1EEFF)]),borderRadius:BorderRadius.circular(15),boxShadow:const[BoxShadow(color:Color(0x223B69A4),blurRadius:7,offset:Offset(0,3))]),child:Center(child:Text(emoji,style:const TextStyle(fontSize:26)))),
    const SizedBox(width:12),Expanded(child:Text(title,style:TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:active?Colors.white:const Color(0xFF18345F)))),
    if(active)const Icon(Icons.chevron_right,color:Colors.white),
   ])))));
 }
 void _openHelp(){_open(Scaffold(appBar:AppBar(title:const Text('Помощь')),body:_utilityPage(keyName:'help-page',title:'Помощь',subtitle:'Подсказки для ученика и родителей.',children:[
   _utilityAction('Как выбрать класс?','Нажми «Выбранный класс» в меню или поменяй класс на главном экране.',Icons.school_rounded,_chooseClass),
   _utilityAction('Где мои звёзды?','Звёзды начисляются за верные ответы в упражнениях, олимпиадах и играх.',Icons.stars_rounded,(){Navigator.of(context).pop();_selectTab(7);},assetPath:'assets/images/3d/medal_gold.png'),
   _utilityAction('Родительский контроль','Лимит времени и скрытие игр — в разделе настроек.',Icons.shield_rounded,(){Navigator.of(context).pop();_selectTab(4);}),
   _utilityAction('О приложении','Знайка • версия 1.0.0 • учимся интересно!',Icons.info_rounded,(){Navigator.of(context).pop();_selectTab(4);}),
   const SizedBox(height:12),
   ClayButton(
    color:const Color(0xFF1689F5),
    foregroundColor:Colors.white,
    borderRadius:20,
    onPressed:(){
     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Спасибо! Мы ответим в ближайшем обновлении.')));
    },
    child:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.send_rounded,size:20),SizedBox(width:8),Text('Написать нам',style:TextStyle(fontWeight:FontWeight.w900))]),
   ),
  ])));}
 void _openBonuses(){_open(Scaffold(appBar:AppBar(title:const Text('Бонусы и награды')),body:_utilityPage(keyName:'bonuses-page',title:'Бонусы и награды',subtitle:'Твои звёзды, медали и подарки за учёбу.',children:[
   Container(padding:const EdgeInsets.all(16),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFF2CF),Color(0xFFFFE3A0)]),borderRadius:BorderRadius.circular(24),border:Border.all(color:Colors.white,width:2)),child:Row(children:[
    SizedBox(width:64,height:64,child:ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.asset('assets/images/3d/cat_helper.png',fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Center(child:Text('🐱',style:TextStyle(fontSize:44)))))),
    const SizedBox(width:12),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text('⭐ ${SaveManager.instance.stars} звёзд',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF8B5715))),
     const SizedBox(height:3),
     const Text('Продолжай учиться и собирай медали!',style:TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:Color(0xFF946B31))),
    ])),
   ])),
   const SizedBox(height:12),
   _utilityAction('Мои достижения','Первые шаги, Исследователь и Знаток',Icons.workspace_premium_rounded,(){Navigator.of(context).pop();_selectTab(7);},assetPath:'assets/images/3d/trophy.png'),
   _utilityAction('Подарок за учёбу','Заходи каждый день и проверяй награды',Icons.card_giftcard_rounded,(){Navigator.of(context).pop();_selectTab(0);},assetPath:'assets/images/3d/gift_box.png'),
   _utilityAction('Мой профиль','Класс, звёзды и прогресс',Icons.account_circle_rounded,(){Navigator.of(context).pop();_selectTab(7);}),
   const SizedBox(height:12),
   ClayButton(color:const Color(0xFF20B86A),foregroundColor:Colors.white,borderRadius:20,onPressed:()async{await SaveManager.instance.addStars(50);if(context.mounted){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('🎁 +50 звёзд! Продолжай учиться!')));}setState((){});},child:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.card_giftcard_rounded,size:20),SizedBox(width:8),Text('Забрать награду',style:TextStyle(fontWeight:FontWeight.w900))])),
 ])));}
 int _bottomNavigationIndex(){
  if(_tab==1)return 1;
  if(_tab==2 && !SaveManager.instance.gamesHidden)return 2;
  if(_tab==5)return SaveManager.instance.gamesHidden?2:3;
  return 0;
 }
 void _selectTab(int tab){
  if(tab<0||tab>=8 || (tab==2 && SaveManager.instance.gamesHidden))return;
  if(_scaffoldKey.currentState?.isDrawerOpen??false)_scaffoldKey.currentState?.closeDrawer();
  if(mounted)setState(()=>_tab=tab);
 }
 Future<void> _chooseClass()async{
  if(_scaffoldKey.currentState?.isDrawerOpen??false)_scaffoldKey.currentState?.closeDrawer();
  final selected=await showModalBottomSheet<int>(context:context,backgroundColor:Colors.transparent,builder:(ctx)=>Container(padding:const EdgeInsets.all(20),decoration:const BoxDecoration(color:Color(0xFFF3F8FF),borderRadius:BorderRadius.vertical(top:Radius.circular(28))),
   child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Выбери класс',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const SizedBox(height:14),Wrap(spacing:9,runSpacing:9,children:[for(var g=1;g<=11;g++)ClayButton(color:_class==g?const Color(0xFF1689F5):Colors.white,foregroundColor:_class==g?Colors.white:const Color(0xFF203B60),borderRadius:16,padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),onPressed:()=>Navigator.pop(ctx,g),child:Text('$g класс'))])])));
  if(selected!=null){await SaveManager.instance.setSchoolClass(selected);if(mounted)setState(()=>_class=selected);}
 }
 Future<void> _confirmExit()async{
  final exit=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Выйти из Знайки?'),content:const Text('Ты можешь вернуться к занятиям в любое время.'),actions:[
   ClayButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Остаться')),
   ClayButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Выйти'))]));
  if(exit==true)await SystemNavigator.pop();
 }
 Widget _quickAccessPage()=>_utilityPage(
  keyName:'quick-access-page',title:'Быстрый доступ',subtitle:'Все важные разделы — в одном месте.',
  children:[
   _utilityAction('Мир открытий','Исследуй и пробуй новое',Icons.explore_rounded,()=>_selectTab(5),assetPath:'assets/images/figma/a47fc93489b12d54fdc2c0455463fc1e3ca2aab3.png'),
   _utilityAction('Мои предметы','Продолжить обучение',Icons.menu_book_rounded,()=>_selectTab(0),assetPath:'assets/images/figma/86ad6e4c12cb9db9ba533fb6b04d770ce798be8b.png'),
   _utilityAction('Игры','Учись через игру',Icons.sports_esports_rounded,()=>_selectTab(2),assetPath:'assets/images/figma/8b9b845a2254d62e93b6d994a061a03de0cc934e.png'),
   _utilityAction('Работа над ошибками','Повтори сложные задания',Icons.assignment_late_rounded,()=>_selectTab(3),assetPath:'assets/images/figma/c9b3cb89fbfef1510953cfe78b047e4132e1b646.png'),
   _utilityAction('Олимпиады','Тренируйся и соревнуйся',Icons.emoji_events_rounded,()=>_selectTab(1),assetPath:'assets/images/figma/3935dcaec9aa2f9d021d8ba741e093e154b6c344.png'),
  ],
 );
 Widget _profileAchievementsPage()=>_utilityPage(
  keyName:'profile-achievements-page',title:'Профиль и достижения',subtitle:'Твой учебный профиль и собранные награды.',
  children:[
   Container(key:const ValueKey('profile-summary-card'),padding:const EdgeInsets.all(18),
    decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFEAF5FF),Color(0xFFF4EDFF)]),borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white,width:2)),
    child:Row(children:[ClipOval(child:Image.asset('assets/images/3d/boy_avatar.png',width:60,height:60,fit:BoxFit.cover,alignment:Alignment.center,errorBuilder:(_,__,___)=>const CircleAvatar(radius:30,backgroundColor:Color(0xFFFFE7AE),child:Icon(Icons.face_rounded,color:Color(0xFFB97828),size:36)))),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Мой профиль',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),Text('$_class класс • Знайка',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700,color:Color(0xFF71829B)))]))]),
   ),
   const SizedBox(height:12),
   Row(children:[Expanded(child:_profileMetric('Звёзды','${SaveManager.instance.stars}',Icons.stars_rounded,const Color(0xFFFFB82E))),const SizedBox(width:10),Expanded(child:_profileMetric('Прогресс','78%',Icons.insights_rounded,const Color(0xFF19B9E8)))]),
   const SizedBox(height:12),
   Container(padding:const EdgeInsets.all(17),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(22),border:Border.all(color:const Color(0xFFE1EAF6))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Достижения',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),const SizedBox(height:12),Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[Expanded(child:_AchievementMedal(assetPath:'assets/images/3d/medal_gold.png',label:'Первые шаги')),Expanded(child:_AchievementMedal(assetPath:'assets/images/3d/medal_silver.png',label:'Исследователь')),Expanded(child:_AchievementMedal(assetPath:'assets/images/3d/trophy.png',label:'Знаток'))])])),
   const SizedBox(height:12),
   _utilityAction('Выбрать класс','Сейчас: $_class класс',Icons.school_rounded,_chooseClass),
   _utilityAction('Настройки','Язык и параметры обучения',Icons.settings_rounded,()=>_selectTab(4)),
   const SizedBox(height:12),
   ClayButton(color:const Color(0xFF1689F5),foregroundColor:Colors.white,borderRadius:20,onPressed:()=>_chooseClass(),child:const Row(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.edit_rounded,size:20),SizedBox(width:8),Text('Редактировать',style:TextStyle(fontWeight:FontWeight.w900))])),
  ],
 );
 Widget _utilityPage({required String keyName,required String title,required String subtitle,required List<Widget> children})=>SingleChildScrollView(key:ValueKey(keyName),padding:const EdgeInsets.fromLTRB(16,16,16,28),child:ResponsivePageFrame(maxWidth:760,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Text(title,style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),const SizedBox(height:5),Text(subtitle,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w600,color:Color(0xFF71829B))),const SizedBox(height:18),...children])));
 Widget _utilityAction(String title,String subtitle,IconData icon,VoidCallback onTap,{String? assetPath})=>Padding(padding:const EdgeInsets.only(bottom:10),child:ClayCard(color:Colors.white,padding:const EdgeInsets.all(15),onTap:onTap,child:Row(children:[Container(width:56,height:56,decoration:BoxDecoration(color:const Color(0xFFEAF4FF),borderRadius:BorderRadius.circular(15)),padding:const EdgeInsets.all(4),child:assetPath==null?Icon(icon,color:const Color(0xFF347BC0),size:25):Image.asset(assetPath,fit:BoxFit.contain,errorBuilder:(_,__,___)=>Icon(icon,color:const Color(0xFF347BC0),size:25))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:Color(0xFF1C3D68))),const SizedBox(height:3),Text(subtitle,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w600,color:Color(0xFF71829B)))])),const Icon(Icons.chevron_right_rounded,color:Color(0xFF8BA2BD))])));
 Widget _profileMetric(String label,String value,IconData icon,Color color)=>ClayCard(color:Colors.white,padding:const EdgeInsets.all(15),child:Row(children:[Icon(icon,color:color,size:25),const SizedBox(width:9),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(label,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:Color(0xFF71829B))),Text(value,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF173B70)))]))]));
 Widget _school()=>LayoutBuilder(builder:(context,c){
  if(c.maxWidth>=1050){
   return Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Expanded(child:_schoolMain(c.maxWidth-310)),
    SizedBox(width:286,child:_rightDashboard()),
   ]);
  }
  return _schoolMain(c.maxWidth);
 });
 Widget _schoolMain(double width){
  final available=subjects.where((s)=>s.isAvailableFor(_class)).toList();
  final landscapePhone=MediaQuery.sizeOf(context).height<=500 && MediaQuery.sizeOf(context).width>=600;
  final compact=width<560 || landscapePhone;
  final columns=landscapePhone?3:width>780?5:3;
  return SingleChildScrollView(
   padding:EdgeInsets.fromLTRB(compact?14:22,compact?12:16,compact?14:22,28),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    _hero(width),
    if(!landscapePhone && (compact || width < 1050))...[const SizedBox(height:12),_heroStats()],
    const SizedBox(height:20),
    if(!landscapePhone)Padding(padding:const EdgeInsets.only(bottom:12),child:ClayCard(color:const Color(0xFFEAF3FF),padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),child:Row(children:[SizedBox(width:44,height:44,child:ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.asset('assets/images/3d/subj_reading.png',fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Icon(Icons.menu_book_rounded,color:Color(0xFF1689F5),size:30)))),const SizedBox(width:11),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Школьные предметы',style:TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF17345F),fontSize:15)),Text('Изучай, решай, узнавай!',style:TextStyle(color:Color(0xFF71829B),fontWeight:FontWeight.w700,fontSize:11))]))]))),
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
    GridView.builder(
     shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
     gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount:columns,crossAxisSpacing:compact?11:14,mainAxisSpacing:compact?12:14,
      childAspectRatio:landscapePhone?1.0:width>780 ? .88 : .92,
     ),
     itemCount:available.length,
     itemBuilder:(ctx,i){
      final subject=available[i];
      return ClayCard(
       color:subject.color,
       padding:const EdgeInsets.fromLTRB(12,13,12,11),
       onTap:()=>_open(SubjectScreen(subject:subject,schoolClass:_class)),
       child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
        Expanded(
         child:Center(
           child:_subject3dAssets[subject.title]!=null
            ?ClipRRect(borderRadius:BorderRadius.circular(18),child:Image.asset(_subject3dAssets[subject.title]!,fit:BoxFit.contain,filterQuality:FilterQuality.high,errorBuilder:(_,__,___)=>Image.asset(_figmaSubjectAssets[subject.title]!,fit:BoxFit.contain,filterQuality:FilterQuality.high,errorBuilder:(_,__,___)=>Container(width:54,height:54,decoration:BoxDecoration(color:Colors.white.withOpacity(.24),borderRadius:BorderRadius.circular(17),border:Border.all(color:Colors.white.withOpacity(.4))),child:Icon(subject.icon,color:Colors.white,size:30)))))
            :_figmaSubjectAssets[subject.title]!=null
             ?Image.asset(_figmaSubjectAssets[subject.title]!,fit:BoxFit.contain,filterQuality:FilterQuality.high,errorBuilder:(_,__,___)=>Container(width:54,height:54,decoration:BoxDecoration(color:Colors.white.withOpacity(.24),borderRadius:BorderRadius.circular(17),border:Border.all(color:Colors.white.withOpacity(.4))),child:Icon(subject.icon,color:Colors.white,size:30)))
             :Container(width:54,height:54,decoration:BoxDecoration(color:Colors.white.withOpacity(.24),borderRadius:BorderRadius.circular(17),border:Border.all(color:Colors.white.withOpacity(.4))),child:Icon(subject.icon,color:Colors.white,size:30)),
         ),
        ),
        Row(children:[
         Expanded(child:Text(subject.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14,height:1.08))),
         Icon(Icons.arrow_outward_rounded,color:Colors.white.withOpacity(.9),size:18),
        ]),
        const SizedBox(height:3),
        Text(subject.description,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:Colors.white.withOpacity(.94),fontWeight:FontWeight.w600,fontSize:10,height:1.15)),
       ]),
      );
     },
    ),
    const SizedBox(height:18),
    const SizedBox(height:13),
    _featureCards(),
    if(compact)...[const SizedBox(height:13),_progressCard()],
    const SizedBox(height:14),
    Center(child:ClayButton(color:const Color(0xFF1689F5),foregroundColor:Colors.white,borderRadius:24,padding:const EdgeInsets.symmetric(horizontal:18,vertical:11),onPressed:_chooseClass,child:Row(mainAxisSize:MainAxisSize.min,children:[const Icon(Icons.school_rounded,size:18),const SizedBox(width:8),Text('$_class класс',style:const TextStyle(fontWeight:FontWeight.w900)),const SizedBox(width:6),const Icon(Icons.expand_more_rounded,size:18)]))),
    const SizedBox(height:12),
    GestureDetector(onTap:(){HapticFeedback.lightImpact().ignore();VoiceManager.instance.speak('Выбери предмет и начни урок!',character:VoiceCharacter.owl);},child:ClayCard(color:const Color(0xFFEAF3FF),padding:const EdgeInsets.symmetric(horizontal:14,vertical:11),child:Row(children:[const Expanded(child:Text('Выбери предмет и начни урок!',style:TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF17345F)))),SizedBox(width:52,height:52,child:ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.asset('assets/images/3d/robot_white.png',fit:BoxFit.cover,alignment:Alignment.topCenter,errorBuilder:(_,__,___)=>const Icon(Icons.smart_toy_rounded,color:Color(0xFF1689F5),size:34))))]))),
   ]),
  );
 }
 Widget _rightDashboard()=>SingleChildScrollView(
  padding:const EdgeInsets.fromLTRB(8,14,20,24),
  child:Column(children:[
   Container(
    width:double.infinity,padding:const EdgeInsets.all(17),
    decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(25),border:Border.all(color:const Color(0xFFE1EAF6)),boxShadow:const[BoxShadow(color:Color(0x14345B91),blurRadius:15,offset:Offset(0,5))]),
    child:Column(children:[
     CircleAvatar(radius:31,backgroundColor:const Color(0xFFFFE9B5),child:const Icon(Icons.face_rounded,color:Color(0xFFDB8B25),size:39)),
     const SizedBox(height:8),
     const Text('Мой профиль',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     Text('$_class класс • Знайка',style:const TextStyle(fontSize:11,color:Color(0xFF71829B),fontWeight:FontWeight.w700)),
     const SizedBox(height:14),
     Row(children:[
      const Icon(Icons.stars_rounded,color:Color(0xFFFFB82E),size:27),
      const SizedBox(width:7),
      const Expanded(child:Text('Мои звёзды',style:TextStyle(fontSize:12,fontWeight:FontWeight.w800))),
      Text('${SaveManager.instance.stars}',style:const TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF244B7D))),
     ]),
    ]),
   ),
   const SizedBox(height:13),
   Container(
    width:double.infinity,padding:const EdgeInsets.all(17),
    decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(25),border:Border.all(color:const Color(0xFFE1EAF6)),boxShadow:const[BoxShadow(color:Color(0x14345B91),blurRadius:15,offset:Offset(0,5))]),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     const Text('Твой прогресс',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     const SizedBox(height:14),
     Center(child:SizedBox(width:118,height:118,child:Stack(alignment:Alignment.center,children:[
      SizedBox.expand(child:CircularProgressIndicator(value:.78,strokeWidth:13,backgroundColor:Color(0xFFE5EDFA),valueColor:AlwaysStoppedAnimation(Color(0xFF19B9E8)))),
      const Text('78%',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     ]))),
     const SizedBox(height:14),
     const Text('Твои достижения',style:TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     const SizedBox(height:9),
     const Row(mainAxisAlignment:MainAxisAlignment.spaceAround,children:[
      Icon(Icons.workspace_premium_rounded,color:Color(0xFFFFB82E),size:34),
      Icon(Icons.military_tech_rounded,color:Color(0xFF6EA9E8),size:34),
      Icon(Icons.emoji_events_rounded,color:Color(0xFF9B62DB),size:34),
     ]),
     const SizedBox(height:12),
     Row(children:[
      const Icon(Icons.stars_rounded,color:Color(0xFFFFB82E),size:22),
      const SizedBox(width:7),
      const Expanded(child:Text('Уже заработано',style:TextStyle(fontSize:11,fontWeight:FontWeight.w700))),
      Text('${SaveManager.instance.stars} звёзд',style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900,color:Color(0xFF315D8E))),
     ]),
    ]),
   ),
   const SizedBox(height:13),
   Container(
    width:double.infinity,padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFF2CF),Color(0xFFFFE3A0)]),borderRadius:BorderRadius.circular(24),border:Border.all(color:Colors.white,width:2)),
    child:Row(children:[
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Ты молодец!',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF8B5715))),
      const SizedBox(height:4),
      const Text('Продолжай открывать новое каждый день',style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:Color(0xFF946B31))),
     ])),
     SizedBox(width:62,height:62,child:ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.asset('assets/images/3d/cat_helper.png',fit:BoxFit.cover,errorBuilder:(_,__,___)=>const Center(child:Text('🐱',style:TextStyle(fontSize:48)))))),
    ]),
   ),
  ]),
 );
 Widget _featureCards()=>LayoutBuilder(builder:(context,c){
  final compact=c.maxWidth<560;
  final cards=<Widget>[
   _featureCard('Олимпиады и соревнования','Покажи свои знания!',Icons.emoji_events_rounded,[const Color(0xFF9B4DE8),const Color(0xFF5424B9)],()=>setState(()=>_tab=1)),
   _featureCard('Игровые задания','Учись, играя!',Icons.sports_esports_rounded,[const Color(0xFF24C77A),const Color(0xFF078A68)],()=>setState(()=>_tab=2)),
   _featureCard('Развивающие игры','Весело и полезно!',Icons.card_giftcard_rounded,[const Color(0xFFFFA51E),const Color(0xFFE66B13)],()=>setState(()=>_tab=2)),
  ];
  return compact?Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[for(var i=0;i<cards.length;i++)Padding(padding:EdgeInsets.only(bottom:i==cards.length-1?0:10),child:cards[i])]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[for(var i=0;i<cards.length;i++)Expanded(child:Padding(padding:EdgeInsets.only(right:i==cards.length-1?0:10),child:cards[i]))]);
 });
 Widget _featureCard(String title,String subtitle,IconData icon,List<Color> colors,VoidCallback onTap)=>ClayButton(
  color:colors.first,
  gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:colors),
  borderRadius:23,
  padding:const EdgeInsets.all(15),
  onPressed:onTap,
  child:Row(children:[
   Container(width:49,height:49,decoration:BoxDecoration(color:Colors.white.withOpacity(.18),borderRadius:BorderRadius.circular(16)),child:Icon(icon,color:Colors.white,size:27)),
   const SizedBox(width:11),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w900)),
    const SizedBox(height:3),
    Text(subtitle,style:TextStyle(color:Colors.white.withOpacity(.9),fontSize:10,fontWeight:FontWeight.w600)),
   ])),
   const Icon(Icons.arrow_forward_rounded,color:Colors.white,size:19),
  ]),
 );
 Widget _progressCard()=>Container(
  padding:const EdgeInsets.all(17),
  decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(24),border:Border.all(color:const Color(0xFFE2EAF4)),boxShadow:const[BoxShadow(color:Color(0x10345B91),blurRadius:15,offset:Offset(0,5))]),
  child:Row(children:[
   Container(width:48,height:48,decoration:BoxDecoration(color:const Color(0xFFEAF4FF),borderRadius:BorderRadius.circular(16)),child:const Icon(Icons.insights_rounded,color:Color(0xFF2688E8),size:27)),
   const SizedBox(width:13),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Твой прогресс',style:TextStyle(fontWeight:FontWeight.w900,fontSize:15,color:Color(0xFF203B61))),
    const SizedBox(height:3),
    Text('⭐ ${SaveManager.instance.stars} звёзд  •  $_class класс',style:const TextStyle(fontWeight:FontWeight.w700,fontSize:12,color:Color(0xFF71829B))),
   ])),
   const Icon(Icons.chevron_right_rounded,color:Color(0xFF9BAEC5),size:25),
  ]),
 );
 Widget _hero(double width){
  final landscapePhone=MediaQuery.sizeOf(context).height<=500 && MediaQuery.sizeOf(context).width>=600;
  final compact=width<560 || landscapePhone;
  final younger=_class<=7;
  final title=younger?'Привет, Знайка!':_class<=9?'Твоя территория знаний':'Персональный учебный центр';
  final subtitle=younger?'Сегодня отличный день для новых открытий! 🚀':_class<=9?'Исследуй темы, тренируйся и достигай целей':'Планируй подготовку и отслеживай результат';
  return Container(
   height:landscapePhone?190:compact?280:350,
   decoration:BoxDecoration(
    borderRadius:BorderRadius.circular(30),
    border:Border.all(color:Colors.white,width:2),
    boxShadow:const[BoxShadow(color:Color(0x44306AC2),blurRadius:24,offset:Offset(0,10))],
    gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF1688F4),Color(0xFF376EEB),Color(0xFF7A5BE8)]),
   ),
   child:ClipRRect(
    borderRadius:BorderRadius.circular(28),
    child:Stack(children:[
     Positioned.fill(child:Image.asset('assets/images/3d/castle_sky.png',fit:BoxFit.cover,alignment:const Alignment(0.35,0),filterQuality:FilterQuality.medium,errorBuilder:(_,__,___)=>CustomPaint(painter:_ZnaykaSkyPainter()))),
     Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Colors.white.withOpacity(.18),Colors.transparent,Color(0xFF123A80).withOpacity(.18)])))),
      AnimatedBuilder(
       animation: _heroFloat,
       builder: (context, child) => Positioned(
        right:landscapePhone?-8:compact?-28:-2,bottom:landscapePhone?-4:compact?-12:-20+_heroFloat.value*8,width:landscapePhone?145:compact?205:width<800?250:330,height:landscapePhone?165:compact?230:width<800?275:330,
         child: child!,
        ),
       child: younger?GestureDetector(onTap:(){HapticFeedback.lightImpact().ignore();VoiceManager.instance.speak('Привет! Сегодня отличный день для новых открытий!',character:VoiceCharacter.owl);},child:Stack(clipBehavior:Clip.none,children:[
        Image.asset('assets/images/3d/boy_z.png',fit:BoxFit.contain,filterQuality:FilterQuality.high,errorBuilder:(_,__,___)=>Image.asset('assets/images/figma/b927293c8fcb9b9220269ffafee11a2218dacebe.png',fit:BoxFit.contain,filterQuality:FilterQuality.high)),
        Positioned(right:-6,bottom:2,width:landscapePhone?70:compact?86:110,height:landscapePhone?80:compact?96:120,child:ClipRRect(borderRadius:BorderRadius.circular(18),child:Image.asset('assets/images/3d/robot_white.png',fit:BoxFit.cover,alignment:Alignment.topCenter,errorBuilder:(_,__,___)=>const SizedBox.shrink()))),
       ])):const Icon(Icons.auto_graph_rounded,color:Color(0x66FFFFFF),size:220)),

     Positioned(left:compact?13:22,top:compact?14:20,right:landscapePhone?150:compact?100:width<760?130:190,
      child:GlassCard(
       padding:EdgeInsets.symmetric(horizontal:compact?13:18,vertical:compact?12:16),
       borderRadius:23,opacity:0.82,blur:10,
       child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('⭐ $title',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?18:25,fontWeight:FontWeight.w900,color:const Color(0xFF123A80),height:1.1)),
        const SizedBox(height:6),
        Text(subtitle,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?11:14,fontWeight:FontWeight.w800,color:const Color(0xFF183D7A),height:1.25)),
       ]),
      )),
     Positioned(left:compact?13:22,bottom:compact?14:22,
      child:Material(
       color:Colors.transparent,
       child:InkWell(
        borderRadius:BorderRadius.circular(30),
        onTap:()=>_open(SubjectScreen(subject:subjects.firstWhere((s)=>s.isAvailableFor(_class)),schoolClass:_class)),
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
 Widget _stat(String icon,String title,String value,{double? width})=>SizedBox(width:width,child:GlassCard(
  padding:const EdgeInsets.symmetric(horizontal:10,vertical:9),
  borderRadius:17,opacity:0.62,blur:12,
  child:Row(children:[
   Text(icon,style:const TextStyle(fontSize:20)),
   const SizedBox(width:7),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:9,fontWeight:FontWeight.w800,color:Color(0xFF6D7F98))),
    Text(value,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w900,color:Color(0xFF1D3F6C))),
   ])),
  ]),
 ));
}


class _AchievementMedal extends StatelessWidget {
 const _AchievementMedal({required this.assetPath,required this.label});
 final String assetPath;
 final String label;
 @override Widget build(BuildContext context)=>ClayCard(color:Colors.white,padding:const EdgeInsets.all(10),onTap:()=>_showMedal(context),child:Column(mainAxisSize:MainAxisSize.min,children:[
  Image.asset(assetPath,width:42,height:42,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.workspace_premium_rounded,color:Color(0xFFFFB82E),size:34)),
  const SizedBox(height:5),
  Flexible(child:Text(label,textAlign:TextAlign.center,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w800,color:Color(0xFF536B8A))))]));
 void _showMedal(BuildContext context){
  showDialog<void>(context:context,builder:(context)=>AlertDialog(
   title:Text(label),
   content:Column(mainAxisSize:MainAxisSize.min,children:[
    Image.asset(assetPath,width:96,height:96,fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.workspace_premium_rounded,color:Color(0xFFFFB82E),size:72)),
    const SizedBox(height:12),
    Text('Условие получения: продолжай учиться и собирать звёзды в медаль $label.',textAlign:TextAlign.center),
   ]),
   actions:[TextButton(onPressed:()=>Navigator.of(context).pop(),child:const Text('Понятно'))],
  ));
 }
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
