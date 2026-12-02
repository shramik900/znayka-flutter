import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/clay_card.dart';
import 'arcade_game_screen.dart';

class GamesScreen extends StatelessWidget {
 const GamesScreen({super.key});
 @override Widget build(BuildContext context) {
  final games=< (String,String,IconData,Color) >[
   ('Дробный Слайсер','Разрезай пиццу и собирай доли',Icons.pie_chart_rounded,Color(0xFF368EE8)),
   ('Алхимик Элементов','Смешивай реагенты в лаборатории',Icons.science_rounded,Color(0xFF48B98A)),
   ('Словесный Паркур','Беги и собирай буквы',Icons.directions_run_rounded,Color(0xFFFF9B45)),
   ('Машина Времени','Собирай события на шкале времени',Icons.history_edu_rounded,Color(0xFF9278DE)),
   ('Код Робота','Программируй маршрут робота',Icons.smart_toy_rounded,Color(0xFF36AFC0)),
  ];
  return ListView(padding:const EdgeInsets.all(16),children:[
   ClayCard(color:const Color(0xFF287FC4),child:const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    Icon(Icons.sports_esports_rounded,color:Colors.white,size:42),SizedBox(height:8),
    Text('Большая игровая площадка',style:TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900)),
    Text('Все пять приключений открыты! Играй, экспериментируй и собирай звёзды.',style:TextStyle(color:Colors.white)),
   ])),
   const SizedBox(height:18),const Text('ВЫБИРАЙ ПРИКЛЮЧЕНИЕ',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
   const SizedBox(height:12),
   for(var i=0;i<games.length;i++) Padding(padding:const EdgeInsets.only(bottom:13),child:ClayCard(color:games[i].$4,onTap:(){
    if(i==0){Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const FractionGameScreen()));}
    else{Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>ArcadeGameScreen(gameIndex:i)));}
   },child:Row(children:[
    Container(width:62,height:62,decoration:BoxDecoration(color:Colors.white.withOpacity(.24),borderRadius:BorderRadius.circular(19),border:Border.all(color:Colors.white70,width:1.5)),child:Icon(games[i].$3,color:Colors.white,size:36)),
    const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
     Text(games[i].$1,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:17)),
     Text(games[i].$2,style:const TextStyle(color:Colors.white,fontSize:12)),
     const SizedBox(height:5),const Text('Карта уровней • звёзды • награды',style:TextStyle(color:Colors.white70,fontSize:10,fontWeight:FontWeight.w700)),
    ])),const Icon(Icons.play_circle_fill_rounded,color:Colors.white,size:32),
   ]))),
  ]);
 }
}

class FractionGameScreen extends StatefulWidget {
 const FractionGameScreen({super.key});
 @override State<FractionGameScreen> createState()=>_FractionGameScreenState();
}
class _FractionGameScreenState extends State<FractionGameScreen> {
 static const targets=[2,4];
 int level=0,score=0,combo=0;
 final cuts=<double>[];
 Offset? start,last;
 bool done=false,wrong=false;
 String message='Проведи ножом через центр пиццы от края до края!';
 int get parts=>targets[level];
 String get fraction=>parts==2?'1/2':'1/4';

