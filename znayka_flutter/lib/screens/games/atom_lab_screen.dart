import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Interactive, depth-shaded atom model. Select an element and change its
/// particles to explore atomic number, mass number and electric charge.
class AtomLabScreen extends StatefulWidget {
 const AtomLabScreen({super.key});
 @override State<AtomLabScreen> createState()=>_AtomLabScreenState();
}
class _AtomLabScreenState extends State<AtomLabScreen>{
 int protons=6,neutrons=6,electrons=6;
 static const names=['','Водород','Гелий','Литий','Бериллий','Бор','Углерод','Азот','Кислород','Фтор','Неон'];
 String get element=>protons<names.length?names[protons]:'Элемент №$protons';
 int get charge=>protons-electrons;
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Атомная лаборатория',style:TextStyle(fontWeight:FontWeight.w900))),
  body:Container(decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFFEAF5FF),Color(0xFFF5F0FF)],begin:Alignment.topCenter,end:Alignment.bottomCenter)),
   child:SafeArea(child:LayoutBuilder(builder:(context,c){
    final availableWidth = (c.maxWidth - 32).clamp(100.0, 380.0).toDouble();
    final availableHeight = (c.maxHeight * .42).clamp(100.0, 380.0).toDouble();
    final side = math.min(availableWidth, availableHeight).toDouble();
    return ListView(padding:const EdgeInsets.all(16),children:[
     Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(element,style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:Color(0xFF1B477A))),
      Text('Порядковый номер: $protons • Массовое число: ${protons+neutrons}',style:const TextStyle(color:Color(0xFF60758F))),
      const SizedBox(height:8),Wrap(spacing:6,children:[for(var i=1;i<=10;i++)ChoiceChip(label:Text('$i'),selected:protons==i,onSelected:(_)=>setState(()=>protons=electrons=neutrons=i))]),
     ])),
     const SizedBox(height:12),
     Center(child:SizedBox(width:side,height:side,child:CustomPaint(painter:_AtomPainter(protons:protons,neutrons:neutrons,electrons:electrons)))),
     const SizedBox(height:12),
     Row(children:[
      Expanded(child:_counter('Протоны',protons,()=>setState(()=>protons++),()=>setState(()=>protons=math.max(1,protons-1)))),
      const SizedBox(width:8),Expanded(child:_counter('Нейтроны',neutrons,()=>setState(()=>neutrons++),()=>setState(()=>neutrons=math.max(0,neutrons-1)))),
     ]),
     const SizedBox(height:8),
     Row(children:[
      Expanded(child:_counter('Электроны',electrons,()=>setState(()=>electrons++),()=>setState(()=>electrons=math.max(0,electrons-1)))),
      const SizedBox(width:8),Expanded(child:Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
       const Text('Заряд атома',style:TextStyle(fontWeight:FontWeight.w700,color:Color(0xFF61758D))),
       Text(charge==0?'Нейтральный':charge>0?'+$charge':'$charge',style:TextStyle(fontSize:19,fontWeight:FontWeight.w900,color:charge==0?Colors.green:Colors.deepOrange)),
      ]))),
     ]),
     const SizedBox(height:12),
     FilledButton.icon(onPressed:()=>setState(()=>electrons=protons),icon:const Icon(Icons.balance_rounded),label:const Text('Сделать атом нейтральным')),
     const Text('Красные частицы — протоны, серые — нейтроны, синие — электроны. Меняй их число и наблюдай за зарядом и массовым числом.',textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:Color(0xFF6E8199))),
    ]);
   })),
  ),
 );
 Widget _counter(String title,int value,VoidCallback add,VoidCallback remove)=>Container(padding:const EdgeInsets.all(9),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(16)),child:Column(children:[
  Text(title,style:const TextStyle(fontWeight:FontWeight.w800,color:Color(0xFF61758D))),
  Row(children:[IconButton(onPressed:remove,icon:const Icon(Icons.remove_circle_outline)),Expanded(child:Text('$value',textAlign:TextAlign.center,style:const TextStyle(fontSize:21,fontWeight:FontWeight.w900))),IconButton(onPressed:add,icon:const Icon(Icons.add_circle_outline))]),
 ]));
}
class _AtomPainter extends CustomPainter{
 const _AtomPainter({required this.protons,required this.neutrons,required this.electrons});
 final int protons,neutrons,electrons;
 @override void paint(Canvas canvas,Size size){
  final c=Offset(size.width/2,size.height/2),u=size.shortestSide;
  final radii=[u*.23,u*.40];
  canvas.drawCircle(c.translate(0,8),u*.12,Paint()..color=const Color(0x22304D76)..maskFilter=const MaskFilter.blur(BlurStyle.normal,16));
  for(var s=0;s<2;s++){
   canvas.save();canvas.translate(c.dx,c.dy);canvas.rotate(s==0?-.3:.48);canvas.scale(1,.43);
   canvas.drawOval(Rect.fromCenter(center:Offset.zero,width:radii[s]*2,height:radii[s]*2),Paint()..color=const Color(0x99558FCB)..style=PaintingStyle.stroke..strokeWidth=2.5);
   canvas.restore();
  }
  for(var i=0;i<math.min(electrons,18);i++){
   final shell=i<2?0:1,count=shell==0?math.min(electrons,2):math.max(1,electrons-2),index=shell==0?i:i-2;
   final a=index/count*math.pi*2+(shell==0?-.3:.48),p=c+Offset(math.cos(a)*radii[shell],math.sin(a)*radii[shell]*.43);
   canvas.drawCircle(p,8,Paint()..shader=const RadialGradient(center:Alignment(-.4,-.4),colors:[Colors.white,Color(0xFF53B8FF),Color(0xFF1768C8)]).createShader(Rect.fromCircle(center:p,radius:8)));
  }
  for(var i=0;i<math.min(protons+neutrons,18);i++){
   final a=i*2.399,r=u*(.012+(i%3)*.014),p=c+Offset(math.cos(a)*r,math.sin(a)*r),color=i<protons?const Color(0xFFE95D68):const Color(0xFF899AAF);
   canvas.drawCircle(p.translate(0,2),u*.052,Paint()..color=const Color(0x33405D80)..maskFilter=const MaskFilter.blur(BlurStyle.normal,4));
   canvas.drawCircle(p,u*.05,Paint()..shader=RadialGradient(center:const Alignment(-.35,-.4),colors:[Colors.white,color]).createShader(Rect.fromCircle(center:p,radius:u*.05)));
  }
  final t=TextPainter(text:TextSpan(text:'p+ $protons   n0 $neutrons',style:const TextStyle(fontSize:10,color:Color(0xFF304C70),fontWeight:FontWeight.w900)),textDirection:TextDirection.ltr)..layout();
  t.paint(canvas,Offset(c.dx-t.width/2,c.dy+u*.14));
 }
 @override bool shouldRepaint(covariant _AtomPainter old)=>old.protons!=protons||old.neutrons!=neutrons||old.electrons!=electrons;
}
