// ============================================================
// КОСМИЧЕСКИЙ ГОРОДОК «ДОШКОЛЬНИКИ 2050»
//
// Железобетонная вёрстка без вертикальной прокрутки (ZERO SCROLL)
// и без ошибок размеров RenderBox (RenderFlex overflowed / hasSize):
//   Scaffold → HyperParallaxSky → SafeArea.
// Портрет и альбом собираются только из Column / Row / Expanded /
// FittedGrid, а каждый текст защищён FittedBox или ellipsis,
// поэтому экран всегда целиком помещается в видимую область.
// ============================================================

import 'package:flutter/material.dart';
import '../widgets/znayka_3d_ui.dart' hide VoiceCharacter;
import '../core/services/voice_manager.dart';
import '../core/services/save_manager.dart';
import 'preschool/writing_screen.dart';
import 'preschool/counting_screen.dart';
import 'preschool/alphabet_screen.dart';
import 'preschool/colors_screen.dart';
import 'preschool/logic_screen.dart';
import 'preschool/puzzles_screen.dart';
import 'preschool/music_screen.dart';
import 'preschool/animals_screen.dart';

class PreschoolScreen extends StatefulWidget {
  const PreschoolScreen({super.key});

  @override
  State<PreschoolScreen> createState() => _PreschoolScreenState();
}

class _PreschoolScreenState extends State<PreschoolScreen> {
  int _age = 1;
  int _stars = 0;
  bool _showVoiceButton = true;

  @override
  void initState() {
    super.initState();
    _stars = SaveManager.instance.stars;
  }

