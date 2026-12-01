import 'package:flutter/material.dart';
import '../../core/services/save_manager.dart';
class MistakesScreen extends StatefulWidget{const MistakesScreen({super.key});@override State<MistakesScreen> createState()=>_MistakesScreenState();}
class _MistakesScreenState extends State<MistakesScreen>{@override Widget build(BuildContext context){final items=SaveManager.instance.mistakes;return items.isEmpty?const Center(child:Text('Пока нет ошибок. Так держать!')):ListView(padding:const EdgeInsets.all(16),children:[for(final item in items)Card(child:ListTile(leading:const Icon(Icons.refresh,color:Colors.orange),title:Text(item),trailing:IconButton(icon:const Icon(Icons.check_circle_outline),onPressed:()async{await SaveManager.instance.removeMistake(item);setState((){});}))) ]);}}