 void finishCut(Size size){
  if(done||start==null||last==null)return;
  final c=Offset(size.width/2,size.height/2),r=size.shortestSide*.43;
  final a=start!-c,b=last!-c,m=Offset((start!.dx+last!.dx)/2,(start!.dy+last!.dy)/2);
  if((m-c).distance>r*.18||a.distance<r*.68||b.distance<r*.68){setState(()=>message='Проведи линию через самый центр пиццы.');return;}
  final angle=math.atan2(a.dy,a.dx);
  for(final old in cuts){final d=(angle-old).abs()%math.pi;if(math.min(d,math.pi-d)<.24){setState(()=>message='Этот разрез уже есть. Попробуй другой!');return;}}
  if(parts==4&&cuts.isNotEmpty){final d=(angle-cuts.first).abs()%math.pi;if((d-math.pi/2).abs()>.28){setState(()=>message='Второй разрез должен пересечь первый под прямым углом.');return;}}
  setState((){cuts.add(angle);message=cuts.length>=parts~/2?'Отлично! Перетащи долю $fraction на тарелку.':'Хороший разрез! Сделай ещё один под прямым углом.';});
  if(cuts.length>=parts~/2)VoiceManager.instance.speak('Отлично! Пицца разрезана. Найди одну долю.',character:VoiceCharacter.owl);
 }
 void drop(String value){
  if(value!=fraction||cuts.length<parts~/2||done){setState((){wrong=true;message='Почти! Сначала сделай нужные равные части.';});Future<void>.delayed(const Duration(milliseconds:600),(){if(mounted)setState(()=>wrong=false);});return;}
  setState((){done=true;score+=10+combo*5;combo++;message='Молодец! Ты собрал долю $fraction!';});
  VoiceManager.instance.speak('Молодец! Отличная работа!',character:VoiceCharacter.owl);
 }
 void reset(){cuts.clear();start=null;last=null;done=false;wrong=false;message='Проведи ножом через центр пиццы от края до края!';}
 void next(){
  if(level==targets.length-1){showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:const Text('Пицца спасена! 🎉'),content:Text('Ты набрал $score очков. Отличная работа!'),actions:[
   FilledButton(onPressed:(){Navigator.pop(ctx);Navigator.pop(context);},child:const Text('В игры')),
   TextButton(onPressed:(){Navigator.pop(ctx);setState((){level=0;score=0;combo=0;reset();});},child:const Text('Ещё раз')),
  ]));return;}
  setState((){level++;reset();});
 }
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Дробный Слайсер',style:TextStyle(fontWeight:FontWeight.w900)),actions:[Padding(padding:const EdgeInsets.only(right:14),child:Center(child:Chip(avatar:const Icon(Icons.star_rounded,color:Colors.amber),label:Text('$score'))))]),
  body:Container(decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Color(0xFFEAF5FF),Color(0xFFFFF4E9)])),
   child:SafeArea(child:LayoutBuilder(builder:(context,c){
    final side=math.min(c.maxWidth-56,c.maxHeight*.47).clamp(205.0,320.0).toDouble();
    return Padding(padding:const EdgeInsets.fromLTRB(18,8,18,14),child:Column(children:[
     Row(children:[Expanded(child:Text('УРОВЕНЬ '+(level+1).toString()+' ИЗ '+targets.length.toString(),style:const TextStyle(fontWeight:FontWeight.w900))),
      Text('Комбо x'+(combo+1).toString(),style:const TextStyle(color:Color(0xFFB36B25),fontWeight:FontWeight.w900))]),
     const SizedBox(height:7),ClipRRect(borderRadius:BorderRadius.circular(20),child:LinearProgressIndicator(value:(level+(done?1:0))/targets.length,minHeight:9)),
     const SizedBox(height:12),Text('Раздели пиццу на $parts равные части',textAlign:TextAlign.center,style:const TextStyle(fontSize:19,fontWeight:FontWeight.w900)),
     const SizedBox(height:5),Text(message,key:const ValueKey('fraction-game-message'),textAlign:TextAlign.center,style:TextStyle(fontSize:13,color:wrong?Colors.red:const Color(0xFF536681),fontWeight:FontWeight.w700)),
     const SizedBox(height:8),
     Center(child:GestureDetector(key:const ValueKey('fraction-slice-surface'),onPanStart:(d)=>start=d.localPosition,onPanUpdate:(d)=>last=d.localPosition,onPanEnd:(d)=>finishCut(Size(side,side)),
      child:SizedBox(width:side,height:side,child:CustomPaint(painter:PizzaPainter(cuts:cuts,done:done))))),
     const Spacer(),
     Row(children:[
      Expanded(child:Draggable<String>(key:const ValueKey('fraction-token'),data:fraction,maxSimultaneousDrags:done||cuts.length<parts~/2?0:1,
       feedback:FractionToken(value:fraction),childWhenDragging:Opacity(opacity:.25,child:FractionToken(value:fraction)),child:FractionToken(value:fraction))),
      const SizedBox(width:14),
      Expanded(child:DragTarget<String>(key:const ValueKey('fraction-plate-target'),onAcceptWithDetails:(d)=>drop(d.data),builder:(context,candidates,rejected)=>AnimatedContainer(duration:const Duration(milliseconds:180),height:82,
       decoration:BoxDecoration(color:wrong?const Color(0xFFFFE1E1):const Color(0xFFDCEBFA),borderRadius:BorderRadius.circular(24),border:Border.all(color:candidates.isNotEmpty?Colors.green:Colors.white,width:3),boxShadow:const [BoxShadow(color:Color(0x22345A82),blurRadius:12,offset:Offset(0,6))]),
       child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(done?Icons.check_circle_rounded:Icons.restaurant_rounded,size:29,color:done?Colors.green:const Color(0xFF477EAE)),Text(done?'На тарелке!':'Тарелка',style:const TextStyle(fontWeight:FontWeight.w900))])))),
     ]),
     const SizedBox(height:10),
     if(done)SizedBox(width:double.infinity,child:FilledButton.icon(key:const ValueKey('fraction-next'),onPressed:next,icon:const Icon(Icons.arrow_forward_rounded),label:Text(level==targets.length-1?'Завершить игру':'Следующий уровень')))
     else const Text('Подсказка: разрез должен пройти через центр.',style:TextStyle(fontSize:11,color:Color(0xFF74849B))),
    ]));
   }))),
 );
}

