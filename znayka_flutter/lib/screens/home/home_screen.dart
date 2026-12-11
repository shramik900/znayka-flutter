import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../data/subjects.dart';
import '../../core/widgets/clay_card.dart';
import '../subject/subject_screen.dart';
import '../olympiads/olympiads_screen.dart';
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
    final orientation = MediaQuery.of(context).orientation;
    final phoneLandscape = orientation == Orientation.landscape &&
        viewport.maxHeight <= 500 && viewport.maxWidth < 1024;
    final wide = phoneLandscape ||
        viewport.maxWidth >= 1100 ||
        (viewport.maxWidth >= 768 && orientation == Orientation.landscape);
    final background=BoxDecoration(
     gradient:LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:_class<=4
       ?[const Color(0xFFEAF5FF),const Color(0xFFF3F5FF),const Color(0xFFFFF3F4)]
       :[const Color(0xFFEAF2FA),const Color(0xFFE9F0F8),const Color(0xFFF4F6FA)],
     ),
    );
    return Scaffold(
     drawer:wide?null:_drawer(),
     appBar:wide?null:AppBar(
      title:Row(children:[
       const Text('Знайка',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF153E80))),
       const SizedBox(width:9),
       Container(padding:const EdgeInsets.symmetric(horizontal:9,vertical:4),decoration:BoxDecoration(color:const Color(0xFFE8F3FF),borderRadius:BorderRadius.circular(20)),child:Text(['Школа','Олимпиады','Игры','Мои ошибки','Настройки','Открытия'][_tab],style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800,color:Color(0xFF347BC0)))),
      ]),
      actions:[
       IconButton(tooltip:'Уведомления',onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Новых уведомлений пока нет'))),icon:const Icon(Icons.notifications_none_rounded,color:Color(0xFF24558D))),
       Padding(padding:const EdgeInsets.only(right:14),child:Center(child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),boxShadow:const[BoxShadow(color:Color(0x14335D91),blurRadius:9,offset:Offset(0,3))]),child:Text('⭐ ${SaveManager.instance.stars}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF244B7D)))))),
      ],
     ),
     body:Container(
      decoration:background,
      child:wide
       ?Row(children:[
         phoneLandscape ? _compactSidebar() : _desktopSidebar(),
         Expanded(child:Column(children:[
          _wideTopBar(compact: phoneLandscape),
          Expanded(child:pages[_tab]),
         ])),
        ])
       :pages[_tab],
     ),
     bottomNavigationBar:wide?null:NavigationBar(
      selectedIndex:_tab <= 2 ? _tab : 0,
      onDestinationSelected:(v)=>setState(()=>_tab=v),
      destinations:const[
       NavigationDestination(icon:Icon(Icons.school_outlined),label:'Начать обучение'),
       NavigationDestination(icon:Icon(Icons.emoji_events_outlined),label:'Олимпиады'),
       NavigationDestination(icon:Icon(Icons.sports_esports_outlined),label:'Игры'),
      ],
     ),
    );
   }),
  );
 }
 Widget _desktopSidebar()=>Container(
  width:280,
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
     SizedBox(height:65,child:SvgPicture.asset('assets/images/brand_cap.svg')),
     const Text('Знайка',style:TextStyle(fontSize:28,fontWeight:FontWeight.w900,color:Color(0xFF123A80))),
     const Text('Учись. Играй. Развивайся!',style:TextStyle(fontSize:10,color:Color(0xFF60789E),fontWeight:FontWeight.w700)),
    ]),
   ),
   const SizedBox(height:18),
   _sideItem('Главная',Icons.home_rounded,0),
   _sideItem('Школа',Icons.menu_book_rounded,0),
   _sideItem('Классы',Icons.grid_view_rounded,0,onTap:_chooseClass),
   _sideItem('Олимпиады',Icons.emoji_events_rounded,1),
   _sideItem('Экзамены',Icons.assignment_rounded,1),
   _sideItem('Игры',Icons.sports_esports_rounded,2),
   _sideItem('Достижения',Icons.workspace_premium_rounded,5),
   _sideItem('Настройки',Icons.settings_rounded,4),
   _sideItem('Помощь',Icons.support_agent_rounded,5,onTap:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Раздел помощи скоро откроется')))),
   const Spacer(),
   Material(
    color:Colors.transparent,
    child:InkWell(
     borderRadius:BorderRadius.circular(20),
     onTap:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Бонусы и награды скоро появятся'))),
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
 Widget _compactSidebar()=>Container(
  width:64,
  margin:const EdgeInsets.fromLTRB(6,8,0,8),
  decoration:BoxDecoration(
   color:Colors.white.withOpacity(.92),
   borderRadius:BorderRadius.circular(22),
   border:Border.all(color:Colors.white,width:1.5),
   boxShadow:const[BoxShadow(color:Color(0x18345D91),blurRadius:14,offset:Offset(0,5))],
  ),
  child:SafeArea(
   child:Column(children:[
    const Padding(
     padding:EdgeInsets.symmetric(vertical:10),
     child:Icon(Icons.school_rounded,color:Color(0xFF1689F5),size:27),
    ),
    Expanded(child:NavigationRail(
     minWidth:64,
     groupAlignment:-0.85,
     labelType:NavigationRailLabelType.none,
     backgroundColor:Colors.transparent,
     selectedIndex:_tab,
     onDestinationSelected:(value)=>setState(()=>_tab=value),
     destinations:const[
      NavigationRailDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home_rounded),label:Text('Главная')),
      NavigationRailDestination(icon:Icon(Icons.emoji_events_outlined),selectedIcon:Icon(Icons.emoji_events_rounded),label:Text('Олимпиады')),
      NavigationRailDestination(icon:Icon(Icons.sports_esports_outlined),selectedIcon:Icon(Icons.sports_esports_rounded),label:Text('Игры')),
      NavigationRailDestination(icon:Icon(Icons.assignment_late_outlined),selectedIcon:Icon(Icons.assignment_late_rounded),label:Text('Ошибки')),
      NavigationRailDestination(icon:Icon(Icons.settings_outlined),selectedIcon:Icon(Icons.settings_rounded),label:Text('Настройки')),
      NavigationRailDestination(icon:Icon(Icons.explore_outlined),selectedIcon:Icon(Icons.explore_rounded),label:Text('Открытия')),
     ],
    )),
   ]),
  ),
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
 Widget _wideTopBar({bool compact=false})=>Padding(
  padding:EdgeInsets.fromLTRB(compact?12:24,compact?7:18,compact?12:26,compact?4:8),
  child:Row(children:[
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(['ТВОЯ УЧЕБНАЯ ВСЕЛЕННАЯ','ОЛИМПИАДЫ И ПОБЕДЫ','ВРЕМЯ ИГРАТЬ И УЧИТЬСЯ','РАБОТАЕМ НАД ОШИБКАМИ','НАСТРОЙКИ','МИР ОТКРЫТИЙ'][_tab],style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.1,color:Color(0xFF6480A4))),
    const SizedBox(height:3),
    Text(['Привет, Знайка!','Покажи, на что ты способен!','Прокачай свои навыки!','Каждая ошибка — шаг вперёд!','Всё под твоим контролем','Исследуй новое каждый день'][_tab],maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?17:24,fontWeight:FontWeight.w900,color:const Color(0xFF173B70))),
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
    child:Column(children:[SizedBox(height:72,child:SvgPicture.asset('assets/images/brand_cap.svg')),const Text('Знайка',style:TextStyle(fontSize:29,fontWeight:FontWeight.w900,color:Color(0xFF123A80))),const Text('Учиться интересно!',style:TextStyle(color:Color(0xFF60789E),fontWeight:FontWeight.w700))])),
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
   _drawerItem('Дошкольникам','🧸',7,onTap:(){Navigator.pop(context);_open(const PreschoolScreen());}),
   _drawerItem('Олимпиады','🏆',1),
   _drawerItem('Экзамены','📝',1),
   _drawerItem('Игры','🎮',2),
   _drawerItem('Мир открытий','🌈',5),
   _drawerItem('Настройки','⚙️',4),
   _drawerItem('Работа над ошибками','🎯',3),
   const SizedBox(height:10),
   _drawerItem('Избранное','💙',0),
   _drawerItem('Быстрый доступ','⚡',5),
   _drawerItem('Профиль и достижения','🏅',5),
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
  final active=_tab==tab;
  return Padding(padding:const EdgeInsets.only(bottom:8),child:Material(color:active?const Color(0xFF1689F5):Colors.white.withOpacity(.62),borderRadius:BorderRadius.circular(21),elevation:active?7:1,
   child:InkWell(borderRadius:BorderRadius.circular(21),onTap:onTap??(){
    if(tab<0||tab>=6)return;
    setState(()=>_tab=tab);Navigator.pop(context);
   },child:Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),child:Row(children:[
    Container(width:44,height:44,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Colors.white,Color(0xFFE1EEFF)]),borderRadius:BorderRadius.circular(15),boxShadow:const[BoxShadow(color:Color(0x223B69A4),blurRadius:7,offset:Offset(0,3))]),child:Center(child:Text(emoji,style:const TextStyle(fontSize:26)))),
    const SizedBox(width:12),Expanded(child:Text(title,style:TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:active?Colors.white:const Color(0xFF18345F)))),
    if(active)const Icon(Icons.chevron_right,color:Colors.white),
   ])))));
 }
 Future<void> _chooseClass()async{
  if(Scaffold.maybeOf(context)?.isDrawerOpen??false)Navigator.pop(context);
  final selected=await showModalBottomSheet<int>(context:context,backgroundColor:Colors.transparent,builder:(ctx)=>Container(padding:const EdgeInsets.all(20),decoration:const BoxDecoration(color:Color(0xFFF3F8FF),borderRadius:BorderRadius.vertical(top:Radius.circular(28))),
   child:Column(mainAxisSize:MainAxisSize.min,children:[const Text('Выбери класс',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),const SizedBox(height:14),Wrap(spacing:9,runSpacing:9,children:[for(var g=1;g<=11;g++)ChoiceChip(label:Text('$g класс'),selected:_class==g,onSelected:(_)=>Navigator.pop(ctx,g))])])));
  if(selected!=null){await SaveManager.instance.setSchoolClass(selected);if(mounted)setState(()=>_class=selected);}
 }
 Future<void> _confirmExit()async{
  final exit=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Выйти из Знайки?'),content:const Text('Ты можешь вернуться к занятиям в любое время.'),actions:[
   TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Остаться')),
   FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Выйти'))]));
  if(exit==true)await SystemNavigator.pop();
 }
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
  final compact=width<560;
  final screenWidth=MediaQuery.of(context).size.width;
  final landscapePhone=MediaQuery.of(context).orientation==Orientation.landscape &&
      MediaQuery.of(context).size.height<=500;
  final columns=landscapePhone?3:screenWidth>=1200?5:screenWidth>=768?3:screenWidth>=480?2:1;
  final gridSpacing=landscapePhone?12:compact?12:24;
  return SingleChildScrollView(
   padding:EdgeInsets.fromLTRB(compact?14:22,compact?12:16,compact?14:22,28),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    _hero(width),
    if(compact || width < 1050)...[const SizedBox(height:12),_heroStats()],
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
    GridView.builder(
     shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
     gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount:columns,crossAxisSpacing:gridSpacing,mainAxisSpacing:gridSpacing,
      childAspectRatio:landscapePhone?1.0:(1/1.2),
     ),
     itemCount:available.length,
     itemBuilder:(ctx,i){
      final subject=available[i];
      return ClayCard(
       color:subject.color,
       padding:const EdgeInsets.fromLTRB(12,13,12,11),
       onTap:()=>_open(SubjectScreen(subject:subject,schoolClass:_class)),
       child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
        Row(children:[
         Container(width:47,height:47,decoration:BoxDecoration(color:Colors.white.withOpacity(.24),borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white.withOpacity(.4))),child:Icon(subject.icon,color:Colors.white,size:27)),
         const Spacer(),
         Icon(Icons.arrow_outward_rounded,color:Colors.white.withOpacity(.9),size:18),
        ]),
        Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
         Text(subject.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14,height:1.08)),
         const SizedBox(height:4),
         Text(subject.description,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:Colors.white.withOpacity(.94),fontWeight:FontWeight.w600,fontSize:10,height:1.15)),
        ]),
       ]),
      );
     },
    ),
    const SizedBox(height:18),
    _olympiadBanner(),
    const SizedBox(height:13),
    _featureCards(),
    if(compact)...[const SizedBox(height:13),_progressCard()],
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
     const SizedBox(width:62,height:62,child:Center(child:Text('🐱',style:TextStyle(fontSize:48)))),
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
 Widget _featureCard(String title,String subtitle,IconData icon,List<Color> colors,VoidCallback onTap)=>Material(
  color:Colors.transparent,
  child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(23),child:Ink(
   padding:const EdgeInsets.all(15),
   decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:colors),borderRadius:BorderRadius.circular(23),boxShadow:const[BoxShadow(color:Color(0x283D4D9A),blurRadius:13,offset:Offset(0,6))]),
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
        child:const Icon(Icons.emoji_events_rounded,color:Color(0xFFFFD76A),size:34),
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
  final compact=width<560;
  final younger=_class<=7;
  final title=younger?'Привет, Знайка!':_class<=9?'Твоя территория знаний':'Персональный учебный центр';
  final subtitle=younger?'Сегодня отличный день для новых открытий! 🚀':_class<=9?'Исследуй темы, тренируйся и достигай целей':'Планируй подготовку и отслеживай результат';
  return Container(
   height:compact?280:350,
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
      child:MediaQuery.of(context).size.width>=1024
       ?const _AnimatedSky()
       :const CustomPaint(painter:_ZnaykaSkyPainter()),
     ),
     Positioned(right:compact?-28:-2,bottom:compact?-12:-20,width:compact?205:width<800?250:330,height:compact?230:width<800?275:330,
      child:younger
       ?TweenAnimationBuilder<double>(
        tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:950),curve:Curves.elasticOut,
        builder:(context,value,child)=>Transform.translate(
         offset:Offset(0,-14*(1-value)),
         child:Transform.scale(scale:.88+.12*value,child:child),
        ),
        child:SvgPicture.asset('assets/images/hero_mascot.svg',fit:BoxFit.contain),
       )
       :const Icon(Icons.auto_graph_rounded,color:Color(0x66FFFFFF),size:220)),
     if(younger)Positioned(right:compact?78:width<800?155:205,bottom:compact?13:20,width:compact?76:width<800?94:112,height:compact?116:width<800?142:166,child:const _ZnaykaRobot()),
     Positioned(left:compact?13:22,top:compact?14:20,right:compact?100:width<760?130:190,
      child:Container(
       padding:EdgeInsets.symmetric(horizontal:compact?13:18,vertical:compact?12:16),
       decoration:BoxDecoration(color:Colors.white.withOpacity(.94),borderRadius:BorderRadius.circular(23),border:Border.all(color:Colors.white,width:1.5),boxShadow:const[BoxShadow(color:Color(0x30304C83),blurRadius:14,offset:Offset(0,5))]),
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

class _AnimatedSky extends StatefulWidget {
 const _AnimatedSky();
 @override
 State<_AnimatedSky> createState() => _AnimatedSkyState();
}

class _AnimatedSkyState extends State<_AnimatedSky>
    with SingleTickerProviderStateMixin {
 late final AnimationController _controller;

 @override
 void initState() {
  super.initState();
  _controller = AnimationController(
   vsync: this,
   duration: const Duration(seconds: 28),
  )..repeat();
 }

 @override
 void dispose() {
  _controller.dispose();
  super.dispose();
 }

 @override
 Widget build(BuildContext context) => AnimatedBuilder(
  animation: _controller,
  builder: (context, child) => CustomPaint(
   painter: _ZnaykaSkyPainter(progress: _controller.value),
  ),
 );
}

class _ZnaykaSkyPainter extends CustomPainter {
 const _ZnaykaSkyPainter({this.progress = 0});
 final double progress;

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
  final islandDrift = math.sin(progress * math.pi * 2) * 5;
  island(size.width*.17,size.height*.60+islandDrift,size.width*.20,size.height*.20);
  island(size.width*.83,size.height*.64-islandDrift*.7,size.width*.17,size.height*.18);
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
  final points=<Offset>[
   Offset(size.width*.08,size.height*.18),Offset(size.width*.42,size.height*.12),
   Offset(size.width*.62,size.height*.30),Offset(size.width*.91,size.height*.44),
   Offset(size.width*.52,size.height*.78),Offset(size.width*.12,size.height*.72),
   Offset(size.width*.72,size.height*.88),Offset(size.width*.31,size.height*.42),
  ];
  for(var i=0;i<points.length;i++){
   final phase=progress*math.pi*2+i*.9;
   final p=points[i]+Offset(math.sin(phase)*4,math.cos(phase*1.2)*3);
   final r=i.isEven?2.8:1.8;
   final twinkle=(.58+.42*math.sin(phase)).clamp(0.0,1.0).toDouble();
   final star=Paint()..color=const Color(0xCCFFFFFF).withOpacity(twinkle);
   canvas.drawCircle(p,r,star);
   if(i%3==0){
    final shine=Paint()..color=const Color(0x77FFFFFF)..strokeWidth=1.2;
    canvas.drawLine(Offset(p.dx-r*2.2,p.dy),Offset(p.dx+r*2.2,p.dy),shine);
    canvas.drawLine(Offset(p.dx,p.dy-r*2.2),Offset(p.dx,p.dy+r*2.2),shine);
   }
  }
  final planet=Paint()..color=const Color(0x55FFC8F2);
  final orbit=Paint()..color=const Color(0x88FFFFFF)..style=PaintingStyle.stroke..strokeWidth=2;
  final planetCenter=Offset(size.width*.88,size.height*.17);
  canvas.save();
  canvas.translate(planetCenter.dx,planetCenter.dy);
  canvas.rotate(progress*math.pi*2);
  canvas.drawCircle(Offset.zero,size.height*.055,planet);
  canvas.drawOval(Rect.fromCenter(center:Offset.zero,width:size.height*.20,height:size.height*.065),orbit);
  canvas.restore();
 }
 @override
 bool shouldRepaint(covariant _ZnaykaSkyPainter oldDelegate)=>oldDelegate.progress!=progress;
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
