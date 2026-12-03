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
    body:Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:_class<=4?[Color(0xFFEAF5FF),Color(0xFFF3F5FF),Color(0xFFFFF3F4)]:_class<=7?[Color(0xFFEAF2FA),Color(0xFFE9F0F8),Color(0xFFF4F6FA)]:_class<=9?[Color(0xFFE8F0FA),Color(0xFFE8ECF7),Color(0xFFF0F2F8)]:[Color(0xFFF4F6F9),Color(0xFFEEF1F5),Color(0xFFF8F9FB)])),child:pages[_tab]),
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
  final columns=c.maxWidth>900?5:c.maxWidth>600?4:2;
  return SingleChildScrollView(padding:const EdgeInsets.fromLTRB(14,12,14,24),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   _hero(c.maxWidth),const SizedBox(height:17),
   Row(children:[const Expanded(child:Text('Школьные предметы',style:TextStyle(fontSize:21,fontWeight:FontWeight.w900,color:Color(0xFF17345F)))),
    DropdownButton<int>(value:_class,items:[for(int i=1;i<=11;i++)DropdownMenuItem(value:i,child:Text('$i класс'))],onChanged:(v)async{if(v!=null){await SaveManager.instance.setSchoolClass(v);setState(()=>_class=v);}})]),
   GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:columns,crossAxisSpacing:12,mainAxisSpacing:13,childAspectRatio:c.maxWidth>600?1.12:1.03),itemCount:available.length,itemBuilder:(ctx,i){
    final s=available[i];return ClayCard(color:s.color,padding:const EdgeInsets.fromLTRB(10,12,10,9),onTap:()=>_open(SubjectScreen(subject:s,schoolClass:_class)),
     child:Column(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[
      Expanded(child:Center(child:Text(_emoji(s.title),style:const TextStyle(fontSize:43,shadows:[Shadow(color:Color(0x66502B86),blurRadius:8,offset:Offset(0,4))])))),
      Text(s.title,maxLines:2,overflow:TextOverflow.ellipsis,textAlign:TextAlign.center,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14,height:1.05))
     ]));
   }),
   const SizedBox(height:17),
   ClayCard(color:Colors.white,child:Row(children:[const Icon(Icons.insights,color:Color(0xFF2688E8),size:36),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Твой прогресс',style:TextStyle(fontWeight:FontWeight.w900,fontSize:16)),Text('⭐ '+SaveManager.instance.stars.toString()+' звёзд • '+_class.toString()+' класс')]))]))
  ]));
 });
 Widget _hero(double width)=>Container(height:205,decoration:BoxDecoration(borderRadius:BorderRadius.circular(29),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x333C73B4),blurRadius:17,offset:Offset(0,8))]),child:ClipRRect(borderRadius:BorderRadius.circular(27),child:Stack(children:[
  Positioned.fill(child:_class<=7?SvgPicture.asset('assets/images/hero_mascot.svg',fit:BoxFit.cover):Container(decoration:BoxDecoration(gradient:LinearGradient(colors:_class<=9?[const Color(0xFF173B68),const Color(0xFF426A9B)]:[const Color(0xFFE6ECF4),const Color(0xFFD7E0EB)])))),
  Positioned(left:width<500?8:20,top:12,child:Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:7),decoration:BoxDecoration(color:Colors.white.withOpacity(.88),borderRadius:BorderRadius.circular(17)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
   Text(_class<=4?'Привет, исследователь!':_class<=7?'Время новых открытий':_class<=9?'Твоя территория знаний':'Персональный учебный центр',style:TextStyle(fontSize:16,fontWeight:FontWeight.w900,color:_class<=9?Colors.white:const Color(0xFF18345F))),
   Text(_class<=4?'Учись, играй и открывай новое':_class<=7?'Исследуй сложные темы и экспериментируй':_class<=9?'Развивай навыки и готовься к экзаменам':'Планируй подготовку и отслеживай результат',style:TextStyle(fontWeight:FontWeight.w700,color:_class<=9?Colors.white:const Color(0xFF52647B),fontSize:10))
  ]))),
  Positioned(right:8,top:9,child:Column(children:[_stat('⭐','Накоплено звёзд',SaveManager.instance.stars.toString()),const SizedBox(height:6),_stat('🎓','Твой класс','$_class класс')])),
  Positioned(left:8,bottom:5,child:IconButton(onPressed:()=>VoiceManager.instance.speak('Привет, друг! Учись, развивайся и побеждай!'),icon:const Icon(Icons.volume_up,color:_class<=9?Colors.white:const Color(0xFF18345F))))
 ])));
 Widget _stat(String icon,String title,String value)=>Container(width:120,padding:const EdgeInsets.all(7),decoration:BoxDecoration(color:Colors.white.withOpacity(.93),borderRadius:BorderRadius.circular(16),boxShadow:const[BoxShadow(color:Color(0x223A5F94),blurRadius:8,offset:Offset(0,3))]),child:Row(children:[Text(icon,style:const TextStyle(fontSize:19)),const SizedBox(width:4),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:9,fontWeight:FontWeight.w800)),Text(value,style:const TextStyle(fontSize:13,fontWeight:FontWeight.w900))]))]));
 String _emoji(String t){
  if(t.contains('Матем'))return '➗';if(t.contains('Русск'))return '📖';if(t.contains('Хими'))return '⚗️';if(t.contains('Физ'))return '⚛️';if(t.contains('Истор'))return '🌍';if(t.contains('Информ'))return '💻';if(t.contains('Татарский язык'))return '🌺';if(t.contains('Татарская литература'))return '🪶';if(t.contains('Обществ'))return '🏛️';if(t.contains('Геометр'))return '📐';if(t.contains('Окружа'))return '🌱';return '📚';
 }
}