class FractionToken extends StatelessWidget {
 const FractionToken({super.key,required this.value});final String value;
 @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:16),decoration:BoxDecoration(
  gradient:const LinearGradient(colors:[Color(0xFFFFC45B),Color(0xFFFF963F)]),borderRadius:BorderRadius.circular(22),border:Border.all(color:Colors.white,width:2),
  boxShadow:const [BoxShadow(color:Color(0x55B66B2E),blurRadius:13,offset:Offset(0,7))]),
  child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.touch_app_rounded,color:Colors.white),const SizedBox(width:6),Text(value,style:const TextStyle(fontSize:25,color:Colors.white,fontWeight:FontWeight.w900))]));
}

class PizzaPainter extends CustomPainter {
 const PizzaPainter({required this.cuts,required this.done});final List<double> cuts;final bool done;
 @override void paint(Canvas canvas,Size size){
  final c=Offset(size.width/2,size.height/2),r=size.shortestSide*.43,rect=Rect.fromCircle(center:c,radius:r);
  canvas.drawCircle(c.translate(0,8),r+5,Paint()..color=const Color(0x333C4E68)..maskFilter=const MaskFilter.blur(BlurStyle.normal,12));
  canvas.drawCircle(c,r+8,Paint()..shader=const LinearGradient(colors:[Color(0xFFFFD77A),Color(0xFFB96B30)]).createShader(rect.inflate(8)));
  canvas.drawCircle(c,r,Paint()..shader=const RadialGradient(center:Alignment(-.3,-.35),colors:[Color(0xFFFFE8A6),Color(0xFFFFC45F),Color(0xFFE79A42)]).createShader(rect));
  for(var i=0;i<9;i++){final a=i*math.pi*2/9,p=c+Offset(math.cos(a),math.sin(a))*r*.56;canvas.drawCircle(p,r*.065,Paint()..color=const Color(0xFFC94F43));canvas.drawCircle(p.translate(-2,-2),r*.018,Paint()..color=const Color(0xFFFFD9A2));}
  for(final a in cuts){final v=Offset(math.cos(a),math.sin(a));final cutPaint=Paint()..color=(done?const Color(0xFF39A96B):Colors.white)..strokeWidth=5..strokeCap=StrokeCap.round;canvas.drawLine(c-v*r,c+v*r,cutPaint);canvas.drawLine(c-v*r,c+v*r,Paint()..color=const Color(0xFF9A5A2D)..strokeWidth=1.5);}
  canvas.drawCircle(c,r,Paint()..style=PaintingStyle.stroke..strokeWidth=3..color=const Color(0xFFB66D32));
 }
 @override bool shouldRepaint(covariant PizzaPainter old)=>old.cuts.length!=cuts.length||old.done!=done;
}
