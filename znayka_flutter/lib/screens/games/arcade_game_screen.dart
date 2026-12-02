import 'package:flutter/material.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/services/voice_manager.dart';
class ArcadeGameScreen extends StatefulWidget {
 const ArcadeGameScreen({super.key,required this.gameIndex}); final int gameIndex;
 @override State<ArcadeGameScreen> createState()=>_ArcadeGameScreenState();
}
class _ArcadeGameScreenState extends State<ArcadeGameScreen>{
 static const titles=['','Алхимик Элементов','Словесный Паркур','Машина Времени','Код Робота'];
 static const colors=[Colors.blue,Color(0xFF32A875),Color(0xFFFF9C42),Color(0xFF9278DE),Color(0xFF2CA9C0)];
 static const events=['Появление динозавров','Первые люди','Изобретение колеса','Запуск первого спутника'];
 static const shuffled=['Запуск первого спутника','Появление динозавров','Изобретение колеса','Первые люди'];
 static const letters=['К','О','Т','М','А','С'];
 final selectedLetters=<String>[],commandsQueue=<String>[],ingredients=<String>[];
 late List<String> timeline;
 int score=0,level=1,robot=0; bool success=false;
 @override void initState(){super.initState();timeline=List.of(shuffled);}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(titles[widget.gameIndex],style:const TextStyle(fontWeight:FontWeight.w900)),actions:[Padding(padding:const EdgeInsets.only(right:14),child:Center(child:Text('⭐ '+score.toString(),style:const TextStyle(fontWeight:FontWeight.w900))))]),
 body:Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFEAF5FF),Color(0xFFF9F1FF)])),child:SafeArea(child:Padding(padding:const EdgeInsets.all(16),child:Column(children:[
 Row(children:[Expanded(child:Text('УРОВЕНЬ '+level.toString(),style:const TextStyle(fontWeight:FontWeight.w900))),Text('Комбо x'+(score>0?'2':'1'),style:TextStyle(color:colors[widget.gameIndex],fontWeight:FontWeight.w900))]),
 const SizedBox(height:8),ClipRRect(borderRadius:BorderRadius.circular(20),child:LinearProgressIndicator(value:success?1:.45,minHeight:9,color:colors[widget.gameIndex])),
 const SizedBox(height:14),Expanded(child:_playArea()),
 if(success)const ClayCard(color:Color(0xFFB8F2C2),child:Row(children:[Icon(Icons.stars_rounded,color:Color(0xFF299B4B),size:34),SizedBox(width:10),Expanded(child:Text('Правильно! Отличная работа! +10 ⭐',style:TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF176B36))))])),
 const SizedBox(height:12),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:_reset,icon:const Icon(Icons.refresh),label:const Text('Сначала'))),const SizedBox(width:10),Expanded(child:FilledButton.icon(onPressed:success?_next:null,icon:const Icon(Icons.arrow_forward),label:const Text('Дальше')))])
 ])))));
 Widget _playArea(){switch(widget.gameIndex){case 1:return _alchemy();case 2:return _parkour();case 3:return _timeMachine();default:return _robot();}}
 Widget _alchemy()=>Column(children:[
 const Text('Перетащи два реагента в котёл',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900),textAlign:TextAlign.center),const SizedBox(height:15),
 Row(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[_reagent('🔴','Рубин'),_reagent('🔵','Сапфир'),_reagent('🟡','Солнце')]),const Spacer(),
 DragTarget<String>(onAcceptWithDetails:(d){setState(()=>ingredients.add(d.data));if(ingredients.length>=2){setState(()=>success=true);score+=10;VoiceManager.instance.speak('Получилось! Ты настоящий алхимик!');}},
 builder:(ctx,candidates,rejected)=>AnimatedContainer(duration:const Duration(milliseconds:220),width:210,height:190,decoration:BoxDecoration(gradient:LinearGradient(colors:ingredients.length>=2?[const Color(0xFFB9EBD8),const Color(0xFF4BBF9A)]:[const Color(0xFFB4D9F5),const Color(0xFF397FC5)]),borderRadius:const BorderRadius.vertical(top:Radius.circular(60),bottom:Radius.circular(35)),border:Border.all(color:Colors.white,width:5),boxShadow:const[BoxShadow(color:Color(0x443B6592),blurRadius:18,offset:Offset(0,8))]),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Text(ingredients.isEmpty?'🫧':ingredients.join(' + '),style:const TextStyle(fontSize:27)),const Text('КОТЁЛ',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:20)),if(ingredients.length==1)const Text('Добавь ещё один!',style:TextStyle(color:Colors.white))]))),
 const Spacer(),const Text('Перетащи колбы в котёл 👆',style:TextStyle(fontWeight:FontWeight.w800,color:Colors.blueGrey))]);
 Widget _reagent(String emoji,String name)=>Draggable<String>(data:emoji,feedback:Material(color:Colors.transparent,child:Text(emoji,style:const TextStyle(fontSize:55))),child:Column(children:[Container(width:76,height:95,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(22),border:Border.all(color:colors[1],width:3),boxShadow:const[BoxShadow(color:Color(0x22345A82),blurRadius:10,offset:Offset(0,5))]),child:Center(child:Text(emoji,style:const TextStyle(fontSize:42)))),Text(name,style:const TextStyle(fontWeight:FontWeight.w900))]));
 Widget _parkour()=>Column(children:[
 const Text('Собери слово «КОТ»',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:14),
 Container(height:130,width:double.infinity,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF9CD9FF),Color(0xFFDBF4FF)]),borderRadius:BorderRadius.circular(25)),child:Stack(children:[Positioned(left:12,right:12,bottom:22,child:Container(height:18,decoration:BoxDecoration(color:const Color(0xFF3D9D59),borderRadius:BorderRadius.circular(12)))),Center(child:Text(selectedLetters.isEmpty?'🏃‍♂️':selectedLetters.join('  '),style:const TextStyle(fontSize:44,fontWeight:FontWeight.w900,color:Color(0xFF184D9B))))])),
 const SizedBox(height:20),Wrap(spacing:10,runSpacing:10,alignment:WrapAlignment.center,children:[for(final l in letters)if(!selectedLetters.contains(l))ElevatedButton(onPressed:(){setState(()=>selectedLetters.add(l));if(selectedLetters.length==3){if(selectedLetters.join()=='КОТ'){setState(()=>success=true);score+=10;VoiceManager.instance.speak('Слово собрано! Молодец!');}else{setState(()=>selectedLetters.clear());}}},child:Text(l,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900)))]),
 const Spacer(),FilledButton.icon(onPressed:()=>setState(()=>selectedLetters.clear()),icon:const Icon(Icons.refresh),label:const Text('Повторить прыжок'))]);
 Widget _timeMachine()=>Column(children:[
 const Text('Расставь события от древнего к новому',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900),textAlign:TextAlign.center),const SizedBox(height:14),
 Expanded(child:ReorderableListView(children:[for(var i=0;i<timeline.length;i++)Container(key:ValueKey(timeline[i]),margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),boxShadow:const[BoxShadow(color:Color(0x22345A82),blurRadius:8,offset:Offset(0,4))]),child:ListTile(leading:CircleAvatar(backgroundColor:colors[3],child:Text((i+1).toString(),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),title:Text(timeline[i],style:const TextStyle(fontWeight:FontWeight.w800)),trailing:const Icon(Icons.drag_handle)))],onReorder:(a,b){setState((){if(b>a)b--;final item=timeline.removeAt(a);timeline.insert(b,item);});})),
 const SizedBox(height:12),FilledButton(onPressed:(){if(timeline.join('|')==events.join('|')){setState(()=>success=true);score+=10;VoiceManager.instance.speak('Хронология верна!');}else{ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Попробуй ещё раз: вспомни порядок событий.')));}},child:const Text('Проверить хронологию'))]);
 Widget _robot()=>Column(children:[
 const Text('Составь программу, чтобы робот дошёл до звезды',style:TextStyle(fontSize:18,fontWeight:FontWeight.w900),textAlign:TextAlign.center),const SizedBox(height:12),
 Expanded(child:GridView.builder(itemCount:9,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,crossAxisSpacing:7,mainAxisSpacing:7),itemBuilder:(ctx,i)=>Container(decoration:BoxDecoration(color:i==8?const Color(0xFFFFE58B):Colors.white,borderRadius:BorderRadius.circular(18),boxShadow:const[BoxShadow(color:Color(0x22345A82),blurRadius:7,offset:Offset(0,4))]),child:Center(child:Text(i==robot?'🤖':i==8?'⭐':'',style:const TextStyle(fontSize:30)))))),
 Wrap(spacing:8,children:[for(final cmd in ['↑','↓','←','→'])FilledButton(onPressed:()=>setState(()=>commandsQueue.add(cmd)),child:Text(cmd,style:const TextStyle(fontSize:22)))]),
 const SizedBox(height:8),Text('Команды: '+(commandsQueue.isEmpty?'—':commandsQueue.join(' ')),style:const TextStyle(fontWeight:FontWeight.w900)),
 Row(children:[TextButton(onPressed:()=>setState(()=>commandsQueue.clear()),child:const Text('Очистить')),const Spacer(),FilledButton(onPressed:(){var pos=0;for(final cmd in commandsQueue){if(cmd=='↑')pos-=3;if(cmd=='↓')pos+=3;if(cmd=='←')pos--;if(cmd=='→')pos++;}pos=pos.clamp(0,8).toInt();setState(()=>robot=pos);if(pos==8){setState(()=>success=true);score+=10;VoiceManager.instance.speak('Робот нашёл звезду!');}else{ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Робот не дошёл. Измени команды!')));}},child:const Text('Запустить ▶'))])]);
 void _reset(){setState((){success=false;ingredients.clear();selectedLetters.clear();commandsQueue.clear();timeline=List.of(shuffled);robot=0;});}
 void _next(){setState((){success=false;level++;ingredients.clear();selectedLetters.clear();commandsQueue.clear();timeline=List.of(shuffled);robot=0;});}
}