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
  return PopScope<void>(canPop:false,onPopInvokedWithResult:(didPop,result){if(!didPop)_confirmExit();},
   child:Scaffold(
    drawer:_drawer(),
    appBar:AppBar(title:Text(['ШКОЛА','ОЛИМПИАДЫ','ИГРЫ','РАБОТА НАД ОШИБКАМИ','НАСТРОЙКИ','МИР ОТКРЫТИЙ'][_tab],style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
     actions:[Padding(padding:const EdgeInsets.only(right:16),child:Center(child:Text('⭐ '+SaveManager.instance.stars.toString(),style:const TextStyle(fontWeight:FontWeight.w900))))]),
    body:Container(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:_class<=4?[Color(0xFFEAF5FF),Color(0xFFF3F5FF),Color(0xFFFFF3F4)]:_class<=7?[Color(0xFFEAF2FA),Color(0xFFE9F0F8),Color(0xFFF4F6FA)]:_class<=9?[Color(0xFFE8F0FA),Color(0xFFE8ECF7),Color(0xFFF0F2F8)]:[Color(0xFFF4F6F9),Color(0xFFEEF1F5),Color(0xFFF8F9FB)])),child:pages[_tab]),
    bottomNavigationBar:NavigationBar(selectedIndex:_tab,onDestinationSelected:(v)=>setState(()=>_tab=v),destinations:const[
     NavigationDestination(icon:Icon(Icons.school_outlined),label:'Школа'),
     NavigationDestination(icon:Icon(Icons.emoji_events_outlined),label:'Олимпиады'),
     NavigationDestination(icon:Icon(Icons.sports_esports_outlined),label:'Игры'),
     NavigationDestination(icon:Icon(Icons.assignment_late_outlined),label:'Ошибки'),
     NavigationDestination(icon:Icon(Icons.settings_outlined),label:'Настройки'),
     NavigationDestination(icon:Icon(Icons.explore_outlined),label:'Открытия')]),
   ));
 }
 Widget _drawer()=>Drawer(width:292,child:Container(
  decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFF9FCFF),Color(0xFFE1EDFF),Color(0xFFF0E8FF)])),
  child:SafeArea(child:ListView(padding:const EdgeInsets.all(14),children:[
   Container(padding:const EdgeInsets.symmetric(vertical:13),decoration:BoxDecoration(color:Colors.white.withOpacity(.86),borderRadius:BorderRadius.circular(24),boxShadow:const[BoxShadow(color:Color(0x223A68A5),blurRadius:15,offset:Offset(0,6))]),
    child:Column(children:[SizedBox(height:72,child:SvgPicture.asset('assets/images/brand_cap.svg')),const Text('Знайка',style:TextStyle(fontSize:29,fontWeight:FontWeight.w900,color:Color(0xFF123A80))),const Text('Учиться интересно!',style:TextStyle(color:Color(0xFF60789E),fontWeight:FontWeight.w700))])),
   const SizedBox(height:17),
   _drawerItem('Школа','🏠',0),
   _drawerItem('Классы','🔢',5,onTap:_chooseClass),
   _drawerItem('Дошкольникам','🧸',7,onTap:(){Navigator.pop(context);_open(const PreschoolScreen());}),
   _drawerItem('Олимпиады','🏆',1),
   _drawerItem('Экзамены','📝',1),
   _drawerItem('Игры','🎮',2),
   _drawerItem('Мир открытий','🌈',5),
   _drawerItem('Настройки','⚙️',4),
   _drawerItem('Работа над ошибками','🎯',3),
   const SizedBox(height:10),
   _drawerItem('Премиум возможности','👑',6),
  ]))));
 Widget _drawerItem(String title,String emoji,int tab,{VoidCallback? onTap}){
  final active=_tab==tab;
  return Padding(padding:const EdgeInsets.only(bottom:8),child:Material(color:active?const Color(0xFF1689F5):Colors.white.withOpacity(.62),borderRadius:BorderRadius.circular(21),elevation:active?7:1,
   child:InkWell(borderRadius:BorderRadius.circular(21),onTap:onTap??(){
    if(tab==6){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Премиум-раздел готовится к запуску.')));return;}
    setState(()=>_tab=tab);Navigator.pop(context);
   },child:Padding(padding:const EdgeInsets.symmetric(horizontal:12,vertical:10),child:Row(children:[
    Container(width:44,height:44,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Colors.white,Color(0xFFE1EEFF)]),borderRadius:BorderRadius.circular(15),boxShadow:const[BoxShadow(color:Color(0x223B69A4),blurRadius:7,offset:Offset(0,3))]),child:Center(child:Text(emoji,style:const TextStyle(fontSize:26)))),
    const SizedBox(width:12),Expanded(child:Text(title,style:TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:active?Colors.white:const Color(0xFF18345F)))),
    if(active)const Icon(Icons.chevron_right,color:Colors.white),
   ])))));
 }
 Future<void> _chooseClass()async{
  Navigator.pop(context);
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
  final available=subjects.where((s)=>s.isAvailableFor(_class)).toList();
  final columns=c.maxWidth>1100?5:c.maxWidth>760?4:2;
  final compact=c.maxWidth<560;
  return SingleChildScrollView(
   padding:EdgeInsets.fromLTRB(compact?14:22,16,compact?14:22,28),
   child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    _hero(c.maxWidth),
    if(compact)...[
     const SizedBox(height:12),
     _heroStats(),
    ],
    const SizedBox(height:22),
    Row(children:[
     Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Школьные предметы',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF17345F))),
      const SizedBox(height:3),
      Text('Выбери предмет и продолжай открывать новое',style:TextStyle(fontSize:12,color:Color(0xFF71829B),fontWeight:FontWeight.w600)),
     ])),
     Container(
      padding:const EdgeInsets.symmetric(horizontal:10,vertical:3),
      decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16),border:Border.all(color:const Color(0xFFDCE7F5))),
      child:DropdownButton<int>(
       value:_class,
       underline:const SizedBox.shrink(),
       borderRadius:BorderRadius.circular(16),
       icon:const Icon(Icons.keyboard_arrow_down_rounded,color:Color(0xFF367EC7)),
       items:[for(int i=1;i<=11;i++)DropdownMenuItem(value:i,child:Text('$i класс'))],
       onChanged:(v)async{if(v!=null){await SaveManager.instance.setSchoolClass(v);if(mounted)setState(()=>_class=v);}},
      ),
     ),
    ]),
    const SizedBox(height:14),
    GridView.builder(
     shrinkWrap:true,
     physics:const NeverScrollableScrollPhysics(),
     gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount:columns,
      crossAxisSpacing:compact?12:16,
      mainAxisSpacing:compact?13:16,
      childAspectRatio:c.maxWidth>1100?1.12:c.maxWidth>760?1.0:.94,
     ),
     itemCount:available.length,
     itemBuilder:(ctx,i){
      final subject=available[i];
      return ClayCard(
       color:subject.color,
       padding:const EdgeInsets.fromLTRB(12,14,12,12),
       onTap:()=>_open(SubjectScreen(subject:subject,schoolClass:_class)),
       child:Column(
        crossAxisAlignment:CrossAxisAlignment.start,
        mainAxisAlignment:MainAxisAlignment.spaceBetween,
        children:[
         Row(children:[
          Container(
           width:48,height:48,
           decoration:BoxDecoration(color:Colors.white.withOpacity(.22),borderRadius:BorderRadius.circular(17),border:Border.all(color:Colors.white.withOpacity(.35))),
           child:Icon(subject.icon,color:Colors.white,size:27),
          ),
          const Spacer(),
          Icon(Icons.arrow_outward_rounded,color:Colors.white.withOpacity(.88),size:18),
         ]),
         Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(subject.title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:15,height:1.08)),
          const SizedBox(height:4),
          Text(subject.description,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:Colors.white.withOpacity(.92),fontWeight:FontWeight.w600,fontSize:10.5,height:1.15)),
         ]),
        ],
       ),
      );
     },
    ),
    const SizedBox(height:20),
    _olympiadBanner(),
    const SizedBox(height:14),
    _progressCard(),
   ]),
  );
 });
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
  final title=_class<=4?'Привет, исследователь!':_class<=7?'Время новых открытий':_class<=9?'Твоя территория знаний':'Персональный учебный центр';
  final subtitle=_class<=4?'Учись, играй и открывай новое':_class<=7?'Исследуй темы и экспериментируй':_class<=9?'Развивай навыки и готовься к экзаменам':'Планируй подготовку и отслеживай результат';
  final younger=_class<=7;
  return Container(
   height:compact?194:218,
   decoration:BoxDecoration(borderRadius:BorderRadius.circular(29),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x333C73B4),blurRadius:19,offset:Offset(0,8))]),
   child:ClipRRect(
    borderRadius:BorderRadius.circular(27),
    child:Stack(children:[
     Positioned.fill(child:younger
      ?SvgPicture.asset('assets/images/hero_mascot.svg',fit:BoxFit.cover)
      :Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF122D52),Color(0xFF315D91),Color(0xFF6B7FAE)])))),
     if(!younger)...[
      Positioned(right:18,bottom:-35,child:Icon(Icons.auto_awesome_rounded,size:180,color:Colors.white.withOpacity(.08))),
      Positioned(right:width<760?28:175,top:24,child:Icon(Icons.school_rounded,size:45,color:Colors.white.withOpacity(.14))),
      Positioned(right:width<760?90:235,bottom:25,child:Icon(Icons.functions_rounded,size:36,color:Colors.white.withOpacity(.13))),
     ],
     Positioned(
      left:compact?12:18,top:compact?12:17,
      right:compact?12:(width<760?145:166),
      child:Container(
       padding:EdgeInsets.symmetric(horizontal:compact?12:15,vertical:compact?10:13),
       decoration:BoxDecoration(color:Colors.white.withOpacity(.94),borderRadius:BorderRadius.circular(20),border:Border.all(color:Colors.white.withOpacity(.8)),boxShadow:const[BoxShadow(color:Color(0x22314E75),blurRadius:12,offset:Offset(0,4))]),
       child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Row(children:[
         Expanded(child:Text(title,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:compact?15:17,fontWeight:FontWeight.w900,color:Color(0xFF183B70),height:1.08))),
         IconButton(
          tooltip:'Послушать приветствие',
          visualDensity:VisualDensity.compact,
          constraints:const BoxConstraints.tightFor(width:34,height:34),
          padding:EdgeInsets.zero,
          onPressed:()=>VoiceManager.instance.speak('Привет, друг! Учись, развивайся и побеждай!'),
          icon:const Icon(Icons.volume_up_rounded,color:Color(0xFF277FC8),size:22),
         ),
        ]),
        const SizedBox(height:4),
        Text(subtitle,maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(fontWeight:FontWeight.w700,color:const Color(0xFF526A8C),fontSize:compact?10:11,height:1.2)),
        if(!compact)...[
         const SizedBox(height:10),
         Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:const Color(0xFFEAF4FF),borderRadius:BorderRadius.circular(30)),child:Text('ТВОЙ ПЛАН • $_class КЛАСС',style:const TextStyle(color:Color(0xFF286FB4),fontSize:9,fontWeight:FontWeight.w900,letterSpacing:.5))),
        ],
       ]),
      ),
     ),
     if(!compact)Positioned(right:10,top:12,child:Column(children:[
      _stat('⭐','Накоплено звёзд',SaveManager.instance.stars.toString(),width:132),
      const SizedBox(height:8),
      _stat('🎓','Твой класс','$_class класс',width:132),
     ])),
     if(compact)Positioned(right:12,bottom:10,child:Container(padding:const EdgeInsets.symmetric(horizontal:11,vertical:7),decoration:BoxDecoration(color:Colors.white.withOpacity(.92),borderRadius:BorderRadius.circular(14)),child:Text('⭐ ${SaveManager.instance.stars}  •  $_class класс',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF234A78),fontSize:11)))),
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
 String _emoji(String t){
  if(t.contains('Матем'))return '➗';if(t.contains('Русск'))return '📖';if(t.contains('Хими'))return '⚗️';if(t.contains('Физ'))return '⚛️';if(t.contains('Истор'))return '🌍';if(t.contains('Информ'))return '💻';if(t.contains('Татарский язык'))return '🌺';if(t.contains('Татарская литература'))return '🪶';if(t.contains('Обществ'))return '🏛️';if(t.contains('Геометр'))return '📐';if(t.contains('Окружа'))return '🌱';return '📚';
 }
}