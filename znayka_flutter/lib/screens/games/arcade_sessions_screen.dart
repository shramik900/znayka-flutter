import 'dart:async' as async;
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:confetti/confetti.dart';
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:lottie/lottie.dart';

enum ArcadeKind { numbers, words, elements, timeline }

class ArcadeSessionsScreen extends StatelessWidget {
  const ArcadeSessionsScreen({super.key});
  static const games = <(ArcadeKind,String,String,IconData,Color)>[
    (ArcadeKind.numbers,'Алгебраический реактор','Решай примеры и запускай энергетические сферы',Icons.functions_rounded,Color(0xFF397CEB)),
    (ArcadeKind.words,'Словесный конструктор','Подбирай точные значения и собирай слова',Icons.auto_stories_rounded,Color(0xFF9B62DF)),
    (ArcadeKind.elements,'Химическая лаборатория','Соединяй элементы с правильными символами',Icons.science_rounded,Color(0xFF24A98C)),
    (ArcadeKind.timeline,'Машина времени','Восстанавливай порядок исторических событий',Icons.hourglass_bottom_rounded,Color(0xFFE58B35)),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFEAF4FF),
    appBar: AppBar(title: const Text('Игровые приключения',style: TextStyle(fontWeight: FontWeight.w900)),
      backgroundColor: const Color(0xFFF8FCFF),foregroundColor: const Color(0xFF173B70)),
    body: ListView(padding: const EdgeInsets.all(16),children: [
      Container(padding: const EdgeInsets.all(18),decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const RadialGradient(center: Alignment(-.7,-.8),radius: 1.4,colors:[Colors.white,Color(0xFFD7EAFF),Color(0xFFB9D8FF)]),
        border: Border.all(color: Colors.white,width: 2),
        boxShadow: const [BoxShadow(color: Color(0x333A75B7),blurRadius: 22,offset: Offset(0,9))]),
        child: Row(children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
            Text('МИР МИНИ-ИГР',style: TextStyle(fontSize:10,letterSpacing:1.4,color:Color(0xFF5277A3),fontWeight:FontWeight.w900)),
            SizedBox(height:7),Text('Стань героем\nсвоего приключения!',style:TextStyle(fontSize:22,height:1.08,color:Color(0xFF173B70),fontWeight:FontWeight.w900)),
            SizedBox(height:7),Text('7 минут • комбо • награды',style:TextStyle(fontSize:12,color:Color(0xFF58769D),fontWeight:FontWeight.w700)),
          ])),
          SizedBox(width:92,height:92,child:GameWidget(game:_MascotFlameGame())),
        ]),
      ),
      const SizedBox(height:18),
      const Text('ВЫБЕРИ МИССИЮ',style:TextStyle(fontSize:13,letterSpacing:1.2,fontWeight:FontWeight.w900,color:Color(0xFF58769D))),
      const SizedBox(height:10),
      for(final g in games) _GameCard(title:g.$2,subtitle:g.$3,icon:g.$4,color:g.$5,
        onTap:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>ArcadeSessionScreen(kind:g.$1,title:g.$2,accent:g.$5)))),
      const SizedBox(height:8),
      const Text('Каждая миссия длится 7 минут. Задания перемешиваются и не повторяются в одной сессии.',
        textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF647C9A),fontSize:12,fontWeight:FontWeight.w600)),
    ]),
  );
}

