import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flame_forge2d/flame_forge2d.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/voice_manager.dart';
import '../../core/widgets/pixar_3d_button.dart';

enum PhysicsGameMode { scales, slingshot, trampoline, tower, water, magnets }
extension PhysicsGameModeInfo on PhysicsGameMode {
  String get title => const ['Волшебные весы','3D-рогатка знаний','Батуты и гравитация','3D-башня слов и формул','Водная физика и сосуды','Магнитные поля'][index];
  String get hint => const ['Добавляй грузы на чаши и наблюдай за равновесием.','Проведи пальцем, чтобы толкнуть шар и сбить блоки.','Запускай шар на пружинящие платформы.','Сбрасывай блоки и построй устойчивую башню.','Капли падают, сталкиваются и собираются в сосуде.','Толкай шарики и наблюдай за действием магнитного поля.'][index];
  String get emoji => const ['⚖️','🎯','🟣','🧱','💧','🧲'][index];
}
class PhysicsArcadeScreen extends StatefulWidget {
 const PhysicsArcadeScreen({super.key,required this.mode,this.preschoolMode=false});
 final PhysicsGameMode mode; final bool preschoolMode;
 @override State<PhysicsArcadeScreen> createState()=>_PhysicsArcadeScreenState();
}
class _PhysicsArcadeScreenState extends State<PhysicsArcadeScreen>{
 late _ZnaykaPhysicsGame _game; int _score=0;
 @override void initState(){super.initState();_create();if(widget.preschoolMode){VoiceManager.instance.speak(widget.mode.hint,character:VoiceCharacter.owl);}}
 void _create(){_game=_ZnaykaPhysicsGame(widget.mode);}
 void _reset(){setState((){_score=0;_create();});}
 Widget _action(String label,VoidCallback onPressed,{List<Color> colors=const [Color(0xFF35BDF5),Color(0xFF2469E8)]})=>
  Padding(padding:const EdgeInsets.all(4),child:FittedBox(fit:BoxFit.scaleDown,child:SizedBox(width:180,
   child:Pixar3DButton(label:label,onPressed:onPressed,height:46,colors:colors))));
 Widget _scene()=>ClipRRect(borderRadius:BorderRadius.circular(22),child:DecoratedBox(
  decoration:const BoxDecoration(gradient:RadialGradient(center:Alignment(-.4,-.6),radius:1.4,
   colors:[Color(0xFF8EDBFF),Color(0xFF3E82C9),Color(0xFF202E68)])),
  child:GestureDetector(behavior:HitTestBehavior.opaque,
   onPanStart:(d)=>_game.beginDrag(d.localPosition),onPanUpdate:(d)=>_game.dragActive(d.localPosition),
   onPanEnd:(_)=>_game.endDrag(),child:GameWidget<_ZnaykaPhysicsGame>(game:_game))));
 Widget _controls({required bool landscape})=>Container(margin:const EdgeInsets.all(6),padding:const EdgeInsets.all(6),
  decoration:BoxDecoration(color:Colors.white.withOpacity(.86),borderRadius:BorderRadius.circular(22),
   border:Border.all(color:const Color(0xFFB9DDF9),width:1.5),
   boxShadow:const[BoxShadow(color:Color(0x22345B91),blurRadius:12,offset:Offset(0,4))]),
  child:landscape?Column(mainAxisAlignment:MainAxisAlignment.spaceEvenly,children:[
   FittedBox(fit:BoxFit.scaleDown,child:Text(widget.mode.hint,textAlign:TextAlign.center,
    style:const TextStyle(fontSize:12,fontWeight:FontWeight.w800,color:Color(0xFF315174)))),
   _action('Толкнуть',(){HapticFeedback.lightImpact();_game.kickActive(0,-5.5);setState(()=>_score+=10);}),
   _action('Добавить предмет',(){HapticFeedback.selectionClick();_game.addWeight();setState(()=>_score+=5);},colors:const[Color(0xFFFFC65A),Color(0xFFEF8435)]),
   _action('Сначала',_reset,colors:const[Color(0xFFB5C9E7),Color(0xFF637FA9)]),
  ]):Row(children:[
   Expanded(child:_action('Толкнуть',(){HapticFeedback.lightImpact();_game.kickActive(0,-5.5);setState(()=>_score+=10);})),
   Expanded(child:_action('Добавить',(){HapticFeedback.selectionClick();_game.addWeight();setState(()=>_score+=5);},colors:const[Color(0xFFFFC65A),Color(0xFFEF8435)])),
   Expanded(child:_action('Сначала',_reset,colors:const[Color(0xFFB5C9E7),Color(0xFF637FA9)])),
  ]));
 @override Widget build(BuildContext context)=>Scaffold(body:Container(
  decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
   colors:[Color(0xFFEAF5FF),Color(0xFFF3EEFF)])),
  child:SafeArea(child:LayoutBuilder(builder:(context,box){
   final landscape=MediaQuery.orientationOf(context)==Orientation.landscape;
   return Column(children:[
    SizedBox(height:48,child:Padding(padding:const EdgeInsets.symmetric(horizontal:8),child:Row(children:[
     IconButton(tooltip:'Назад',padding:EdgeInsets.zero,constraints:const BoxConstraints(minWidth:42,minHeight:42),
      onPressed:()=>Navigator.maybePop(context),icon:const Icon(Icons.arrow_back_rounded,color:Color(0xFF24446D))),
     Expanded(child:FittedBox(fit:BoxFit.scaleDown,alignment:Alignment.centerLeft,
      child:Text('${widget.mode.emoji}  ${widget.mode.title}',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF173B70),fontSize:17)))),
     FittedBox(fit:BoxFit.scaleDown,child:Text('⭐ $_score',style:const TextStyle(fontWeight:FontWeight.w900,color:Color(0xFF9A6418)))),
     const SizedBox(width:7),const FittedBox(fit:BoxFit.scaleDown,child:Text('♥ ♥ ♥',style:TextStyle(color:Color(0xFFE84D70),fontWeight:FontWeight.w900))),
    ]))),
    Expanded(child:Padding(padding:const EdgeInsets.all(6),child:landscape
     ?Row(children:[Expanded(flex:6,child:_scene()),Expanded(flex:4,child:_controls(landscape:true))])
     :Column(children:[Expanded(flex:6,child:_scene()),Expanded(flex:4,child:_controls(landscape:false))]))),
   ]);
  }))));
}
class _ZnaykaPhysicsGame extends Forge2DGame{
 _ZnaykaPhysicsGame(this.mode):super(gravity:Vector2(0,10),zoom:10);
 @override void onGameResize(Vector2 size){super.onGameResize(size);if(size.x>0&&size.y>0){camera.viewfinder.zoom=math.min(size.x/16,size.y/12).toDouble();}}
 final PhysicsGameMode mode; final List<_GlossyBody> objects=[]; int _added=0;
 @override Future<void> onLoad() async{
  await super.onLoad(); await world.addAll([_GlossyBody.wall(Vector2(-8,5),Vector2(8,5)),_GlossyBody.wall(Vector2(-8,-7),Vector2(-8,5)),_GlossyBody.wall(Vector2(8,-7),Vector2(8,5))]);
  switch(mode){
   case PhysicsGameMode.scales: await world.addAll([_GlossyBody.circle(Vector2(-2,-2),const Color(0xFF55A8F5),.38),_GlossyBody.circle(Vector2(2,-2),const Color(0xFFFFB84E),.62),_GlossyBody.box(Vector2(-2,-3),const Color(0xFF4E9DE8)),_GlossyBody.box(Vector2(2,-3),const Color(0xFFFFA33D))]); break;
   case PhysicsGameMode.slingshot: await world.addAll([_GlossyBody.circle(Vector2(-3.4,-2.5),const Color(0xFF4EA9F5),.42),for(var i=0;i<3;i++) _GlossyBody.box(Vector2(2.1+(i%2)*.7,-2.4-(i~/2)*.8),const Color(0xFFFFB84E))]); break;
   case PhysicsGameMode.trampoline: await world.addAll([_GlossyBody.circle(Vector2(-2.8,-3),const Color(0xFF62B6F4),.42,bounce:1.15),_GlossyBody.platform(Vector2(-1,1),const Color(0xFFED7FB2),1.2),_GlossyBody.platform(Vector2(1.7,-1),const Color(0xFF9B80E9),1.2)]); break;
   case PhysicsGameMode.tower: for(var i=0;i<5;i++) await world.add(_GlossyBody.box(Vector2(0,-4-i*.9),i.isEven?const Color(0xFF4D9DE9):const Color(0xFFFFB24D))); break;
   case PhysicsGameMode.water: for(var i=0;i<14;i++) await world.add(_GlossyBody.circle(Vector2(-2+(i%5)*.8,-4-(i~/5)*.7),Color.lerp(const Color(0xFF43B8F4),const Color(0xFF57D9C2),i/14)!,.2,bounce:.2)); await world.addAll([_GlossyBody.wall(Vector2(-2.8,1.8),Vector2(-2.8,4)),_GlossyBody.wall(Vector2(2.8,1.8),Vector2(2.8,4))]); break;
   case PhysicsGameMode.magnets: for(var i=0;i<7;i++) await world.add(_GlossyBody.circle(Vector2(-3+i*.85,-2.5-(i%2)*.8),i.isEven?const Color(0xFF58B5F5):const Color(0xFFFF6B79),.28)); break;
  }
  objects.addAll(world.children.whereType<_GlossyBody>().where((body)=>body.draggable));
 }
 _GlossyBody? _dragged;
 void beginDrag(Offset local){if(objects.isEmpty)return;_dragged=objects.last;dragActive(local);}
 void dragActive(Offset local){final target=_dragged;if(target==null)return;final p=screenToWorld(Vector2(local.dx,local.dy));target.body.setTransform(p,target.body.angle);}
 void endDrag(){_dragged=null;}
 void kickActive(double x,double y){if(objects.isNotEmpty) objects[(_added+objects.length-1)%objects.length].body.applyLinearImpulse(Vector2(x,y));}
 void addWeight(){final x=-2+(_added%5)*.8; final item=_GlossyBody.circle(Vector2(x,-5),Color.fromARGB(255,80+(_added*27)%150,140,225),mode == PhysicsGameMode.water ? .18 : .32);world.add(item);objects.add(item);_added++;}
 @override void update(double dt){super.update(dt);if(mode==PhysicsGameMode.magnets){for(final item in objects){final d=Vector2.zero()-item.body.position;if(d.length2>.02){d.scale(.12*dt);item.body.applyLinearImpulse(d);}}}}
}
class _GlossyBody extends BodyComponent{
 _GlossyBody.circle(Vector2 p,Color c,double r,{double bounce=.65}):draggable=true,_radius=r,_color=c,super(bodyDef:BodyDef(type:BodyType.dynamic,position:p,angularDamping:.35),fixtureDefs:[FixtureDef(CircleShape()..radius=r,restitution:bounce,friction:.32,density:1)],renderBody:false);
 _GlossyBody.box(Vector2 p,Color c):draggable=true,_radius=.38,_color=c,super(bodyDef:BodyDef(type:BodyType.dynamic,position:p,angularDamping:.3),fixtureDefs:[FixtureDef(PolygonShape()..setAsBoxXY(.38,.38),restitution:.25,friction:.55,density:1.4)],renderBody:false);
 _GlossyBody.platform(Vector2 p,Color c,double bounce):draggable=false,_radius=.55,_color=c,super(bodyDef:BodyDef(type:BodyType.static,position:p),fixtureDefs:[FixtureDef(PolygonShape()..setAsBoxXY(.9,.13),restitution:bounce,friction:.3)],renderBody:false);
 _GlossyBody.wall(Vector2 a,Vector2 b):draggable=false,_radius=0,_color=const Color(0xFF42658D),super(bodyDef:BodyDef(type:BodyType.static),fixtureDefs:[FixtureDef(EdgeShape()..set(a,b),friction:.4)],renderBody:false);
 final bool draggable; final double _radius; final Color _color;
 @override void render(Canvas canvas){if(_radius<=0)return;final rect=Rect.fromCircle(center:Offset.zero,radius:_radius);
  canvas.drawCircle(Offset(.05,.08),_radius,Paint()..color=const Color(0x550A1B31)..maskFilter=const MaskFilter.blur(BlurStyle.normal,.08));
  canvas.drawCircle(Offset.zero,_radius,Paint()..shader=RadialGradient(center:const Alignment(-.38,-.42),colors:[Colors.white,_color,Color.lerp(_color,Colors.black,.3)!],stops:const[0,.38,1]).createShader(rect));
  canvas.drawCircle(Offset(-_radius*.28,-_radius*.32),_radius*.17,Paint()..color=Colors.white.withOpacity(.72));
 }
}


