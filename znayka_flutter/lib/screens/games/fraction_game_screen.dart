import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/clay_card.dart';
import 'arcade_game_screen.dart';

class GamesScreen extends StatelessWidget {
 const GamesScreen({super.key});
 @override Widget build(BuildContext context) {
  final games=< (String,String,String,Color) >[
   ('Дробный Слайсер','Разрезай пиццу и собирай доли','game_pizza.svg',Color(0xFF368EE8)),
   ('Алхимик Элементов','Смешивай реагенты в лаборатории','game_alchemy.svg',Color(0xFF48B98A)),
   ('Словесный Паркур','Беги и собирай буквы','game_parkour.svg',Color(0xFFFF9B45)),
   ('Машина Времени','Собирай события на шкале времени','game_time.svg',Color(0xFF9278DE)),
   ('Код Робота','Программируй маршрут робота','game_robot.svg',Color(0xFF36AFC0)),
  ];
  return LayoutBuilder(builder:(context,constraints){
   final columns=constraints.maxWidth>=1000?3:constraints.maxWidth>=620?2:1;
   return Container(
    decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFFEAF5FF),Color(0xFFF2F1FF),Color(0xFFFFF3E9)])),
    child:CustomScrollView(slivers:[
     SliverToBoxAdapter(child:Padding(
      padding:const EdgeInsets.fromLTRB(16,16,16,18),
      child:Container(
       height:constraints.maxWidth<560?176:205,
       decoration:BoxDecoration(borderRadius:BorderRadius.circular(30),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x44345B91),blurRadius:22,offset:Offset(0,9))]),
       child:ClipRRect(
        borderRadius:BorderRadius.circular(28),
        child:Stack(fit:StackFit.expand,children:[
         Image.asset('assets/images/bg_sky.png',fit:BoxFit.cover,alignment:Alignment.centerRight,errorBuilder:(_,__,___)=>const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF1688F4),Color(0xFF705BE7)])))),
         const DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.centerLeft,end:Alignment.centerRight,colors:[Color(0xE0174B9D),Color(0x9A2459B5),Colors.transparent],stops:[0,.58,1]))),
         Positioned(right:-8,bottom:-20,width:constraints.maxWidth<560?175:235,height:constraints.maxWidth<560?185:225,child:Image.asset('assets/images/mascot_boy_robot.png',fit:BoxFit.contain,alignment:Alignment.bottomRight,errorBuilder:(_,__,___)=>const SizedBox.shrink())),
         Positioned(left:20,top:20,right:constraints.maxWidth<560?130:190,child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('Большая игровая площадка',maxLines:2,overflow:TextOverflow.ellipsis,style:TextStyle(color:Colors.white,fontSize:constraints.maxWidth<560?20:26,fontWeight:FontWeight.w900,height:1.05,shadows:[Shadow(color:Color(0x66304C83),blurRadius:8,offset:Offset(0,2))])),
          const SizedBox(height:8),
          const Text('Пять приключений: экспериментируй, решай задачи и собирай звёзды!',maxLines:3,overflow:TextOverflow.ellipsis,style:TextStyle(color:Color(0xFFF0F7FF),fontSize:12,fontWeight:FontWeight.w800,height:1.3)),
          const SizedBox(height:10),
          Container(padding:const EdgeInsets.symmetric(horizontal:12,vertical:7),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFFFFD34D),Color(0xFFFF941C)]),borderRadius:BorderRadius.circular(18),boxShadow:const[BoxShadow(color:Color(0x663D4B8A),blurRadius:8,offset:Offset(0,4))]),child:const Text('Выбирай игру  →',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
         ])),
        ]),
       ),
      ),
     )),
     SliverPadding(
      padding:const EdgeInsets.fromLTRB(16,0,16,24),
      sliver:SliverGrid(
       gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:columns,mainAxisSpacing:14,crossAxisSpacing:14,childAspectRatio:columns==1?2.75:1.55),
       delegate:SliverChildBuilderDelegate((context,index)=>_gameCard(context,games,index),childCount:games.length),
      ),
     ),
    ]),
   );
  });
 }
 Widget _gameCard(BuildContext context,List<(String,String,String,Color)> games,int index){
  final game=games[index];
  final color=game.$4;
  return Material(
   color:Colors.transparent,
   elevation:8,
   shadowColor:color.withOpacity(.34),
   borderRadius:BorderRadius.circular(27),
   child:InkWell(
    borderRadius:BorderRadius.circular(27),
    onTap:(){
     if(index==0){Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>const FractionGameScreen()));}
     else{Navigator.push(context,MaterialPageRoute<void>(builder:(_)=>ArcadeGameScreen(gameIndex:index)));}
    },
    child:Ink(
     decoration:BoxDecoration(
      gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color.lerp(color,Colors.white,.12)!,Color.lerp(color,Colors.black,.12)!]),
      borderRadius:BorderRadius.circular(27),
      border:Border.all(color:Colors.white,width:2),
      boxShadow:const[BoxShadow(color:Color(0x22FFFFFF),blurRadius:5,offset:Offset(-2,-2))],
     ),
     child:Padding(
      padding:const EdgeInsets.all(14),
      child:Row(children:[
       Container(width:columnsFor(context)<2?70:78,height:70,padding:const EdgeInsets.all(7),decoration:BoxDecoration(color:Colors.white.withOpacity(.96),borderRadius:BorderRadius.circular(21),border:Border.all(color:Colors.white,width:2),boxShadow:const[BoxShadow(color:Color(0x33304C83),blurRadius:10,offset:Offset(0,5))]),child:SvgPicture.asset('assets/images/'+game.$3,fit:BoxFit.contain)),
       const SizedBox(width:13),
       Expanded(child:Column(mainAxisAlignment:MainAxisAlignment.center,crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(game.$1,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16,shadows:[Shadow(color:Color(0x66304C83),blurRadius:6,offset:Offset(0,2))])),
        const SizedBox(height:4),
        Text(game.$2,maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.w700)),
        const SizedBox(height:5),
        const Text('Уровни • звёзды • награды',maxLines:1,overflow:TextOverflow.ellipsis,style:TextStyle(color:Colors.white70,fontSize:9,fontWeight:FontWeight.w800)),
       ])),
       const Icon(Icons.play_circle_fill_rounded,color:Colors.white,size:31),
      ]),
     ),
    ),
   ),
  );
 }
 int columnsFor(BuildContext context)=>MediaQuery.sizeOf(context).width>=620?2:1;
}

