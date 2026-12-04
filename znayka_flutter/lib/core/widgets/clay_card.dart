import 'package:flutter/material.dart';

/// Shared tactile card: layered highlights, soft depth and finite entrance motion.
class ClayCard extends StatefulWidget {
 const ClayCard({
  super.key, required this.child, this.color=Colors.white,
  this.padding=const EdgeInsets.all(16), this.onTap,
  this.radius=26, this.depth=9, this.animate=true,
 });
 final Widget child;
 final Color color;
 final EdgeInsets padding;
 final VoidCallback? onTap;
 final double radius, depth;
 final bool animate;
 @override State<ClayCard> createState()=>_ClayCardState();
}

class _ClayCardState extends State<ClayCard> {
 bool _pressed=false;
 @override Widget build(BuildContext context) {
  final hi=Color.lerp(widget.color,Colors.white,.38)!;
  final mid=Color.lerp(widget.color,Colors.white,.08)!;
  final ledge=Color.lerp(widget.color,Colors.black,.19)!;
  final content=AnimatedScale(
   scale:(_pressed && widget.onTap != null) ? .965 : 1,
   duration:const Duration(milliseconds:150), curve:Curves.easeOutBack,
   child:AnimatedContainer(
    duration:const Duration(milliseconds:180),
    decoration:BoxDecoration(borderRadius:BorderRadius.circular(widget.radius),boxShadow:[
     BoxShadow(color:ledge.withOpacity((_pressed ? .10 : .25)),blurRadius:_pressed?6:widget.depth*2,offset:Offset(0,_pressed?2:widget.depth)),
     BoxShadow(color:Colors.white.withOpacity(.94),blurRadius:7,offset:const Offset(0,-2)),
     BoxShadow(color:widget.color.withOpacity(.12),blurRadius:2,spreadRadius:1),
    ]),
    child:ClipRRect(
     borderRadius:BorderRadius.circular(widget.radius),
     child:Material(color:Colors.transparent,child:InkWell(
      onTap:widget.onTap,
      onHighlightChanged:(v){if(mounted&&_pressed!=v)setState(()=>_pressed=v);},
      child:Stack(children:[
       Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(
        gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[hi,mid,widget.color,ledge],stops:const[0,.22,.78,1]),
        border:Border.all(color:Colors.white.withOpacity(.96),width:1.6),borderRadius:BorderRadius.circular(widget.radius),
       ))),
       Positioned(left:12,right:12,top:0,height:15,child:DecoratedBox(decoration:BoxDecoration(
        gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[Colors.white.withOpacity(.60),Colors.white.withOpacity(0)]),
        borderRadius:const BorderRadius.vertical(bottom:Radius.circular(20)),
       ))),
       Padding(padding:widget.padding.copyWith(bottom:widget.padding.bottom+widget.depth*.45),child:widget.child),
       Positioned(left:0,right:0,bottom:0,height:5,child:DecoratedBox(decoration:BoxDecoration(
        gradient:LinearGradient(begin:Alignment.topCenter,end:Alignment.bottomCenter,colors:[ledge.withOpacity(.45),ledge]),
       ))),
      ]),
     )),
    ),
   ),
  );
  if(!widget.animate)return content;
  return TweenAnimationBuilder<double>(
   tween:Tween(begin:.94,end:1),duration:const Duration(milliseconds:420),curve:Curves.easeOutBack,
   builder:(context,value,child)=>Transform.scale(scale:value,child:child),child:content,
  );
 }
}