class _MascotFlameGame extends FlameGame {
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final paint=Paint()..shader=const RadialGradient(colors:[Colors.white,Color(0xFF65B5FF),Color(0xFF2768D5)]).createShader(const Rect.fromCircle(center:Offset(42,44),radius:26));
    add(CircleComponent(radius:26,position:Vector2(42,44),anchor:Anchor.center,paint:paint));
    for(final x in [31.0,53.0]) {
      add(CircleComponent(radius:8,position:Vector2(x,36),anchor:Anchor.center,paint:Paint()..color=Colors.white));
      add(CircleComponent(radius:3.5,position:Vector2(x,36),anchor:Anchor.center,paint:Paint()..color=const Color(0xFF173B70)));
    }
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.title,required this.subtitle,required this.icon,required this.color,required this.onTap});
  final String title,subtitle; final IconData icon; final Color color; final VoidCallback onTap;
  @override
  Widget build(BuildContext context)=>Padding(padding:const EdgeInsets.only(bottom:12),child:Material(
    color:Colors.transparent,child:InkWell(borderRadius:BorderRadius.circular(23),onTap:onTap,child:Ink(
      padding:const EdgeInsets.all(15),decoration:BoxDecoration(borderRadius:BorderRadius.circular(23),
        gradient:RadialGradient(center:const Alignment(-.7,-.8),radius:1.6,colors:[Color.lerp(color,Colors.white,.46)!,color,Color.lerp(color,Colors.black,.12)!]),
        border:Border.all(color:Colors.white,width:1.8),boxShadow:[BoxShadow(color:color.withOpacity(.25),blurRadius:15,offset:const Offset(0,6))]),
      child:Row(children:[
        Container(width:58,height:58,decoration:BoxDecoration(color:Colors.white.withOpacity(.23),borderRadius:BorderRadius.circular(19),border:Border.all(color:Colors.white70,width:1.5)),child:Icon(icon,size:31,color:Colors.white)),
        const SizedBox(width:13),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Text(title,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16)),
          const SizedBox(height:3),Text(subtitle,style:const TextStyle(color:Color(0xFFF3F8FF),fontWeight:FontWeight.w600,fontSize:11)),
          const SizedBox(height:6),const Text('7 МИНУТ • НОВЫЕ ЗАДАНИЯ',style:TextStyle(color:Colors.white70,fontWeight:FontWeight.w900,fontSize:9,letterSpacing:.7)),
        ])),const Icon(Icons.play_circle_fill_rounded,color:Colors.white,size:32),
      ]),
    )),
  )).animate().fadeIn(duration:260.ms).scale(begin:const Offset(.97,.97),curve:Curves.elasticOut);
}

class _Task {
  const _Task(this.question,this.answers,this.correct,this.hint,this.key);
  final String question; final List<String> answers; final int correct; final String hint,key;
}

class ArcadeSessionScreen extends StatefulWidget {
  const ArcadeSessionScreen({super.key,required this.kind,required this.title,required this.accent});
  final ArcadeKind kind; final String title; final Color accent;
  @override State<ArcadeSessionScreen> createState()=>_ArcadeSessionScreenState();
}

class _ArcadeSessionScreenState extends State<ArcadeSessionScreen> {
  static const durationSeconds=420;
  final _rng=math.Random(); final _tts=FlutterTts(); final _audio=AudioPlayer();
  late final ConfettiController _confetti;
  late final List<_Task> _tasks;
  async.Timer? _timer; int _seconds=durationSeconds,_index=0,_score=0,_combo=0,_best=0;
  bool _finished=false; bool? _lastCorrect;
  String _feedback='Выбери правильный ответ и собирай серию побед!';
  _Task get task=>_tasks[_index%_tasks.length];

  @override void initState(){
    super.initState(); _confetti=ConfettiController(duration:const Duration(seconds:2));
    _tasks=_makeTasks(widget.kind)..shuffle(_rng);
    _tts.setLanguage('ru-RU'); _tts.setSpeechRate(.48);
    _timer=async.Timer.periodic(const Duration(seconds:1),(_){
      if(!mounted||_finished)return;
      if(_seconds<=1){setState(()=>_seconds=0);_finish();}else{setState(()=>_seconds--);}
    });
  }

