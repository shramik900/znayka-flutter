import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/services/save_manager.dart';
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
    final wide=viewport.maxWidth>=1100;
    final background=BoxDecoration(
     gradient:LinearGradient(
      begin:Alignment.topLeft,end:Alignment.bottomRight,
      colors:const [Color(0xFFF8FCFF),Color(0xFFEAF5FF),Color(0xFFDCEEFF)],
     ),
    );
    return Scaffold(
     drawer:wide?null:_drawer(),
     appBar:wide?null:AppBar(
      title:const Text('Знайка',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF153E80))),
      actions:[
       IconButton(tooltip:'Уведомления',onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Новых уведомлений пока нет'))),icon:const Icon(Icons.notifications_none_rounded,color:Color(0xFF24558D))),
       Padding(padding:const EdgeInsets.only(right:14),child:Center(child:Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),boxShadow:const[BoxShadow(color:Color(0x14335D91),blurRadius:9,offset:Offset(0,3))]),child:Text('⭐ ${SaveManager.instance.stars}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF244B7D)))))),
      ],
     ),
     body:Container(
      decoration:background,
      child:Stack(children:[
       const Positioned.fill(child:CustomPaint(painter:_ArchiveCloudPainter())),
       wide
        ?Row(children:[
          _desktopSidebar(),
          Expanded(child:Column(children:[
           if(_tab!=0) _wideTopBar(),
           Expanded(child:pages[_tab]),
          ])),
         ])
        :pages[_tab],
      ]),
     ),

    );
   }),
  );
 }
 Widget _desktopSidebar()=>Container(
  width:248,
  margin:const EdgeInsets.fromLTRB(14,14,0,14),
  padding:const EdgeInsets.all(13),
  decoration:BoxDecoration(
   color:Colors.white.withOpacity(.94),
   borderRadius:BorderRadius.circular(29),
   border:Border.all(color:const Color(0xFFE5EFFB),width:1.4),
   boxShadow:const[BoxShadow(color:Color(0x18345D91),blurRadius:24,offset:Offset(0,9))],
  ),
  child:SingleChildScrollView(child:Column(children:[
   Container(
    width:double.infinity,
    padding:const EdgeInsets.fromLTRB(12,15,12,14),
    decoration:BoxDecoration(
     gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFE5F3FF),Color(0xFFF1ECFF)]),
     borderRadius:BorderRadius.circular(23),
     border:Border.all(color:Colors.white,width:1.5),
    ),
    child:Column(children:[
     Container(
      width:67,height:67,
      padding:const EdgeInsets.all(5),
      decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(21),boxShadow:const[BoxShadow(color:Color(0x1F3865A0),blurRadius:12,offset:Offset(0,4))]),
      child:SvgPicture.asset('assets/images/brand_cap.svg'),
     ),
     const SizedBox(height:8),
     const Text('Знайка',style:TextStyle(fontSize:27,fontWeight:FontWeight.w900,color:Color(0xFF123A80),letterSpacing:-.5)),
     const SizedBox(height:2),
     const Text('ТВОЯ ТЕРРИТОРИЯ ЗНАНИЙ',style:TextStyle(fontSize:8,letterSpacing:1.1,color:Color(0xFF6882A5),fontWeight:FontWeight.w900)),
    ]),
   ),
   const SizedBox(height:19),
   _menuSection('ОБУЧЕНИЕ'),
   _sideItem('Школа',Icons.menu_book_rounded,0),
   _sideItem('Классы',Icons.grid_view_rounded,0,onTap:_chooseClass),
   _sideItem('Олимпиады',Icons.emoji_events_rounded,1),
   _sideItem('Экзамены',Icons.assignment_rounded,1),
   _sideItem('Игры',Icons.sports_esports_rounded,2),
   const SizedBox(height:8),
   _menuSection('МОИ РЕЗУЛЬТАТЫ'),
   _sideItem('Работа над ошибками',Icons.track_changes_rounded,3),
   _sideItem('Избранное',Icons.favorite_rounded,0),
   _sideItem('Быстрый доступ',Icons.flash_on_rounded,5),
   _sideItem('Достижения',Icons.workspace_premium_rounded,5),
   _sideItem('Открытия',Icons.explore_rounded,5),
   const SizedBox(height:10),
   _desktopClassSelector(),
   const SizedBox(height:9),
   _desktopProfile(),
   const SizedBox(height:8),
   _sideItem('Настройки',Icons.settings_rounded,4),
  ])),
 );
 Widget _menuSection(String title)=>Padding(
  padding:const EdgeInsets.fromLTRB(10,7,8,8),
  child:Align(alignment:Alignment.centerLeft,child:Text(title,style:const TextStyle(fontSize:9,letterSpacing:1.25,fontWeight:FontWeight.w900,color:Color(0xFF91A3BA)))),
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
   SizedBox(width:38,height:38,child:SvgPicture.asset('assets/images/profile_child.svg')),
   const SizedBox(width:9),
   Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    const Text('Мой профиль',style:TextStyle(fontSize:11,fontWeight:FontWeight.w900,color:Color(0xFF1C3D68))),
    Text('⭐ ${SaveManager.instance.stars} звёзд',style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:Color(0xFF6D7F98))),
   ])),
  ]),
 );
 Widget _sideItem(String title,IconData icon,int tab,{VoidCallback? onTap}){
  final active=switch(title){
   'Школа'=>_tab==0,
   'Олимпиады'=>_tab==1,
   'Игры'=>_tab==2,
   'Работа над ошибками'=>_tab==3,
   'Настройки'=>_tab==4,
   'Быстрый доступ'=>_tab==5,
   _=>false,
  };
  return Padding(
   padding:const EdgeInsets.only(bottom:5),
   child:Material(
    color:active?const Color(0xFF167FE5):Colors.transparent,
    borderRadius:BorderRadius.circular(15),
    child:InkWell(
     borderRadius:BorderRadius.circular(15),
     onTap:onTap??()=>setState(()=>_tab=tab),
     child:AnimatedContainer(
      duration:const Duration(milliseconds:180),
      padding:const EdgeInsets.symmetric(horizontal:11,vertical:10),
      decoration:BoxDecoration(
       borderRadius:BorderRadius.circular(15),
       gradient:active?const LinearGradient(colors:[Color(0xFF258FF2),Color(0xFF1769D2)]):null,
       border:Border.all(color:active?Colors.transparent:const Color(0xFFF0F4FA)),
      ),
      child:Row(children:[
       Icon(icon,color:active?Colors.white:const Color(0xFF5482B4),size:20),
       const SizedBox(width:11),
       Expanded(child:Text(title,style:TextStyle(color:active?Colors.white:const Color(0xFF29496F),fontSize:11.5,fontWeight:FontWeight.w800))),
       if(active)Container(width:6,height:6,decoration:const BoxDecoration(color:Colors.white,shape:BoxShape.circle)),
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
    Text(['ТВОЯ УЧЕБНАЯ ВСЕЛЕННАЯ','ОЛИМПИАДЫ И ПОБЕДЫ','ВРЕМЯ ИГРАТЬ И УЧИТЬСЯ','РАБОТАЕМ НАД ОШИБКАМИ','НАСТРОЙКИ','МИР ОТКРЫТИЙ'][_tab],style:const TextStyle(fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.1,color:Color(0xFF6480A4))),
    const SizedBox(height:3),
    Text(['Привет, Знайка!','Покажи, на что ты способен!','Прокачай свои навыки!','Каждая ошибка — шаг вперёд!','Всё под твоим контролем','Исследуй новое каждый день'][_tab],style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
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
 Widget _drawer()=>Drawer(
  width:294,
  elevation:0,
  backgroundColor:const Color(0xFFF2F7FF),
  child:Container(
   decoration:const BoxDecoration(
    gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFF4FAFF),Color(0xFFE8F3FF),Color(0xFFF0ECFF)]),
   ),
   child:SafeArea(child:Column(children:[
    Padding(
     padding:const EdgeInsets.fromLTRB(14,12,14,13),
     child:Container(
      width:double.infinity,
      padding:const EdgeInsets.fromLTRB(12,14,12,13),
      decoration:BoxDecoration(
       color:Colors.white,
       borderRadius:BorderRadius.circular(24),
       border:Border.all(color:const Color(0xFFE5EFFB)),
       boxShadow:const[BoxShadow(color:Color(0x1B345B91),blurRadius:15,offset:Offset(0,5))],
      ),
      child:Row(children:[
       Container(width:59,height:59,padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:const Color(0xFFEAF4FF),borderRadius:BorderRadius.circular(18)),child:SvgPicture.asset('assets/images/brand_cap.svg')),
       const SizedBox(width:12),
       const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text('Знайка',style:TextStyle(fontSize:25,fontWeight:FontWeight.w900,color:Color(0xFF123A80),height:1.05)),
        SizedBox(height:4),
        Text('Учись. Играй. Развивайся!',style:TextStyle(fontSize:10,color:Color(0xFF7186A3),fontWeight:FontWeight.w700)),
       ])),
      ]),
     ),
    ),
    Padding(
     padding:const EdgeInsets.symmetric(horizontal:14),
     child:Material(
      color:Colors.white,borderRadius:BorderRadius.circular(17),
      child:InkWell(
       borderRadius:BorderRadius.circular(17),onTap:_chooseClass,
       child:Padding(padding:const EdgeInsets.symmetric(horizontal:13,vertical:12),child:Row(children:[
        Container(width:34,height:34,decoration:BoxDecoration(color:const Color(0xFFEAF4FF),borderRadius:BorderRadius.circular(11)),child:const Icon(Icons.school_rounded,color:Color(0xFF287BC7),size:20)),
        const SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
         const Text('МОЙ КЛАСС',style:TextStyle(fontSize:8,letterSpacing:1,color:Color(0xFF8A9CB2),fontWeight:FontWeight.w900)),
         Text('$_class класс',style:const TextStyle(fontSize:13,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
        ])),
        const Icon(Icons.expand_more_rounded,color:Color(0xFF287BC7)),
       ])),
      ),
     ),
    ),
    const SizedBox(height:10),
    Expanded(child:ListView(
     padding:const EdgeInsets.fromLTRB(14,0,14,14),
     children:[
      _drawerSection('ОБУЧЕНИЕ'),
      _drawerItem('Главная','🏠',0),
      _drawerItem('Школа','🎓',0),
      _drawerItem('Классы','🔢',0,onTap:_chooseClass),
      _drawerItem('Олимпиады','🏆',1),
      _drawerItem('Экзамены','📝',1),
      _drawerItem('Игры','🎮',2),
      _drawerItem('Дошкольникам','🧸',0,onTap:(){Navigator.pop(context);_open(const PreschoolScreen());}),
      const SizedBox(height:8),
      _drawerSection('ЕЩЁ'),
      _drawerItem('Мир открытий','🌍',5),
      _drawerItem('Работа над ошибками','🎯',3),
      _drawerItem('Настройки','⚙️',4),
      _drawerItem('Помощь','🛟',4),
      const SizedBox(height:10),
      Container(
       padding:const EdgeInsets.all(14),
       decoration:BoxDecoration(
        gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF8C4DEB),Color(0xFF4B43C9)]),
        borderRadius:BorderRadius.circular(19),
        boxShadow:const[BoxShadow(color:Color(0x333D2DA0),blurRadius:12,offset:Offset(0,5))],
       ),
       child:const Row(children:[
        Text('🎁',style:TextStyle(fontSize:27)),
        SizedBox(width:10),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
         Text('Бонусы и награды',style:TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w900)),
         SizedBox(height:2),
         Text('Собирай звёзды за занятия',style:TextStyle(color:Color(0xFFEDE7FF),fontSize:10,fontWeight:FontWeight.w600)),
        ])),
        Icon(Icons.arrow_forward_rounded,color:Colors.white,size:19),
       ]),
      ),
     ],
    )),
   ])),
  ),
 );
 Widget _drawerSection(String title)=>Padding(
  padding:const EdgeInsets.fromLTRB(9,8,8,7),
  child:Text(title,style:const TextStyle(fontSize:9,letterSpacing:1.2,fontWeight:FontWeight.w900,color:Color(0xFF91A3BA))),
 );

 Widget _drawerItem(String title,String emoji,int tab,{VoidCallback? onTap}){
  final active=switch(title){
   'Главная'=>_tab==0,
   'Школа'=>false,
   'Олимпиады'=>_tab==1,
   'Игры'=>_tab==2,
   'Работа над ошибками'=>_tab==3,
   'Настройки'=>_tab==4,
   'Мир открытий'=>_tab==5,
   _=>false,
  };
  return Padding(
   padding:const EdgeInsets.only(bottom:5),
   child:Material(
    color:active?const Color(0xFF167FE5):Colors.white.withOpacity(.76),
    borderRadius:BorderRadius.circular(15),
    child:InkWell(
     borderRadius:BorderRadius.circular(15),
     onTap:onTap??(){
      if(tab<0||tab>=6)return;
      setState(()=>_tab=tab);
      Navigator.pop(context);
     },
     child:AnimatedContainer(
      duration:const Duration(milliseconds:170),
      padding:const EdgeInsets.symmetric(horizontal:11,vertical:10),
      decoration:BoxDecoration(borderRadius:BorderRadius.circular(15),border:Border.all(color:active?Colors.transparent:const Color(0xFFE8EFF8))),
      child:Row(children:[
       SizedBox(width:34,child:Text(emoji,textAlign:TextAlign.center,style:const TextStyle(fontSize:21))),
       const SizedBox(width:10),
       Expanded(child:Text(title,style:TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:active?Colors.white:const Color(0xFF29496F)))),
       if(active)const Icon(Icons.chevron_right_rounded,color:Colors.white,size:20),
      ]),
     ),
    ),
   ),
  );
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
  final orientation=MediaQuery.of(context).orientation;
  // On landscape phones/tablets, use the extra horizontal space instead of
  // stacking the profile below the lesson catalogue.
  final showDashboard=c.maxWidth>=760 &&
   (orientation==Orientation.landscape || c.maxWidth>=1050);
  if(showDashboard){
   final dashboardWidth=c.maxWidth<900?250.0:286.0;
   return Row(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Expanded(child:_schoolMain(c.maxWidth-dashboardWidth-12)),
    SizedBox(width:dashboardWidth,child:_rightDashboard()),
   ]);
  }
  return _schoolMain(c.maxWidth);
 });
 Widget _schoolMain(double width){
  final available=subjects.where((s)=>s.isAvailableFor(_class)).toList();
  final compact=width<560;
  final columns=width>1100?5:width>900?4:width>620?3:2;
  return SingleChildScrollView(
   padding:EdgeInsets.fromLTRB(compact?14:24,compact?12:20,compact?14:24,30),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    _hero(width),
    if(compact)...[
     const SizedBox(height:13),
     _heroStats(),
    ],
    SizedBox(height:compact?23:28),
    Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('ТВОЁ ОБУЧЕНИЕ',style:TextStyle(fontSize:9,letterSpacing:1.45,fontWeight:FontWeight.w900,color:Color(0xFF7C96B5))),
      const SizedBox(height:4),
      Text('Школьные предметы',style:TextStyle(fontSize:compact?20:25,fontWeight:FontWeight.w900,color:const Color(0xFF17345F),letterSpacing:-.4)),
      const SizedBox(height:3),
      Text('Выбери предмет и продолжай открывать новое',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?10:12,color:const Color(0xFF71829B),fontWeight:FontWeight.w600)),
     ])),
     const SizedBox(width:8),
     Container(
      padding:EdgeInsets.symmetric(horizontal:compact?7:11,vertical:compact?2:4),
      decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFDCE7F5)),boxShadow:const[BoxShadow(color:Color(0x10345B91),blurRadius:8,offset:Offset(0,3))]),
      child:DropdownButton<int>(
       value:_class,underline:const SizedBox.shrink(),borderRadius:BorderRadius.circular(16),
       icon:const Icon(Icons.keyboard_arrow_down_rounded,color:Color(0xFF367EC7)),
       style:TextStyle(fontSize:compact?11:13,fontWeight:FontWeight.w800,color:const Color(0xFF263746)),
       items:[for(int i=1;i<=11;i++)DropdownMenuItem(value:i,child:Text('$i класс'))],
       onChanged:(v)async{if(v!=null){await SaveManager.instance.setSchoolClass(v);if(mounted)setState(()=>_class=v);}},
      ),
     ),
    ]),
    const SizedBox(height:13),
    GridView.builder(
     shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),
     gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount:columns,
      crossAxisSpacing:compact?11:15,
      mainAxisSpacing:compact?12:15,
      childAspectRatio:width>1100?1.12:width>620?1.08:1.04,
     ),
     itemCount:available.length,
     itemBuilder:(ctx,i){
      final subject=available[i];
      return ClayCard(
       color:subject.color,
       padding:EdgeInsets.fromLTRB(compact?9:12,compact?9:12,compact?9:12,compact?10:13),
       onTap:()=>_open(SubjectScreen(subject:subject,schoolClass:_class)),
       child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        Expanded(
         child:Center(
          child:Container(
           width:compact?78:100,
           height:compact?78:100,
           padding:const EdgeInsets.all(10),
           decoration:BoxDecoration(
            color:Colors.white.withOpacity(.93),
            shape:BoxShape.circle,
            border:Border.all(color:Colors.white,width:2.5),
            boxShadow:const[BoxShadow(color:Color(0x30304B8A),blurRadius:14,offset:Offset(0,6))],
           ),
           child:SvgPicture.asset(_subjectIllustration(subject.title),fit:BoxFit.contain),
          ),
         ),
        ),
        const SizedBox(height:7),
        Container(
         width:double.infinity,
         padding:EdgeInsets.symmetric(horizontal:6,vertical:compact?8:9),
         decoration:BoxDecoration(
          gradient:const LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFFFFFFF),Color(0xFFEAF4FF)]),
          borderRadius:BorderRadius.circular(15),
          border:Border.all(color:Colors.white,width:1.5),
          boxShadow:const[BoxShadow(color:Color(0x33304B8A),blurRadius:8,offset:Offset(0,4))],
         ),
         child:Column(mainAxisSize:MainAxisSize.min,children:[
          Text(subject.title,maxLines:2,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:TextStyle(color:const Color(0xFF173B70),fontWeight:FontWeight.w900,fontSize:compact?11.5:13,height:1.08)),
          if(!compact)...[
           const SizedBox(height:4),
           Text(subject.description,maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF71829B),fontWeight:FontWeight.w600,fontSize:9)),
          ],
         ]),
        ),
       ]),
      );
     },
    ),
    const SizedBox(height:20),
    _featureCards(),
    const SizedBox(height:13),
    _catCompanion(),
    if(compact)...[const SizedBox(height:13),_progressCard()],
   ]),
  );
 }

 Widget _rightDashboard(){
  final availableCount=subjects.where((s)=>s.isAvailableFor(_class)).length;
  return SingleChildScrollView(
   padding:const EdgeInsets.fromLTRB(8,14,20,24),
   child:Column(children:[
    Container(
     width:double.infinity,padding:const EdgeInsets.all(17),
     decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(25),border:Border.all(color:const Color(0xFFE1EAF6)),boxShadow:const[BoxShadow(color:Color(0x14345B91),blurRadius:15,offset:Offset(0,5))]),
     child:Column(children:[
      Container(
       width:76,height:76,
       decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFF0C8),Color(0xFFFFD98C)]),shape:BoxShape.circle,border:Border.all(color:Colors.white,width:3),boxShadow:const[BoxShadow(color:Color(0x25B87922),blurRadius:13,offset:Offset(0,5))]),
       child:Padding(padding:const EdgeInsets.all(5),child:SvgPicture.asset('assets/images/profile_child.svg')),
      ),
      const SizedBox(height:8),
      const Text('Мой профиль',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
      Text('$_class класс • Знайка',style:const TextStyle(fontSize:11,color:Color(0xFF71829B),fontWeight:FontWeight.w700)),
      const SizedBox(height:14),
      Container(
       padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),
       decoration:BoxDecoration(color:const Color(0xFFFFF7E4),borderRadius:BorderRadius.circular(16)),
       child:Row(children:[
        const Icon(Icons.stars_rounded,color:Color(0xFFFFB82E),size:27),
        const SizedBox(width:7),
        const Expanded(child:Text('Мои звёзды',style:TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:Color(0xFF79551D)))),
        Text('${SaveManager.instance.stars}',style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF9A6418))),
       ]),
      ),
     ]),
    ),
    const SizedBox(height:13),
    Container(
     width:double.infinity,padding:const EdgeInsets.all(17),
     decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(25),border:Border.all(color:const Color(0xFFE1EAF6)),boxShadow:const[BoxShadow(color:Color(0x14345B91),blurRadius:15,offset:Offset(0,5))]),
     child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Твой учебный маршрут',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
      const SizedBox(height:12),
      Row(children:[
       Expanded(child:_routeMetric(Icons.school_rounded,'Класс','$_class')),
       const SizedBox(width:9),
       Expanded(child:_routeMetric(Icons.menu_book_rounded,'Предметы','$availableCount')),
      ]),
      const SizedBox(height:12),
      const Text('Выбирай предмет, проходи темы и возвращайся к занятиям в удобном темпе.',style:TextStyle(fontSize:11,height:1.4,fontWeight:FontWeight.w700,color:Color(0xFF607895))),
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
      SizedBox(width:62,height:62,child:SvgPicture.asset('assets/images/owl_teacher.svg')),
     ]),
    ),
   ]),
  );
 }
 Widget _routeMetric(IconData icon,String label,String value)=>Container(
  padding:const EdgeInsets.symmetric(horizontal:9,vertical:11),
  decoration:BoxDecoration(color:const Color(0xFFF0F7FF),borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFDCEBFA))),
  child:Column(children:[
   Icon(icon,color:const Color(0xFF3489D0),size:23),
   const SizedBox(height:5),
   Text(value,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
   Text(label,style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:Color(0xFF71829B))),
  ]),
 );
 Widget _featureCards()=>LayoutBuilder(builder:(context,c){
  final compact=c.maxWidth<560;
  final cards=<Widget>[
   _featureCard('Олимпиады и соревнования','Покажи свои знания!',Icons.emoji_events_rounded,[const Color(0xFF9B4DE8),const Color(0xFF5424B9)],()=>setState(()=>_tab=1)),
   _featureCard('Игровые задания','Учись, играя!',Icons.sports_esports_rounded,[const Color(0xFF24C77A),const Color(0xFF078A68)],()=>setState(()=>_tab=2)),
   _featureCard('Развивающие игры','Весело и полезно!',Icons.card_giftcard_rounded,[const Color(0xFFFFA51E),const Color(0xFFE66B13)],()=>setState(()=>_tab=2)),
  ];
  return compact?Column(children:[for(var i=0;i<cards.length;i++)Padding(padding:EdgeInsets.only(bottom:i==cards.length-1?0:10),child:cards[i])]):Row(crossAxisAlignment:CrossAxisAlignment.start,children:[for(var i=0;i<cards.length;i++)Expanded(child:Padding(padding:EdgeInsets.only(right:i==cards.length-1?0:10),child:cards[i]))]);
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
  final subtitle=younger?'Сегодня отличный день для новых открытий!':_class<=9?'Исследуй темы, тренируйся и достигай целей':'Планируй подготовку и отслеживай результат';
  return Container(
   constraints:BoxConstraints(minHeight:compact?220:260),
   padding:EdgeInsets.fromLTRB(compact?17:27,compact?19:25,compact?7:18,compact?17:22),
   decoration:BoxDecoration(
    gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFF5FBFF),Color(0xFFDCEEFF),Color(0xFFE9E5FF)]),
    borderRadius:BorderRadius.circular(compact?28:34),
    border:Border.all(color:Colors.white.withOpacity(.88),width:2),
    boxShadow:const[BoxShadow(color:Color(0x44306AC2),blurRadius:25,offset:Offset(0,11))],
   ),
   child:Stack(children:[
    Positioned.fill(child:CustomPaint(painter:_ArchiveCloudPainter())),
    Positioned(right:compact?82:140,top:8,child:Container(width:8,height:8,decoration:const BoxDecoration(color:Color(0xFFFFD36A),shape:BoxShape.circle))),
    Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
      Container(
       padding:const EdgeInsets.symmetric(horizontal:10,vertical:6),
       decoration:BoxDecoration(color:const Color(0xFFE4F2FF),borderRadius:BorderRadius.circular(20),border:Border.all(color:Colors.white,width:1)),
       child:const Text('ТВОЯ УЧЕБНАЯ ВСЕЛЕННАЯ',style:TextStyle(fontSize:8,letterSpacing:1.05,fontWeight:FontWeight.w900,color:Color(0xFF4778AD))),
      ),
      const SizedBox(height:10),
      Text(title, maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?21:29,fontWeight:FontWeight.w900,color:const Color(0xFF173B70),height:1.04,letterSpacing:-.5)),
      const SizedBox(height:8),
      Text(subtitle,maxLines:3,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?10.5:13,fontWeight:FontWeight.w700,color:const Color(0xFF547397),height:1.35)),
      const SizedBox(height:14),
      _archiveCta(width),
      if(!compact)...[
       const SizedBox(height:14),
       _heroStats(),
      ],
     ])),
     SizedBox(
      width:compact?119:width<800?190:250,
      height:compact?166:width<800?210:240,
      child:Stack(alignment:Alignment.center,children:[
       Container(
        width:compact?108:width<800?166:210,
        height:compact?108:width<800?166:210,
        decoration:BoxDecoration(
         shape:BoxShape.circle,
         gradient:const RadialGradient(colors:[Color(0xDFFFFFFF),Color(0x22FFFFFF)]),
         border:Border.all(color:Colors.white.withOpacity(.72),width:2),
         boxShadow:const[BoxShadow(color:Color(0x223C75B5),blurRadius:18,offset:Offset(0,8))],
        ),
       ),
       SvgPicture.asset('assets/images/hero_mascot.svg',fit:BoxFit.contain),
      ]),
     ),
    ]),
   ]),
  );
 }

 Widget _archiveCta(double width)=>LayoutBuilder(builder:(context,constraints){
  final tight=constraints.maxWidth<220;
  final compact=constraints.maxWidth<320;
  return Align(
   alignment:Alignment.centerLeft,
   child:Material(
    color:Colors.transparent,
    child:InkWell(
     borderRadius:BorderRadius.circular(30),
     onTap:()=>_open(SubjectScreen(subject:subjects.firstWhere((s)=>s.isAvailableFor(_class)),schoolClass:_class)),
     child:Ink(
      padding:EdgeInsets.symmetric(horizontal:tight?12:compact?15:32,vertical:compact?10:16),
      decoration:BoxDecoration(
       gradient:const LinearGradient(colors:[Color(0xFFFFB021),Color(0xFFF97316)]),
       borderRadius:BorderRadius.circular(30),
       boxShadow:const[BoxShadow(color:Color(0x66F97316),blurRadius:17,offset:Offset(0,7))],
      ),
      child:Row(mainAxisSize:MainAxisSize.min,children:[
       Icon(Icons.play_circle_fill_rounded,color:Colors.white,size:compact?20:27),
       const SizedBox(width:7),
       Flexible(
        fit:FlexFit.loose,
        child:Text(tight?'Начать': 'Начать обучение',maxLines:1,softWrap:false,overflow:TextOverflow.ellipsis,
         style:TextStyle(color:Colors.white,fontSize:compact?12:17,fontWeight:FontWeight.w900)),
       ),
       if(!tight)...[
        const SizedBox(width:8),
        Icon(Icons.arrow_forward_rounded,color:Colors.white,size:compact?16:21),
       ],
      ]),
     ),
    ),
   ),
  );
 });
 String _subjectIllustration(String title){
  if(title.contains('Математика')||title.contains('Геометрия'))return 'assets/images/subject_math.svg';
  if(title.contains('Русский'))return 'assets/images/subject_russian.svg';
  if(title.contains('Татарская')||title.contains('Литератур'))return 'assets/images/subject_literature.svg';
  if(title.contains('Татарский'))return 'assets/images/subject_tatar.svg';
  if(title.contains('Физика'))return 'assets/images/subject_physics.svg';
  if(title.contains('Химия'))return 'assets/images/subject_chemistry.svg';
  if(title.contains('История'))return 'assets/images/subject_history.svg';
  if(title.contains('Информатика'))return 'assets/images/subject_computer.svg';
  if(title.contains('Биология'))return 'assets/images/subject_biology.svg';
  if(title.contains('География'))return 'assets/images/subject_geography.svg';
  if(title.contains('Окружающий'))return 'assets/images/subject_geography.svg';
  if(title.contains('Иностранный'))return 'assets/images/subject_computer.svg';
  if(title.contains('Музыка'))return 'assets/images/subject_literature.svg';
  if(title.contains('Изобраз'))return 'assets/images/subject_literature.svg';
  if(title.contains('Труд')||title.contains('Физическая'))return 'assets/images/subject_physics.svg';
  if(title.contains('Обществознание'))return 'assets/images/subject_history.svg';
  return 'assets/images/subject_math.svg';
 }
 String _subjectEmoji(String title){
  if(title.contains('Математика')||title.contains('Геометрия'))return '📐';
  if(title.contains('Русский')||title.contains('Литература'))return '📚';
  if(title.contains('Физика'))return '⚛️';
  if(title.contains('Химия'))return '🧪';
  if(title.contains('Биология'))return '🔬';
  if(title.contains('История'))return '🏛️';
  if(title.contains('География')||title.contains('Окружающий'))return '🌍';
  if(title.contains('Информатика'))return '💻';
  if(title.contains('Татарский язык'))return '📖';
  if(title.contains('Татарская'))return '🪶';
  if(title.contains('Иностранный'))return '🌐';
  if(title.contains('Музыка'))return '🎵';
  if(title.contains('Изобраз'))return '🎨';
  if(title.contains('Физическая'))return '⚽';
  return '✨';
 }
 Widget _catCompanion()=>Material(
  color:Colors.transparent,
  child:Container(
   padding:const EdgeInsets.symmetric(horizontal:17,vertical:13),
   decoration:BoxDecoration(
    gradient:const LinearGradient(colors:[Color(0xFFEAF4FF),Color(0xFFF4E8FF)]),
    borderRadius:BorderRadius.circular(25),
    border:Border.all(color:Colors.white,width:2),
    boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:13,offset:Offset(0,5))],
   ),
   child:Row(children:[
    SizedBox(width:68,height:68,child:SvgPicture.asset('assets/images/kitten_companion.svg')),
    const SizedBox(width:12),
    const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text('Твой помощник Знайки',style:TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     SizedBox(height:3),
     Text('Ты можешь больше! Продолжай открывать новое 💜',style:TextStyle(fontSize:11,fontWeight:FontWeight.w700,color:Color(0xFF607895))),
    ])),
    const Icon(Icons.favorite_rounded,color:Color(0xFFB45DE5),size:25),
   ]),
  ),
 );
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

