import 'package:flutter/material.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import '../../core/app_assets.dart';

class ZnaykaModelCatalogScreen extends StatefulWidget {
  const ZnaykaModelCatalogScreen({super.key});
  @override State<ZnaykaModelCatalogScreen> createState() => _ZnaykaModelCatalogScreenState();
}
class _ZnaykaModelCatalogScreenState extends State<ZnaykaModelCatalogScreen> {
  static const _models = <(String,String,String)>[
    ('Герой Знайки','Робот-компаньон','heroes.glb'),('Сундук наград','Сокровища и достижения','chest.glb'),
    ('Химическая колба','Лабораторные опыты','flask.glb'),('Атом','Строение атома','atom.glb'),
    ('Планета','Земля и гравитация','planet.glb'),('Фигуры','Куб, пирамида и формы','shapes.glb'),
    ('ДНК','Двойная спираль','dna.glb'),('Замок','История и крепости','castle.glb'),
    ('Книга','Русский и татарский языки','book.glb'),('Ноутбук','Информатика','laptop.glb'),
    ('Кубок','Олимпиады и награды','trophy.glb'),
  ];
  late Flutter3DController _controller;
  int _selected=0; bool _loaded=false;
  @override void initState(){super.initState();_controller=Flutter3DController();}
  void _select(int i){setState((){_selected=i;_loaded=false;_controller=Flutter3DController();});}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Коллекция 3D-моделей',style:TextStyle(fontWeight:FontWeight.w900))),
    body:Container(decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFFEAF5FF),Color(0xFFF5F0FF)])),
      child:SafeArea(child:Column(children:[
        Expanded(flex:6,child:Padding(padding:const EdgeInsets.all(14),child:ClipRRect(borderRadius:BorderRadius.circular(26),
          child:Container(decoration:const BoxDecoration(gradient:RadialGradient(colors:[Color(0xFF315F9A),Color(0xFF142B55),Color(0xFF09172F)])),
            child:Flutter3DViewer(key:ValueKey(_models[_selected].$3),controller:_controller,
              src:AppAssets.modelRoot+_models[_selected].$3,activeGestureInterceptor:true,enableTouch:true,
              progressBarColor:Colors.amber,onLoad:(_){if(mounted)setState(()=>_loaded=true);},
              onError:(e){debugPrint('3D model load error: $e');}))))),
        Padding(padding:const EdgeInsets.symmetric(horizontal:18),child:Column(children:[
          Text(_models[_selected].$1,style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
          Text(_models[_selected].$2,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF61758D))),
          const SizedBox(height:8),Row(mainAxisAlignment:MainAxisAlignment.center,children:[
            FilledButton.tonalIcon(onPressed:_loaded?()=>_controller.startRotation(rotationSpeed:18):null,icon:const Icon(Icons.rotate_right_rounded),label:const Text('Автовращение')),
            const SizedBox(width:8),OutlinedButton.icon(onPressed:_loaded?()=>_controller.stopRotation():null,icon:const Icon(Icons.pause_rounded),label:const Text('Стоп')),
          ]),
        ])),
        Expanded(flex:3,child:GridView.builder(padding:const EdgeInsets.all(14),
          gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:3,mainAxisSpacing:8,crossAxisSpacing:8,childAspectRatio:2.4),
          itemCount:_models.length,itemBuilder:(context,i)=>ChoiceChip(label:Text(_models[i].$1,maxLines:1,overflow:TextOverflow.ellipsis),
            selected:_selected==i,onSelected:(_)=>_select(i)))),
      ]))),
  );
}
