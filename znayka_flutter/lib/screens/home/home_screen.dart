import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        (viewport.maxWidth >= 900 && orientation == Orientation.landscape);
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
      title:Column(
       mainAxisSize:MainAxisSize.min,
       crossAxisAlignment:CrossAxisAlignment.start,
       mainAxisAlignment:MainAxisAlignment.center,
       children:[
        const Text('Знайка',style:TextStyle(fontSize:20,height:1.05,fontWeight:FontWeight.w900,color:Color(0xFF153E80))),
        Text(['Школа','Олимпиады','Игры','Мои ошибки','Настройки','Открытия'][_tab],maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:10,height:1.1,fontWeight:FontWeight.w800,color:Color(0xFF347BC0))),
       ],
      ),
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
     SizedBox(height:65,child:Image.asset('assets/images/logo_book.png',fit:BoxFit.contain)),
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
   ClipOval(child:Image.asset('assets/images/avatar_boy.png',width:38,height:38,fit:BoxFit.cover)),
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
    color:active?const Color(0xFF0557FF):Colors.transparent,
    borderRadius:BorderRadius.circular(20),
    elevation:active?7:0,
    shadowColor:const Color(0x99088CFF),
    child:InkWell(
     borderRadius:BorderRadius.circular(17),
     onTap:onTap??()=>setState(()=>_tab=tab),
     child:Padding(
      padding:const EdgeInsets.symmetric(horizontal:10,vertical:8),
      child:Row(children:[
       Container(
        width:42,height:42,
        decoration:BoxDecoration(
         gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:active?[const Color(0xFFFFFFFF),const Color(0xFFD8ECFF)]:[const Color(0xFFFFFFFF),const Color(0xFFE8F2FF)]),
         borderRadius:BorderRadius.circular(14),
         border:Border.all(color:active?const Color(0xFFBDEAFF):const Color(0xFFDCEBFA),width:1.2),
         boxShadow:[BoxShadow(color:active?const Color(0x5530B8FF):const Color(0x18345D91),blurRadius:active?12:6,offset:const Offset(0,3))],
        ),
        child:Icon(icon,color:active?const Color(0xFF0875E8):const Color(0xFF3676B8),size:24),
       ),
       const SizedBox(width:12),
       Expanded(child:Text(title,style:TextStyle(color:active?Colors.white:const Color(0xFF0A1F6B),fontSize:15,fontWeight:FontWeight.w900))),
       if(active)const Icon(Icons.chevron_right_rounded,color:Colors.white,size:21),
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
 Widget _drawer()=>Drawer(
  width:292,
  backgroundColor:Colors.transparent,
  child:Container(
   margin:const EdgeInsets.fromLTRB(10,10,6,10),
   decoration:BoxDecoration(
    color:const Color(0xFFE3F4FF).withOpacity(.96),
    borderRadius:BorderRadius.circular(30),
    border:Border.all(color:const Color(0xFF8CD6FF),width:2.5),
    boxShadow:const[BoxShadow(color:Color(0x57052E9E),blurRadius:18,offset:Offset(0,8))],
   ),
   child:SafeArea(child:ListView(padding:const EdgeInsets.fromLTRB(10,8,10,12),children:[
    Column(children:[
     SizedBox(height:66,child:Image.asset('assets/images/logo_book.png',fit:BoxFit.contain)),
     const Text('Знайка',style:TextStyle(fontSize:34,fontWeight:FontWeight.w900,color:Color(0xFF0D59F5))),
     const Text('Учись. Играй. Развивайся!',style:TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:Color(0xFF0A1F6B))),
    ]),
    const SizedBox(height:18),
    _drawerItem('Главная',Icons.home_rounded,0),
    _drawerItem('Школа',Icons.menu_book_rounded,0),
    _drawerItem('Классы',Icons.grid_view_rounded,0,onTap:_chooseClass),
    _drawerItem('Олимпиады',Icons.emoji_events_rounded,1),
    _drawerItem('Экзамены',Icons.assignment_rounded,1),
    _drawerItem('Игры',Icons.sports_esports_rounded,2),
    _drawerItem('Достижения',Icons.workspace_premium_rounded,5),
    _drawerItem('Настройки',Icons.settings_rounded,4),
    _drawerItem('Помощь',Icons.support_agent_rounded,5,onTap:(){
     Navigator.pop(context);
     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Раздел помощи скоро откроется')));
    }),
    const SizedBox(height:12),
    Material(
     color:const Color(0xFF4F33E8),
     borderRadius:BorderRadius.circular(23),
     child:InkWell(
      borderRadius:BorderRadius.circular(23),
      onTap:(){Navigator.pop(context);ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Бонусы и награды скоро появятся')));},
      child:const Padding(
       padding:EdgeInsets.symmetric(horizontal:14,vertical:16),
       child:Center(child:Text('Бонусы и награды',style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:Colors.white))),
      ),
     ),
    ),
   ])),
  ),
 );
 Widget _drawerItem(String title,IconData icon,int tab,{VoidCallback? onTap}){
  final active=title=='Главная'&&_tab==0 || title=='Олимпиады'&&_tab==1 ||
      title=='Игры'&&_tab==2 || title=='Настройки'&&_tab==4;
  return Padding(
   padding:const EdgeInsets.only(bottom:8),
   child:Material(
    color:active?const Color(0xFF0557FF):Colors.white.withOpacity(.42),
    borderRadius:BorderRadius.circular(22),
    elevation:active?5:0,
    child:InkWell(
     borderRadius:BorderRadius.circular(22),
     onTap:onTap??(){
      if(tab<0||tab>=6)return;
      setState(()=>_tab=tab);
      Navigator.pop(context);
     },
     child:Container(
      height:58,
      padding:const EdgeInsets.symmetric(horizontal:12),
      decoration:BoxDecoration(
       borderRadius:BorderRadius.circular(22),
       border:Border.all(color:active?const Color(0xFF57E5FF):Colors.white.withOpacity(.6),width:active?2.5:1),
       boxShadow:active?const[BoxShadow(color:Color(0x4D051F85),blurRadius:8,offset:Offset(0,5)),BoxShadow(color:Color(0xB8088CFF),blurRadius:18)]:null,
      ),
      child:Row(children:[
       Container(
        width:40,height:40,
        decoration:BoxDecoration(
         gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Colors.white,Color(0xFFDCEEFF)]),
         borderRadius:BorderRadius.circular(12),
         boxShadow:const[BoxShadow(color:Color(0x223B69A4),blurRadius:6,offset:Offset(0,3))],
        ),
        child:Icon(icon,color:const Color(0xFF1767C8),size:25),
       ),
       const SizedBox(width:14),
       Expanded(child:Text(title,style:TextStyle(fontSize:17,fontWeight:FontWeight.w900,color:active?Colors.white:const Color(0xFF0A1F6B)))),
       if(active)const Icon(Icons.chevron_right_rounded,color:Colors.white,size:22),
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
  final columns=landscapePhone?3:screenWidth>=1200?5:screenWidth>=768?3:screenWidth>=360?2:1;
  final double gridSpacing=landscapePhone?12.0:compact?12.0:24.0;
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
      childAspectRatio:landscapePhone?1.12:1.08,
     ),
     itemCount:available.length,
     itemBuilder:(ctx,i){
      final subject=available[i];
      return _subjectCard(subject);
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
 Widget _subjectCard(Subject subject){
  final asset=switch(subject.title){
   'Математика'=>'assets/images/subj_math.png',
   'Русский язык'=>'assets/images/subj_rus.png',
   'Татарский язык'=>'assets/images/subj_tat.png',
   'Татарская литература'=>'assets/images/subj_tatlit.png',
   'История'=>'assets/images/subj_hist.png',
   'География'=>'assets/images/subj_geo.png',
   'Биология'=>'assets/images/subj_bio.png',
   'Физика'=>'assets/images/subj_phys.png',
   'Химия'=>'assets/images/subj_chem.png',
   'Информатика'=>'assets/images/subj_it.png',
   _=>null,
  };
  return Material(
   color:Colors.white,
   borderRadius:BorderRadius.circular(25),
   elevation:5,
   shadowColor:const Color(0x44052980),
   child:InkWell(
    borderRadius:BorderRadius.circular(25),
    onTap:()=>_open(SubjectScreen(subject:subject,schoolClass:_class)),
    child:Container(
     padding:const EdgeInsets.all(6),
     decoration:BoxDecoration(
      color:Colors.white,
      borderRadius:BorderRadius.circular(25),
      border:Border.all(color:const Color(0xFFB8E3FF),width:2),
     ),
     child:Column(children:[
      Expanded(
       child:ClipRRect(
        borderRadius:BorderRadius.circular(19),
        child:Container(
         width:double.infinity,
         color:subject.color.withOpacity(.12),
         child:asset==null
          ?Center(child:Icon(subject.icon,size:58,color:subject.color))
          :Image.asset(asset,fit:BoxFit.cover,errorBuilder:(context,error,stack)=>Center(child:Icon(subject.icon,size:58,color:subject.color))),
        ),
       ),
      ),
      const SizedBox(height:6),
      Container(
       width:double.infinity,
       height:39,
       alignment:Alignment.center,
       decoration:BoxDecoration(color:subject.color,borderRadius:BorderRadius.circular(17)),
       padding:const EdgeInsets.symmetric(horizontal:5),
       child:Text(subject.title,maxLines:2,textAlign:TextAlign.center,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:13,fontWeight:FontWeight.w900,height:1.0)),
      ),
     ]),
    ),
   ),
  );
 }
 Widget _subjectArtwork(Subject subject){
  final asset=switch(subject.title){
   'Математика'=>'assets/images/subj_math.png',
   'Русский язык'=>'assets/images/subj_rus.png',
   'Татарский язык'=>'assets/images/subj_tat.png',
   'Татарская литература'=>'assets/images/subj_tatlit.png',
   'История'=>'assets/images/subj_hist.png',
   'География'=>'assets/images/subj_geo.png',
   'Биология'=>'assets/images/subj_bio.png',
   'Физика'=>'assets/images/subj_phys.png',
   'Химия'=>'assets/images/subj_chem.png',
   'Информатика'=>'assets/images/subj_it.png',
   _=>null,
  };
  if(asset==null)return Icon(subject.icon,color:Colors.white,size:27);
  return ClipRRect(borderRadius:BorderRadius.circular(13),child:Image.asset(asset,width:47,height:47,fit:BoxFit.cover));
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
     SizedBox(width:72,height:72,child:Image.asset('assets/images/mascot_cat.png',fit:BoxFit.contain)),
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
    Container(width:58,height:58,decoration:BoxDecoration(color:Colors.white.withOpacity(.18),borderRadius:BorderRadius.circular(17),border:Border.all(color:Colors.white.withOpacity(.28))),child:ClipRRect(borderRadius:BorderRadius.circular(14),child:Image.asset(title.contains('Олимпиады')?'assets/images/banner_cup.png':title.contains('Игровые')?'assets/images/banner_gamepad.png':'assets/images/banner_chest.png',fit:BoxFit.cover))),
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
      child:Image.asset('assets/images/bg_sky.png',fit:BoxFit.cover),
     ),
     Positioned(right:compact?-24:width<800?-5:8,bottom:compact?-10:-18,width:compact?220:width<800?270:350,height:compact?235:width<800?285:360,child:Image.asset('assets/images/mascot_boy_robot.png',fit:BoxFit.contain)),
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