  List<_Task> _makeTasks(ArcadeKind kind){
    final result=<_Task>[]; final seen=<String>{};
    void add(String q,List<String> a,int c,String h,String key){if(seen.add(key))result.add(_Task(q,a,c,h,key));}
    switch(kind){
      case ArcadeKind.numbers:
        for(var a=2;a<=13;a++) for(var b=3;b<=12;b++){
          final sum=a+b; final options=<int>{sum,sum+2,(sum-1).clamp(1,99).toInt(),sum+4}.toList()..shuffle(_rng);
          add('Сколько будет $a + $b?',options.map((v)=>'$v').toList(),options.indexOf(sum),'Сложи сначала десятки, затем единицы.','$a+$b');
        } break;
      case ArcadeKind.words:
        const pairs=< (String,String) >[
          ('смелый','храбрый'),('огромный','гигантский'),('радостный','весёлый'),('быстрый','скорый'),
          ('красивый','прекрасный'),('верный','преданный'),('тихий','безмолвный'),('мудрый','разумный'),
          ('крепкий','прочный'),('путь','дорога'),('враг','противник'),('бережный','аккуратный'),
          ('искренний','честный'),('прохладный','свежий'),('ласковый','нежный'),('трудный','сложный'),
        ];
        const distractors=['смешной','далёкий','сладкий','узкий','громкий','ранний','мягкий','яркий'];
        for(var i=0;i<pairs.length;i++){final p=pairs[i];final a=<String>[p.$2,distractors[i%8],distractors[(i+3)%8],distractors[(i+5)%8]]..shuffle(_rng);
          add('Найди синоним слова «${p.$1}»',a,a.indexOf(p.$2),'Синонимы — слова, близкие по значению.','word:$i');} break;
      case ArcadeKind.elements:
        const e=< (String,String) >[('Водород','H'),('Кислород','O'),('Углерод','C'),('Азот','N'),('Натрий','Na'),('Кальций','Ca'),('Железо','Fe'),('Медь','Cu'),('Сера','S'),('Хлор','Cl'),('Калий','K'),('Магний','Mg'),('Алюминий','Al'),('Серебро','Ag'),('Золото','Au'),('Фосфор','P')];
        const symbols=['H','O','C','N','Na','Ca','Fe','Cu','S','Cl','K','Mg','Al','Ag','Au','P'];
        for(var i=0;i<e.length;i++){final p=e[i];final a=<String>[p.$2,symbols[(i+3)%16],symbols[(i+7)%16],symbols[(i+11)%16]]..shuffle(_rng);
          add('Выбери символ элемента «${p.$1}»',a,a.indexOf(p.$2),'Химический символ — краткая запись элемента.','element:$i');} break;
      case ArcadeKind.timeline:
        const events=< (String,int) >[('Основание Казани',1005),('Куликовская битва',1380),('Открытие Америки Колумбом',1492),('Первый полёт человека в космос',1961),('Отмена крепостного права в России',1861),('Начало Великой Отечественной войны',1941),('Первый печатный станок Гутенберга',1450),('Крещение Руси',988),('Полёт братьев Райт',1903),('Начало Французской революции',1789),('Основание Санкт-Петербурга',1703),('Первый спутник Земли',1957)];
        for(var i=0;i<events.length;i++){final a=events[i],b=events[(i+5)%events.length];final early=a.$2<b.$2?a:b,late=a.$2<b.$2?b:a;final opts=<String>[early.$1,late.$1]..shuffle(_rng);
          add('Что произошло раньше?',opts,opts.indexOf(early.$1),'Сравни годы: ${early.$2} и ${late.$2}.','timeline:${a.$1}:${b.$1}');} break;
    }
    return result;
  }

  void _finish(){_timer?.cancel();if(!_finished){setState(()=>_finished=true);_tts.speak('Время вышло! Ты набрал $_score очков.');}}
  Future<void> _answer(int selected) async {
    if(_finished||_lastCorrect!=null)return;
    final ok=selected==task.correct;
    setState((){
      _lastCorrect=ok;
      if(ok){_combo++;if(_combo>_best)_best=_combo;final earned=10+(_combo<10?_combo:10)*2;_score+=earned;_feedback='Верно! +$earned очков';}
      else{_combo=0;_feedback='Подсказка: ${task.hint}';}
    });
    if(ok){_confetti.play();await _tts.speak('Верно! Отличная работа!');try{await _audio.play(AssetSource('sounds/correct.mp3'));}catch(_){}}
    else{await _tts.speak('Попробуй ещё раз. ${task.hint}');}
    await Future<void>.delayed(const Duration(milliseconds:650));
    if(!mounted||_finished)return;setState((){_index++;_lastCorrect=null;_feedback='Продолжай! Следующее задание уже готово.';});
  }

  @override void dispose(){_timer?.cancel();_confetti.dispose();_tts.stop();_audio.dispose();super.dispose();}
  String get timeLabel=>'${(_seconds~/60).toString().padLeft(2,'0')}:${(_seconds%60).toString().padLeft(2,'0')}';

