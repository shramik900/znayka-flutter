import 'package:flutter/material.dart';
import '../../models/subject.dart';
import '../../core/widgets/clay_card.dart';
import '../lesson/lesson_screen.dart';

class SubjectScreen extends StatelessWidget {
 const SubjectScreen({super.key,required this.subject,required this.schoolClass});
 final Subject subject; final int schoolClass;
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(subject.title)),body:ListView(padding:const EdgeInsets.all(16),children:[
  ClayCard(color:subject.color,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(subject.icon,color:Colors.white,size:48),Text(subject.title,style:const TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)),Text('$schoolClass класс • учебная программа',style:const TextStyle(color:Colors.white))])),
  const SizedBox(height:16),const Text('Темы для изучения',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
  for(final topic in _topics(subject.title,schoolClass)) Card(child:ListTile(leading:const Icon(Icons.auto_awesome,color:Colors.amber),title:Text(topic),subtitle:const Text('Теория • примеры • упражнения • проверка'),trailing:const Icon(Icons.chevron_right),onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>LessonScreen(subject:subject.title,topic:topic,schoolClass:schoolClass))))),
 ]));
 List<String> _topics(String s,int c){if(s=='Математика')return c<=4?['Сложение и вычитание','Умножение и деление','Задачи и величины']:['Доли и дроби','Действия с числами','Уравнения','Геометрические величины'];if(s=='Русский язык')return ['Части речи','Состав слова','Правописание','Предложение и текст'];if(s=='Татарский язык')return ['Сүз төркемнәре','Сүз төзелеше','Җөмлә'];return ['Основные понятия','Правила и закономерности','Практические задания'];}
}
