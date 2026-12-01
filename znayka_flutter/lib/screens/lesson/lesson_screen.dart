import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../quiz/quiz_screen.dart';

class LessonScreen extends StatelessWidget {
 const LessonScreen({super.key,required this.subject,required this.topic,required this.schoolClass});
 final String subject,topic; final int schoolClass;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(topic)),body:ListView(padding:const EdgeInsets.all(16),children:[
  ClayCard(color:const Color(0xFFEAF4FF),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('$subject • $schoolClass класс',style:const TextStyle(fontWeight:FontWeight.bold,color:Color(0xFF5799F5))),const SizedBox(height:8),Text(topic,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)),const SizedBox(height:8),const Text('На этом уроке разберём правило, посмотрим примеры и потренируемся применять знания.') ])),
  const SizedBox(height:14),const Text('Правило',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const Text('Внимательно прочитай объяснение. Выдели главное и попробуй пересказать правило своими словами. Для каждого предмета содержание урока должно соответствовать выбранному классу.'),
  const SizedBox(height:14),const Text('Пример',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const Text('Разбери пример по шагам: сначала определи, что известно, затем выбери правило и проверь результат.'),
  const SizedBox(height:14),Wrap(spacing:8,children:[OutlinedButton.icon(onPressed:()=>VoiceManager.instance.speak('$topic. $subject. Прочитай правило и разберись с примером.',character:VoiceCharacter.owl),icon:const Icon(Icons.volume_up),label:const Text('Прослушать')),FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>QuizScreen(subject:subject,topic:topic))),icon:const Icon(Icons.play_arrow),label:const Text('Перейти к упражнениям'))]),
 ]));
}
