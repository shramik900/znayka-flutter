import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/save_manager.dart';
import '../../core/services/voice_manager.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clay_card.dart';
import '../../data/subjects.dart';
import '../subject/subject_screen.dart';
import '../olympiads/olympiads_screen.dart';
import '../games/games_screen.dart';
import '../mistakes/mistakes_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatefulWidget { const HomeScreen({super.key}); @override State<HomeScreen> createState()=>_HomeScreenState(); }
class _HomeScreenState extends State<HomeScreen> {
 int _class = 7; int _tab = 0;
 @override void initState(){ super.initState(); _class=SaveManager.instance.schoolClass; }
 void _open(Widget page)=>Navigator.push(context,MaterialPageRoute(builder:(_)=>page)).then((_)=>setState((){}));
 @override Widget build(BuildContext context) {
  final pages = <Widget>[_school(), OlympiadsScreen(schoolClass: _class, onClassChanged: (value) async { await SaveManager.instance.setSchoolClass(value); if (mounted) setState(() => _class = value); }), const GamesScreen(), const MistakesScreen(), const SettingsScreen()];
  return PopScope<void>(
   canPop: false,
   onPopInvokedWithResult: (didPop, result) {
    if (!didPop) _confirmExit();
   },
   child: Scaffold(drawer: Drawer(child: SafeArea(child: ListView(padding: const EdgeInsets.all(16), children:[
   const ListTile(title: Text('Знайка',style: TextStyle(fontSize:26,fontWeight:FontWeight.w900)),subtitle: Text('Учиться интересно!')),
   ListTile(
    title: const Text('Выбранный класс'),
    trailing: DropdownButton<int>(
      value: _class,
      items: [for (int grade = 1; grade <= 11; grade++)
        DropdownMenuItem(value: grade, child: Text('$grade класс'))],
      onChanged: (value) async {
        if (value != null) {
          await SaveManager.instance.setSchoolClass(value);
          setState(() => _class = value);
        }
      },
    ),
   ),
   for(final item in <(String,IconData,int)>[('Школа',Icons.school,0),('Олимпиады',Icons.emoji_events,1),('Игры',Icons.sports_esports,2),('Работа над ошибками',Icons.assignment_late,3),('Настройки',Icons.settings,4)])
    ListTile(leading:Icon(item.$2),title:Text(item.$1),selected:_tab==item.$3,onTap:(){setState(()=>_tab=item.$3);Navigator.pop(context);}),
   const Divider(), const ListTile(title:Text('Премиум возможности'),leading:Icon(Icons.workspace_premium,color:Colors.amber)),
  ]))),
  appBar: AppBar(title: Text(['ШКОЛА','ОЛИМПИАДЫ','ИГРЫ','РАБОТА НАД ОШИБКАМИ','НАСТРОЙКИ'][_tab], style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: .5)), actions:[Padding(padding:const EdgeInsets.only(right:16),child:Center(child:Text('⭐ ${SaveManager.instance.stars}',style:const TextStyle(fontWeight:FontWeight.bold))))]),
  body: Container(decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF0F7FF), Color(0xFFE7F1FF), Color(0xFFFFF5ED)])), child: pages[_tab]), bottomNavigationBar: NavigationBar(selectedIndex:_tab,onDestinationSelected:(v)=>setState(()=>_tab=v),destinations:const[
   NavigationDestination(icon:Icon(Icons.school_outlined),label:'Школа'),NavigationDestination(icon:Icon(Icons.emoji_events_outlined),label:'Олимпиады'),NavigationDestination(icon:Icon(Icons.sports_esports_outlined),label:'Игры'),NavigationDestination(icon:Icon(Icons.assignment_late_outlined),label:'Ошибки'),NavigationDestination(icon:Icon(Icons.settings_outlined),label:'Настройки')]),
  ),
  );
 }
 Future<void> _confirmExit() async {
  final shouldExit = await showDialog<bool>(
   context: context,
   builder: (dialogContext) => AlertDialog(
    title: const Text('Выйти из Знайки?'),
    content: const Text('Ты можешь вернуться к занятиям в любое время.'),
    actions: [
     TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Остаться')),
     FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Выйти')),
    ],
   ),
  );
  if (shouldExit == true) await SystemNavigator.pop();
 }
 Widget _school() => LayoutBuilder(
   builder: (context, constraints) {
     final visibleSubjects =
         subjects.where((subject) => subject.isAvailableFor(_class)).toList();
     return SingleChildScrollView(
       padding: const EdgeInsets.all(16),
       child: Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
           ClayCard(
             color: AppTheme.sky,
             child: Row(
               children: [
                 const CircleAvatar(
                   radius: 34,
                   backgroundColor: Colors.white,
                   child: Icon(Icons.smart_toy_rounded, size: 40, color: AppTheme.blue),
                 ),
                 const SizedBox(width: 14),
                 Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       const Text('Привет, друг!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                       const Text('Учись, развивайся и побеждай!'),
                       Text('Твой класс: $_class'),
                     ],
                   ),
                 ),
                 IconButton(
                   onPressed: () => VoiceManager.instance.speak(
                     'Привет, друг! Я Знайка! Готов учиться, развиваться и побеждать?',
                   ),
                   icon: const Icon(Icons.volume_up),
                 ),
               ],
             ),
           ),
           const SizedBox(height: 16),
           Row(
             children: [
               const Expanded(
                 child: Text('Школьные предметы', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
               ),
               DropdownButton<int>(
                 value: _class,
                 items: [
                   for (int i = 1; i <= 11; i++)
                     DropdownMenuItem(value: i, child: Text('$i класс')),
                 ],
                 onChanged: (value) async {
                   if (value != null) {
                     await SaveManager.instance.setSchoolClass(value);
                     setState(() => _class = value);
                   }
                 },
               ),
             ],
           ),
           GridView.builder(
             shrinkWrap: true,
             physics: const NeverScrollableScrollPhysics(),
             gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
               crossAxisCount: constraints.maxWidth > 650 ? 3 : 2,
               crossAxisSpacing: 12,
               mainAxisSpacing: 12,
               childAspectRatio: constraints.maxWidth > 650 ? 1.12 : 1.02,
             ),
             itemCount: visibleSubjects.length,
             itemBuilder: (context, index) {
               final subject = visibleSubjects[index];
               return ClayCard(
                 color: subject.color,
                 onTap: () => _open(SubjectScreen(subject: subject, schoolClass: _class)),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Icon(subject.icon, color: Colors.white, size: 32),
                     Flexible(
                       child: Align(
                         alignment: Alignment.centerLeft,
                         child: Text(subject.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                           style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15, height: 1.05)),
                       ),
                     ),
                     Text(subject.description, maxLines: 2, overflow: TextOverflow.ellipsis,
                       style: const TextStyle(color: Colors.white70, fontSize: 10, height: 1.1)),
                   ],
                 ),
               );
             },
           ),
           const SizedBox(height: 16),
           ClayCard(
             child: Row(
               children: [
                 const Icon(Icons.insights, color: AppTheme.blue, size: 34),
                 const SizedBox(width: 12),
                 const Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text('Твой прогресс', style: TextStyle(fontWeight: FontWeight.bold)),
                       Text('Звёзды за занятия сохраняются на устройстве'),
                     ],
                   ),
                 ),
               ],
             ),
           ),
         ],
       ),
     );
   },
 );
}