  @override Widget build(BuildContext context)=>Scaffold(
    backgroundColor:const Color(0xFFEAF4FF),
    appBar:AppBar(backgroundColor:const Color(0xFFF8FCFF),foregroundColor:const Color(0xFF173B70),
      title:Text(widget.title,maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontWeight:FontWeight.w900,fontSize:18))),
    body:Stack(children:[
      Positioned.fill(child:DecoratedBox(decoration:BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,
        colors:[Color.lerp(widget.accent,Colors.white,.88)!,const Color(0xFFF8FCFF),const Color(0xFFE7F0FF)])))),
      SafeArea(child:LayoutBuilder(builder:(context,c){
        final compact=c.maxHeight<650;
        return SingleChildScrollView(padding:EdgeInsets.fromLTRB(16,compact?8:14,16,20),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          Row(children:[_Pill(icon:Icons.timer_rounded,label:timeLabel,color:_seconds<60?Colors.red:widget.accent),const SizedBox(width:8),
            _Pill(icon:Icons.star_rounded,label:'$_score',color:const Color(0xFFE6A128)),const SizedBox(width:8),
            _Pill(icon:Icons.local_fire_department_rounded,label:'x$_combo',color:const Color(0xFFE56B35))]),
          const SizedBox(height:13),
          ClipRRect(borderRadius:BorderRadius.circular(12),child:LinearProgressIndicator(value:1-_seconds/durationSeconds,minHeight:8,
            backgroundColor:Colors.white.withOpacity(.8),valueColor:AlwaysStoppedAnimation(widget.accent))),
          const SizedBox(height:14),_ModelStage(accent:widget.accent,height:compact?108:142),
          const SizedBox(height:14),
          if(_finished)_Result(score:_score,best:_best,onAgain:()=>Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
            builder:(_)=>ArcadeSessionScreen(kind:widget.kind,title:widget.title,accent:widget.accent))))
          else ...[
            Text(task.question,textAlign:TextAlign.center,style:TextStyle(fontSize:compact?20:23,height:1.12,fontWeight:FontWeight.w900,color:const Color(0xFF173B70))),
            const SizedBox(height:12),
            for(var i=0;i<task.answers.length;i++) Padding(padding:const EdgeInsets.only(bottom:9),child:_Answer(
              text:task.answers[i],index:i,enabled:_lastCorrect==null,correct:_lastCorrect==true&&i==task.correct,
              accent:widget.accent,onTap:()=>_answer(i))),
            const SizedBox(height:4),AnimatedSwitcher(duration:const Duration(milliseconds:180),
              child:Text(_feedback,key:ValueKey(_feedback),textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFF55718F),fontSize:12,fontWeight:FontWeight.w700))),
          ],
        ]));
      })),
      Align(alignment:Alignment.topCenter,child:ConfettiWidget(confettiController:_confetti,
        blastDirectionality:BlastDirectionality.explosive,shouldLoop:false,numberOfParticles:18,maxBlastForce:22,minBlastForce:8,gravity:.22)),
    ]),
  );
}

class _ModelStage extends StatelessWidget {
  const _ModelStage({required this.accent,required this.height});final Color accent;final double height;
  Future<bool> _exists()async{try{await rootBundle.load('assets/models/mascot.glb');return true;}catch(_){return false;}}
  @override Widget build(BuildContext context)=>FutureBuilder<bool>(future:_exists(),builder:(context,s){
    return Container(height:height,decoration:BoxDecoration(borderRadius:BorderRadius.circular(25),
      gradient:RadialGradient(center:const Alignment(-.5,-.8),radius:1.5,colors:[Colors.white,Color.lerp(accent,Colors.white,.72)!,Color.lerp(accent,Colors.white,.45)!]),
      border:Border.all(color:Colors.white,width:2),boxShadow:[BoxShadow(color:accent.withOpacity(.18),blurRadius:18,offset:const Offset(0,7))]),
      child:s.data==true?ClipRRect(borderRadius:BorderRadius.circular(23),child:Flutter3DViewer(src:'assets/models/mascot.glb',
        activeGestureInterceptor:true,onError:(error)=>debugPrint('3D model: $error')))
      :Stack(alignment:Alignment.center,children:[
        Positioned(right:15,top:10,child:Icon(Icons.auto_awesome,color:accent.withOpacity(.35),size:22)),
        Image.asset('assets/images/icon_14.png',width:height*.76,height:height*.76,fit:BoxFit.contain,
          errorBuilder:(_,__,___)=>Icon(Icons.smart_toy_rounded,size:65,color:accent)),
        Positioned(bottom:6,child:Text('3D-ПЕРСОНАЖ ГОТОВИТСЯ К МИССИИ',
          style:TextStyle(fontSize:8,letterSpacing:.8,color:accent,fontWeight:FontWeight.w900))),
      ]),
    ).animate().scale(begin:const Offset(.94,.94),curve:Curves.elasticOut,duration:650.ms);
  });
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon,required this.label,required this.color});final IconData icon;final String label;final Color color;
  @override Widget build(BuildContext context)=>Expanded(child:Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:10),
    decoration:BoxDecoration(color:Colors.white.withOpacity(.88),borderRadius:BorderRadius.circular(16),border:Border.all(color:Colors.white,width:1.5),
      boxShadow:const[BoxShadow(color:Color(0x18345A82),blurRadius:9,offset:Offset(0,4))]),
    child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,size:17,color:color),const SizedBox(width:4),
      Flexible(child:Text(label,overflow:TextOverflow.ellipsis,style:TextStyle(fontWeight:FontWeight.w900,color:color,fontSize:14)))])));
}