class PhysicsArcadeMenuScreen extends StatelessWidget {
 const PhysicsArcadeMenuScreen({super.key,this.preschoolMode=false}); final bool preschoolMode;
 @override Widget build(BuildContext context)=>Scaffold(
  appBar:AppBar(title:const Text('Физические 3D-игры',style:TextStyle(fontWeight:FontWeight.w900))),
  body:Container(decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFFEAF5FF),Color(0xFFF3EEFF)])),
   child:SafeArea(child:LayoutBuilder(builder:(context,box){
    final wide=box.maxWidth>box.maxHeight; final count=wide?3:2;
    return Padding(padding:const EdgeInsets.all(10),child:Column(children:[
     const Text('Выбери эксперимент',style:TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
     const SizedBox(height:8),
     Expanded(child:GridView.builder(physics:const NeverScrollableScrollPhysics(),itemCount:PhysicsGameMode.values.length,
      gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:count,crossAxisSpacing:8,mainAxisSpacing:8,
       childAspectRatio:wide?2.1:1.45),
      itemBuilder:(context,index){final mode=PhysicsGameMode.values[index];
       return Material(color:Colors.white,borderRadius:BorderRadius.circular(18),child:InkWell(borderRadius:BorderRadius.circular(18),
        onTap:(){if(preschoolMode)VoiceManager.instance.speak(mode.hint,character:VoiceCharacter.owl);
         Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>PhysicsArcadeScreen(mode:mode,preschoolMode:preschoolMode)));},
        child:Padding(padding:const EdgeInsets.all(8),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
         FittedBox(fit:BoxFit.scaleDown,child:Text(mode.emoji,style:const TextStyle(fontSize:34))),
         FittedBox(fit:BoxFit.scaleDown,child:Text(mode.title,textAlign:TextAlign.center,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:Color(0xFF24446D)))),
         FittedBox(fit:BoxFit.scaleDown,child:Text(mode.hint,textAlign:TextAlign.center,style:const TextStyle(fontSize:10,color:Color(0xFF60758F)))),
        ]))));
      })),
    ]));
   }))));
}