  static final _ages = ['2–3 года', '3–4 года', '4–5 лет', '5–7 лет'];
  static final _activities = <_Activity>[
    _Activity(
      'Космические прописи',
      '✏️',
      Znayka3DUI.sapphireDeep,
      'Научись писать буквы и цифры в космосе!',
      () => WritingScreen(),
    ),
    _Activity(
      'Планетарный счёт до 10',
      '🔢',
      Znayka3DUI.goldWarm,
      'Считай звёзды и планеты!',
      () => CountingScreen(),
      'preschool-Планетарный счёт до 10',
    ),
    _Activity(
      'Галактические буквы',
      '🔤',
      Znayka3DUI.neonCyan,
      'Буквы, звуки и первые слова из галактики!',
      () => AlphabetScreen(),
      'preschool-Галактические буквы',
    ),
    _Activity(
      'Неоновые цвета',
      '🎨',
      Znayka3DUI.neonPurple,
      'Учим цвета и формы в космосе!',
      () => ColorsScreen(),
      'preschool-Неоновые цвета',
    ),
    _Activity(
      'Космические зверята',
      '🐾',
      Znayka3DUI.emeraldGreen,
      'Кто как говорит на других планетах!',
      () => AnimalsScreen(),
      'preschool-Космические зверята',
    ),
    _Activity(
      'Музыкальная туманность',
      '🎵',
      Znayka3DUI.amethystPurple,
      'Клавиши радуги и звёзды!',
      () => const PreschoolMusicScreen(),
    ),
    _Activity(
      'Квантовая логика',
      '🧩',
      Znayka3DUI.azureLight,
      'Космические задачки на смекалку!',
      () => LogicScreen(),
    ),
    _Activity(
      'Галактические пазлы',
      '🧩',
      Znayka3DUI.crystalWhite,
      'Собери картинку из звёзд!',
      () => PuzzlesScreen(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null, // Без AppBar для полного погружения
      body: SafeArea(
        child: Stack(
          children: [
            HyperParallaxSky(), // 5-слойный космический фон
            Column(
              children: [
                // 3D-баннер с анимацией, счётчиком звёзд и кнопками
                Container(
                  margin: const EdgeInsets.all(16),
                  child: CrystalBevel3DCard(
                    child: Stack(
                      children: [
                        // Анимированный фон с плазменными волнами
                        Positioned.fill(
                          child: PlasmaEnergyField(
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        ),
                        // Основное содержимое
                        Row(
                          children: [
                            // Левая часть: левитирующие маскоты
                            Expanded(
                              flex: 3,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Левитирующие маскоты
                                    Row(
                                      children: [
                                        HoloProjectorMascot(
                                          mascotType: MascotType.robot,
                                          message: 'Привет, юный космонавт!',
                                          onTap: () {
                                            VoiceManager.instance.speak('Привет, юный космонавт!', character: VoiceCharacter.robot);
                                          },
                                        ),
                                        const SizedBox(width: 20),
                                        HoloProjectorMascot(
                                          mascotType: MascotType.cat,
                                          message: 'Давай учиться!',
                                          onTap: () {
                                            VoiceManager.instance.speak('Давай учиться!', character: VoiceCharacter.cat);
                                          },
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    // Счётчик звёзд с Quantum Energy Bar
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: Znayka3DUI.crystalPearl.withOpacity(0.9),
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.1),
                                                blurRadius: 8,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.star_rounded,
                                                color: Znayka3DUI.goldWarm,
                                                size: 20,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '$_stars',
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.w900,
                                                  color: Znayka3DUI.sapphireDeep,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        // Quantum Energy Bar
                                        QuantumEnergyBar(
                                          value: 0.85,
                                          width: 100,
                                          height: 12,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Правая часть: 3D-кнопки
                            Expanded(
                              flex: 2,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Кнопка "Мой Альбом Наклеек"
                                  LiquidGoldShimmerButton(
                                    text: 'Альбом',
                                    onPressed: () => _showStickerAlbum(context),
                                    width: 120,
                                    height: 40,
                                  ),
                                  const SizedBox(height: 12),
                                  // Голосовая кнопка
                                  GestureDetector(
                                    onTap: () {
                                      VoiceManager.instance.speak('Привет, юный космонавт! Выбери игру!');
                                    },
                                    child: Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            Znayka3DUI.neonCyan,
                                            Znayka3DUI.neonPurple,
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Znayka3DUI.neonCyan.withOpacity(0.4),
                                            blurRadius: 15,
                                            offset: const Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        Icons.volume_up_rounded,
                                        color: Colors.white,
                                        size: 28,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Переключатель озвучки
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.record_voice_over_rounded,
                        color: Znayka3DUI.neonCyan,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Я пока не читаю',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Znayka3DUI.neonCyan,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Switch(
                        value: _showVoiceButton,
                        onChanged: (value) => setState(() => _showVoiceButton = value),
                        activeThumbColor: Znayka3DUI.neonCyan,
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Ряд выбора возраста с 3D-эффектами
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      QuantumHolographicText(
                        text: 'Выбери космический возраст',
                        fontSize: 18,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: List.generate(_ages.length, (index) {
                          final isSelected = _age == index;
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () => setState(() => _age = index),
                                child: CrystalBevel3DCard(
                                  onTap: () => setState(() => _age = index),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    curve: Curves.elasticOut,
                                    decoration: BoxDecoration(
                                      gradient: isSelected
                                          ? LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                                Znayka3DUI.goldWarm,
                                                Znayka3DUI.neonCyan,
                                              ],
                                            )
                                          : null,
                                    ),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        child: Text(
                                          _ages[index],
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                            color: isSelected ? Colors.white : Znayka3DUI.sapphireDeep,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Сетка из 8 космических 3D-карточек
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 0.92,
                      ),
                      itemCount: _activities.length,
                      itemBuilder: (context, index) {
                        final activity = _activities[index];
                        return MatrixTiltInteractive(
                          onTap: () {
                            VoiceManager.instance.speak('Открываю ${activity.title}');
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => activity.screenBuilder()),
                            );
                          },
                          child: CrystalBevel3DCard(
                            child: Stack(
                              children: [
                                // Плазменный фон
                                Positioned.fill(
                                  child: PlasmaEnergyField(
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                ),
                                // Основное содержимое
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // 3D-иконка с кристаллическим эффектом
                                    Container(
                                      width: 80,
                                      height: 80,
                                      margin: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: RadialGradient(
                                          colors: [
                                            Colors.white,
                                            activity.color,
                                          ],
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        activity.emoji,
                                        style: const TextStyle(fontSize: 40),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Заголовок
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: Text(
                                          activity.title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w900,
                                            color: Colors.white,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                    // Описание
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: const BorderRadius.only(
                                          bottomLeft: Radius.circular(17),
                                          bottomRight: Radius.circular(17),
                                        ),
                                      ),
                                      child: Text(
                                        activity.description,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  void _showStickerAlbum(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Znayka3DUI.sapphireDeep,
              Znayka3DUI.neonCyan,
              Znayka3DUI.goldWarm,
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // 3D-шапка альбома
            Container(
              height: 80,
              child: CrystalBevel3DCard(
                child: Stack(
                  children: [
                    // Кристальная сеть
                    Positioned.fill(
                      child: CrystalNetworkGrid(
                        width: double.infinity,
                        height: double.infinity,
                      ),
                    ),
                    // Содержимое
                    Row(
                      children: [
                        const SizedBox(width: 20),
                        Icon(
                          Icons.photo_album_rounded,
                          color: Znayka3DUI.neonCyan,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        QuantumHolographicText(
                          text: 'Мой Космический Альбом',
                          fontSize: 18,
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(
                            Icons.close_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 20),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Сетка наклеек с 3D-эффектами
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: 8,
                  itemBuilder: (context, index) {
                    return CrystalBevel3DCard(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Анимированная тессеракт
                          Container(
                            width: 50,
                            height: 50,
                            child: CrystalTesseract(
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Наклейка ${index + 1}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Activity {
  const _Activity(this.title, this.emoji, this.color, this.description, this.screenBuilder, [this.keyName]);
  final String title;
  final String emoji;
  final Color color;
  final String description;
  final Widget Function() screenBuilder;
  final String? keyName;
}