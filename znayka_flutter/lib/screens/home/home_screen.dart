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
  width:238,
  margin:const EdgeInsets.fromLTRB(14,14,0,14),
  padding:const EdgeInsets.all(14),
  decoration:BoxDecoration(
   color:Colors.white.withOpacity(.88),
   borderRadius:BorderRadius.circular(30),
   border:Border.all(color:Colors.white,width:2),
   boxShadow:const[BoxShadow(color:Color(0x18345D91),blurRadius:22,offset:Offset(0,8))],
  ),
  child:SingleChildScrollView(child:Column(children:[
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
   _sideItem('Школа',Icons.menu_book_rounded,0),
   _sideItem('Классы',Icons.grid_view_rounded,0,onTap:_chooseClass),
   _sideItem('Олимпиады',Icons.emoji_events_rounded,1),
   _sideItem('Экзамены',Icons.assignment_rounded,1),
   _sideItem('Игры',Icons.sports_esports_rounded,2),
   _sideItem('Работа над ошибками',Icons.track_changes_rounded,3),
   _sideItem('Избранное',Icons.favorite_rounded,0),
   _sideItem('Быстрый доступ',Icons.flash_on_rounded,5),
   _sideItem('Достижения',Icons.workspace_premium_rounded,5),
   _sideItem('Открытия',Icons.explore_rounded,5),
   _sideItem('Настройки',Icons.settings_rounded,4),
   const SizedBox(height:8),
   _desktopClassSelector(),
   const SizedBox(height:9),
   _desktopProfile(),
   const SizedBox(height:9),
   Container(
    padding:const EdgeInsets.all(12),
    decoration:BoxDecoration(
     gradient:const LinearGradient(colors:[Color(0xFF2468D8),Color(0xFF7548D7)]),
     borderRadius:BorderRadius.circular(20),
    ),
    child:const Row(children:[
     Icon(Icons.auto_awesome_rounded,color:Color(0xFFFFE58A),size:28),
     SizedBox(width:9),
     Expanded(child:Text('Каждый день — новое открытие!',style:TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w900))),
    ]),
   ),
  ])),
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
  width:278,
  child:Container(
   decoration:const BoxDecoration(
    gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFEAF6FF),Color(0xFFD7ECFF),Color(0xFFE9E4FF)]),
   ),
   child:SafeArea(child:Column(children:[
    Padding(
     padding:const EdgeInsets.fromLTRB(14,12,14,14),
     child:Container(
      width:double.infinity,padding:const EdgeInsets.symmetric(vertical:13),
      decoration:BoxDecoration(color:Colors.white.withOpacity(.94),borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:14,offset:Offset(0,5))]),
      child:Column(children:[
       SizedBox(height:62,child:SvgPicture.asset('assets/images/brand_cap.svg')),
       const Text('Знайка',style:TextStyle(fontSize:29,fontWeight:FontWeight.w900,color:Color(0xFF123A80))),
       const Text('Учись. Играй. Развивайся!',style:TextStyle(fontSize:11,color:Color(0xFF60789E),fontWeight:FontWeight.w800)),
      ]),
     ),
    ),
    Padding(
     padding:const EdgeInsets.symmetric(horizontal:14),
     child:Material(
      color:Colors.white.withOpacity(.92),borderRadius:BorderRadius.circular(15),
      child:InkWell(
       borderRadius:BorderRadius.circular(15),onTap:_chooseClass,
       child:Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:11),child:Row(children:[
        const Icon(Icons.school_rounded,color:Color(0xFF287BC7),size:22),
        const SizedBox(width:10),
        Expanded(child:Text('$_class класс',style:const TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:Color(0xFF173B70)))),
        const Icon(Icons.expand_more_rounded,color:Color(0xFF287BC7)),
       ])),
      ),
     ),
    ),
    const SizedBox(height:10),
    Expanded(child:ListView(
     padding:const EdgeInsets.fromLTRB(14,0,14,10),
     children:[
      _drawerItem('Главная','🏠',0),
      _drawerItem('Школа','🎓',0),
      _drawerItem('Классы','🔢',0,onTap:_chooseClass),
      _drawerItem('Олимпиады','🏆',1),
      _drawerItem('Экзамены','📝',1),
      _drawerItem('Игры','🎮',2),
      _drawerItem('Дошкольникам','🧸',0,onTap:(){Navigator.pop(context);_open(const PreschoolScreen());}),
      _drawerItem('Мир открытий','🌍',5),
      _drawerItem('Настройки','⚙️',4),
      _drawerItem('Помощь','🛟',4),
      const SizedBox(height:8),
      Container(
       padding:const EdgeInsets.all(13),
       decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF8A35E9),Color(0xFF4C36C9)]),borderRadius:BorderRadius.circular(19),boxShadow:const[BoxShadow(color:Color(0x443D2DA0),blurRadius:12,offset:Offset(0,5))]),
       child:const Row(children:[
        Text('🎁',style:TextStyle(fontSize:29)),
        SizedBox(width:10),
        Expanded(child:Text('Бонусы и награды!',style:TextStyle(color:Colors.white,fontSize:14,fontWeight:FontWeight.w900))),
        Icon(Icons.chevron_right_rounded,color:Colors.white,size:24),
       ]),
      ),
     ],
    )),
   ]))),
 );
 Widget _drawerItem(String title,String emoji,int tab,{VoidCallback? onTap}){
  final active=_tab==tab && title!='Классы';
  return Padding(
   padding:const EdgeInsets.only(bottom:5),
   child:Material(
    color:active?const Color(0xFF087FF0):Colors.white.withOpacity(.64),
    borderRadius:BorderRadius.circular(15),
    elevation:active?5:0,
    child:InkWell(
     borderRadius:BorderRadius.circular(15),
     onTap:onTap??(){
      if(tab<0||tab>=6)return;
      setState(()=>_tab=tab);
      Navigator.pop(context);
     },
     child:Padding(
      padding:const EdgeInsets.symmetric(horizontal:12,vertical:9),
      child:Row(children:[
       SizedBox(width:35,child:Text(emoji,textAlign:TextAlign.center,style:const TextStyle(fontSize:24))),
       const SizedBox(width:9),
       Expanded(child:Text(title,style:TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:active?Colors.white:const Color(0xFF173B70)))),
       if(active)const Icon(Icons.chevron_right_rounded,color:Colors.white,size:21),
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
   padding:EdgeInsets.fromLTRB(compact?14:22,compact?12:16,compact?14:22,28),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    _hero(width),
    const SizedBox(height:22),
    Row(children:[
     const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('Школьные предметы',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),
      SizedBox(height:3),
      Text('Выбери направление и продолжай учиться',style:TextStyle(fontSize:11,color:Color(0xFF71829B),fontWeight:FontWeight.w600)),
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
      childAspectRatio:width>900?1.16:width>620?1.12:1.12,
     ),
     itemCount:available.length,
     itemBuilder:(ctx,i){
      final subject=available[i];
      return ClayCard(
       color:subject.color,
       padding:const EdgeInsets.fromLTRB(10,10,10,12),
       onTap:()=>_open(SubjectScreen(subject:subject,schoolClass:_class)),
       child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        Expanded(
         child:Center(
          child:Container(
           width:compact?76:94,
           height:compact?76:94,
           padding:const EdgeInsets.all(11),
           decoration:BoxDecoration(
            color:Colors.white.withOpacity(.88),
            shape:BoxShape.circle,
            border:Border.all(color:Colors.white,width:2),
            boxShadow:const[BoxShadow(color:Color(0x30304B8A),blurRadius:12,offset:Offset(0,5))],
           ),
           child:SvgPicture.asset(_subjectIllustration(subject.title),fit:BoxFit.contain),
          ),
         ),
        ),
        const SizedBox(height:7),
        Container(
         width:double.infinity,
         padding:const EdgeInsets.symmetric(horizontal:6,vertical:8),
         decoration:BoxDecoration(
          gradient:const LinearGradient(colors:[Color(0xFFFFFFFF),Color(0xFFEAF4FF)]),
          borderRadius:BorderRadius.circular(15),
          border:Border.all(color:Colors.white,width:1.5),
          boxShadow:const[BoxShadow(color:Color(0x44304B8A),blurRadius:8,offset:Offset(0,4))],
         ),
         child:Column(mainAxisSize:MainAxisSize.min,children:[
          Text(subject.title,maxLines:2,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF173B70),fontWeight:FontWeight.w900,fontSize:12.5,height:1.05)),
          if(!compact)...[
           const SizedBox(height:3),
           Text(subject.description,maxLines:1,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF71829B),fontWeight:FontWeight.w600,fontSize:9)),
          ],
         ]),
        ),
       ]),
      );
     },
    ),
    const SizedBox(height:18),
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
  final subtitle=younger?'Сегодня отличный день для новых открытий! 🚀':_class<=9?'Исследуй темы, тренируйся и достигай целей':'Планируй подготовку и отслеживай результат';
  return Container(
   constraints:BoxConstraints(minHeight:compact?218:250),
   padding:EdgeInsets.fromLTRB(compact?18:26,compact?20:24,compact?8:18,compact?18:22),
   decoration:BoxDecoration(
    gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFF4FBFF),Color(0xFFDCEFFF),Color(0xFFEAE6FF)]),
    borderRadius:BorderRadius.circular(compact?30:34),
    border:Border.all(color:Colors.white.withOpacity(.72),width:2),
    boxShadow:const[BoxShadow(color:Color(0x55306AC2),blurRadius:24,offset:Offset(0,11))],
   ),
   child:Stack(children:[
    Positioned.fill(child:CustomPaint(painter:_ArchiveCloudPainter())),
    Row(crossAxisAlignment:CrossAxisAlignment.center,children:[
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[
      Container(
       padding:const EdgeInsets.symmetric(horizontal:12,vertical:8),
       decoration:BoxDecoration(color:Colors.white.withOpacity(.94),borderRadius:BorderRadius.circular(18),boxShadow:const[BoxShadow(color:Color(0x22303A88),blurRadius:9,offset:Offset(0,4))]),
       child:Text('⭐ $title',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?17:23,fontWeight:FontWeight.w900,color:const Color(0xFF173B70),height:1.1)),
      ),
      const SizedBox(height:10),
      Text(subtitle,maxLines:3,overflow:TextOverflow.ellipsis,style:TextStyle(fontSize:compact?11:14,fontWeight:FontWeight.w800,color:const Color(0xFF547397),height:1.3)),
      const SizedBox(height:14),
      _archiveCta(width),
      if(!compact)...[
       const SizedBox(height:12),
       _heroStats(),
      ],
     ])),
     SizedBox(
      width:compact?126:width<800?190:250,
      height:compact?166:width<800?205:235,
      child:Stack(alignment:Alignment.center,children:[
       Container(
        width:compact?112:width<800?166:210,
        height:compact?112:width<800?166:210,
        decoration:BoxDecoration(
         shape:BoxShape.circle,
         gradient:const RadialGradient(colors:[Color(0xBFFFFFFF),Color(0x33FFFFFF)]),
         border:Border.all(color:Colors.white.withOpacity(.55),width:2),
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