class _Answer extends StatelessWidget {
  const _Answer({required this.text,required this.index,required this.enabled,required this.correct,required this.accent,required this.onTap});
  final String text;final int index;final bool enabled,correct;final Color accent;final VoidCallback onTap;
  @override Widget build(BuildContext context){
    final color=correct?const Color(0xFF2AA875):accent;
    return AnimatedScale(scale:correct?1.025:1,duration:const Duration(milliseconds:180),curve:Curves.elasticOut,
      child:Material(color:Colors.transparent,child:InkWell(onTap:enabled?onTap:null,borderRadius:BorderRadius.circular(19),
        child:Ink(padding:const EdgeInsets.symmetric(horizontal:15,vertical:13),decoration:BoxDecoration(borderRadius:BorderRadius.circular(19),
          gradient:RadialGradient(center:const Alignment(-.7,-.8),radius:1.7,colors:[Color.lerp(color,Colors.white,.72)!,Colors.white,Color.lerp(color,Colors.white,.90)!]),
          border:Border.all(color:correct?color:Colors.white,width:2),boxShadow:[BoxShadow(color:color.withOpacity(.15),blurRadius:12,offset:const Offset(0,5))]),
          child:Row(children:[Container(width:29,height:29,alignment:Alignment.center,decoration:BoxDecoration(shape:BoxShape.circle,
            gradient:LinearGradient(colors:[color,Color.lerp(color,Colors.black,.16)!])),
            child:Text(String.fromCharCode(65+index),style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900))),
            const SizedBox(width:11),Expanded(child:Text(text,style:const TextStyle(fontSize:15,fontWeight:FontWeight.w800,color:Color(0xFF173B70)))),
            if(correct)const Icon(Icons.check_circle_rounded,color:Color(0xFF2AA875))])))));
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.score,required this.best,required this.onAgain});final int score,best;final VoidCallback onAgain;
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(25),
    gradient:const RadialGradient(colors:[Colors.white,Color(0xFFDCEEFF),Color(0xFFC5E0FF)]),border:Border.all(color:Colors.white,width:2),
    boxShadow:const[BoxShadow(color:Color(0x22345A82),blurRadius:16,offset:Offset(0,7))]),
    child:Column(children:[
      FutureBuilder<bool>(future:rootBundle.load('assets/animations/celebration.json').then((_)=>true).catchError((_)=>false),
        builder:(context,s)=>s.data==true?SizedBox(height:90,child:Lottie.asset('assets/animations/celebration.json',repeat:false))
          :const Icon(Icons.emoji_events_rounded,size:75,color:Color(0xFFFFB32D))),
      const Text('Миссия завершена!',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:Color(0xFF173B70))),
      const SizedBox(height:8),Text('Очки: $score • Лучшее комбо: x$best',style:const TextStyle(fontWeight:FontWeight.w800,color:Color(0xFF52739A))),
      const SizedBox(height:16),FilledButton.icon(onPressed:onAgain,icon:const Icon(Icons.replay_rounded),label:const Text('Новая сессия')),
    ]));
}