class FractionGameScreen extends StatefulWidget {
 const FractionGameScreen({super.key});
 @override State<FractionGameScreen> createState()=>_FractionGameScreenState();
}
class _FractionGameScreenState extends State<FractionGameScreen> {
 static const targets=[2,3,4,6];
 int level=0,score=0,combo=0;
 final cuts=<double>[];
 final trail=<Offset>[];
 Offset? start,last;
 bool done=false,wrong=false;
 String message='Проведи ножом через центр пиццы от края до края!';
 int get parts=>targets[level];
 String get fraction=>'1/$parts';
 int get requiredCuts=>parts==2?1:parts==3?3:parts~/2;

 void finishCut(Size size){
  if(done||start==null||last==null)return;
  final center=Offset(size.width/2,size.height/2),radius=size.shortestSide*.43;
  final a=start!-center,b=last!-center,mid=Offset((start!.dx+last!.dx)/2,(start!.dy+last!.dy)/2);
  final radial=parts==3;
  if(radial){
   final endpoint=a.distance>b.distance?a:b;
   final near=a.distance<b.distance?a:b;
   if(endpoint.distance<radius*.68||near.distance>radius*.28){setState(()=>message='Для трёх долек веди нож от центра к краю.');return;}
  }else if((mid-center).distance>radius*.2){setState(()=>message='Смотри на пунктир: веди нож через центр пиццы.');return;}
  else if(a.distance<radius*.68||b.distance<radius*.68){
   setState(()=>message='Проведи разрез от края до края через центр.');return;
  }
  var angle=math.atan2((radial?(a.distance>b.distance?a:b):a).dy,(radial?(a.distance>b.distance?a:b):a).dx);
  if(radial){
   angle=(angle%(math.pi*2)+math.pi*2)%(math.pi*2);
   final expected=[0.0,math.pi*2/3,math.pi*4/3];
   if((angle-expected[cuts.length.clamp(0,2).toInt()]).abs()>.42){setState(()=>message='Следуй следующей пунктирной линии — так дольки будут равными.');return;}
  }else{
   angle=(angle%math.pi+math.pi)%math.pi;
   if(parts>2){
    final expected=List<double>.generate(requiredCuts,(i)=>i*math.pi*2/parts);
    if((angle-expected[cuts.length.clamp(0,requiredCuts-1).toInt()]).abs()>.38){setState(()=>message='Совмести нож со следующей пунктирной линией.');return;}
   }
  }
  setState((){cuts.add(angle);message=cuts.length>=requiredCuts?'Готово! Перетащи долю $fraction на тарелку.':'Отлично! Повтори движение по следующей пунктирной линии.';});
  if(cuts.length>=requiredCuts)VoiceManager.instance.speak('Отлично! Пицца разделена. Перетащи одну долю на тарелку.',character:VoiceCharacter.owl);
 }
 void drop(String value){
  if(value!=fraction||cuts.length<requiredCuts||done){setState((){wrong=true;message='Почти! Сначала сделай нужные равные части.';});Future<void>.delayed(const Duration(milliseconds:600),(){if(mounted)setState(()=>wrong=false);});return;}
  setState((){done=true;score+=10+combo*5;combo++;message='Молодец! Ты собрал долю $fraction!';});
  VoiceManager.instance.speak('Молодец! Отличная работа!',character:VoiceCharacter.owl);
 }
 void reset(){cuts.clear();trail.clear();start=null;last=null;done=false;wrong=false;message='Проведи ножом через центр пиццы от края до края!';}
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
     Center(child:GestureDetector(key:const ValueKey('fraction-slice-surface'),onPanStart:(d){setState((){start=d.localPosition;last=d.localPosition;trail..clear()..add(d.localPosition);});},onPanUpdate:(d){setState((){last=d.localPosition;trail.add(d.localPosition);if(trail.length>28)trail.removeAt(0);});},onPanEnd:(d){finishCut(Size(side,side));setState(()=>trail.clear());},
      child:SizedBox(width:side,height:side,child:CustomPaint(painter:PizzaPainter(cuts:cuts,done:done,parts:parts,trail:trail))))),
     const Spacer(),
     Row(children:[
      Expanded(child:Draggable<String>(key:const ValueKey('fraction-token'),data:fraction,maxSimultaneousDrags:done||cuts.length<requiredCuts?0:1,
       feedback:FractionToken(value:fraction),childWhenDragging:Opacity(opacity:.25,child:FractionToken(value:fraction)),child:FractionToken(value:fraction))),
      const SizedBox(width:14),
      Expanded(child:DragTarget<String>(key:const ValueKey('fraction-plate-target'),onAcceptWithDetails:(d)=>drop(d.data),builder:(context,candidates,rejected)=>AnimatedContainer(duration:const Duration(milliseconds:180),height:82,
       decoration:BoxDecoration(color:wrong?const Color(0xFFFFE1E1):const Color(0xFFDCEBFA),borderRadius:BorderRadius.circular(24),border:Border.all(color:candidates.isNotEmpty?Colors.green:Colors.white,width:3),boxShadow:const [BoxShadow(color:Color(0x22345A82),blurRadius:12,offset:Offset(0,6))]),
       child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(done?Icons.check_circle_rounded:Icons.restaurant_rounded,size:29,color:done?Colors.green:const Color(0xFF477EAE)),Text(done?'На тарелке!':'Тарелка',style:const TextStyle(fontWeight:FontWeight.w900))])))),
     ]),
     const SizedBox(height:10),
     if(done)SizedBox(width:double.infinity,child:FilledButton.icon(key:const ValueKey('fraction-next'),onPressed:next,icon:const Icon(Icons.arrow_forward_rounded),label:Text(level==targets.length-1?'Завершить игру':'Следующий уровень')))
     else const Text('Подсказка: веди нож по пунктирной линии. Дольки будут равными.',style:TextStyle(fontSize:11,color:Color(0xFF74849B))),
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
 const PizzaPainter({required this.cuts,required this.done,required this.parts,required this.trail});final List<double> cuts;final bool done;final int parts;final List<Offset> trail;
 @override void paint(Canvas canvas,Size size){
  final c=Offset(size.width/2,size.height/2),r=size.shortestSide*.43,rect=Rect.fromCircle(center:c,radius:r);
  canvas.drawCircle(c.translate(0,8),r+5,Paint()..color=const Color(0x333C4E68)..maskFilter=const MaskFilter.blur(BlurStyle.normal,12));
  canvas.drawCircle(c,r+8,Paint()..shader=const LinearGradient(colors:[Color(0xFFFFD77A),Color(0xFFB96B30)]).createShader(rect.inflate(8)));
  canvas.drawCircle(c,r,Paint()..shader=const RadialGradient(center:Alignment(-.3,-.35),colors:[Color(0xFFFFE8A6),Color(0xFFFFC45F),Color(0xFFE79A42)]).createShader(rect));
  final guidePaint=Paint()..color=const Color(0xAAFFFFFF)..strokeWidth=2..style=PaintingStyle.stroke;
  final guideCount=parts==2?1:parts==3?3:parts~/2;
  for(var i=cuts.length;i<guideCount;i++){
   final angle=parts==3?i*math.pi*2/3:i*math.pi/(parts~/2);
   final v=Offset(math.cos(angle),math.sin(angle));
   if(parts==3){_dashed(canvas,c,c+v*r*.96,guidePaint);}
   else{_dashed(canvas,c-v*r*.96,c+v*r*.96,guidePaint);}
  }
  for(var i=0;i<9;i++){final a=i*math.pi*2/9,p=c+Offset(math.cos(a),math.sin(a))*r*.56;canvas.drawCircle(p,r*.065,Paint()..color=const Color(0xFFC94F43));canvas.drawCircle(p.translate(-2,-2),r*.018,Paint()..color=const Color(0xFFFFD9A2));}
  for(final a in cuts){
   final v=Offset(math.cos(a),math.sin(a));
   final from=parts==3?c:c-v*r;
   final to=c+v*r;
   final cutPaint=Paint()..color=(done?const Color(0xFF39A96B):Colors.white)..strokeWidth=5..strokeCap=StrokeCap.round;
   canvas.drawLine(from,to,cutPaint);
   canvas.drawLine(from,to,Paint()..color=const Color(0xFF9A5A2D)..strokeWidth=1.5);
  }
  if(trail.length>1){
   final path=Path()..moveTo(trail.first.dx,trail.first.dy);
   for(final point in trail.skip(1)){path.lineTo(point.dx,point.dy);}
   canvas.drawPath(path,Paint()..color=const Color(0x66FF8A28)..style=PaintingStyle.stroke..strokeWidth=13..strokeCap=StrokeCap.round..maskFilter=const MaskFilter.blur(BlurStyle.normal,7));
   canvas.drawPath(path,Paint()..color=const Color(0xFFFFF4C7)..style=PaintingStyle.stroke..strokeWidth=4..strokeCap=StrokeCap.round);
   final tip=trail.last;
   canvas.drawCircle(tip,7,Paint()..color=const Color(0xFFFFB33F)..maskFilter=const MaskFilter.blur(BlurStyle.normal,5));
   canvas.drawCircle(tip,3,Paint()..color=Colors.white);
  }
  canvas.drawCircle(c,r,Paint()..style=PaintingStyle.stroke..strokeWidth=3..color=const Color(0xFFB66D32));
 }
 void _dashed(Canvas canvas,Offset a,Offset b,Paint paint){final delta=b-a;final count=(delta.distance/10).floor();for(var i=0;i<count;i+=2){final p1=a+delta*(i/count);final p2=a+delta*(math.min(i+1,count)/count);canvas.drawLine(p1,p2,paint);}}
 @override bool shouldRepaint(covariant PizzaPainter old)=>old.cuts.length!=cuts.length||old.done!=done||old.parts!=parts||old.trail.length!=trail.length||(!trail.isEmpty&&old.trail.isNotEmpty&&old.trail.last!=trail.last);
}