class _ArchiveCloudPainter extends CustomPainter {
 const _ArchiveCloudPainter();
 @override
 void paint(Canvas canvas,Size size){
  final paint=Paint()..color=Colors.white.withOpacity(.22);
  void cloud(double x,double y,double scale){
   final r=RRect.fromRectAndRadius(Rect.fromLTWH(x,y,110*scale,34*scale),Radius.circular(22*scale));
   canvas.drawRRect(r,paint);
   canvas.drawCircle(Offset(x+29*scale,y+3*scale),22*scale,paint);
   canvas.drawCircle(Offset(x+58*scale,y-8*scale),29*scale,paint);
   canvas.drawCircle(Offset(x+86*scale,y+3*scale),20*scale,paint);
  }
  cloud(size.width-105,-6,.9);
  cloud(-48,size.height*.28,1.0);
  cloud(size.width-76,size.height*.68,.72);
  final sparkle=Paint()..color=Colors.white.withOpacity(.45);
  for(final p in <Offset>[Offset(size.width*.19,size.height*.12),Offset(size.width*.82,size.height*.42),Offset(size.width*.34,size.height*.79),Offset(size.width*.91,size.height*.88)]){
   canvas.drawCircle(p,2.2,sparkle);
  }
 }
 @override bool shouldRepaint(covariant CustomPainter oldDelegate)=>false;
}
