import 'package:flutter/material.dart';
import '../../widgets/pixar_sky_background.dart';
import '../../core/services/voice_manager.dart';

class PreschoolMusicScreen extends StatefulWidget {
  const PreschoolMusicScreen({super.key});

  @override
  State<PreschoolMusicScreen> createState() => _PreschoolMusicScreenState();
}

class _PreschoolMusicScreenState extends State<PreschoolMusicScreen> {
  int _selectedInstrument = 0;
  
  static final List<Map<String, dynamic>> _instruments = [
    {
      'name': 'Пианино',
      'color': Color(0xFFE8F5E8),
      'icon': '🎹',
      'sounds': ['до', 'ре', 'ми', 'фа', 'соль', 'ля', 'си'],
    },
    {
      'name': 'Барабан',
      'color': Color(0xFFFFE8E8),
      'icon': '🥁',
      'sounds': ['ба-бум', 'та-та', 'па-па', 'ба-та-па'],
    },
    {
      'name': 'Гитара',
      'color': Color(0xFFFFF8E8),
      'icon': '🎸',
      'sounds': ['джанг-джанг', 'пам-пам', 'трррр'],
    },
    {
      'name': 'Скрипка',
      'color': Color(0xFFE8E8FF),
      'icon': '🎻',
      'sounds': ['ви-ви-ви', 'ла-ла-ла', 'соль-соль-соль'],
    },
    {
      'name': 'Флейта',
      'color': Color(0xFFFFE8FF),
      'icon': '🎵',
      'sounds': ['ту-ту-ту', 'пи-пи-пи', 'фью-фью-фью'],
    },
    {
      'name': 'Труба',
      'color': Color(0xFFFFE8F0),
      'icon': '🎺',
      'sounds': ['пам-пам-пам', 'туруту-туру', 'фа-фа-фа'],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Волшебное пианино'),
        backgroundColor: Color(0xFF673AB7),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: PixarSkyBackground(
        child: Column(
          children: [
            // Верхняя шапка
            Container(
              height: 100,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF9C27B0),
                    Color(0xFF673AB7),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFF673AB7).withValues(alpha: 0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            Colors.white.withValues(alpha: 0.8),
                          ],
                        ),
                      ),
                      child: Text(
                        '🎵',
                        style: TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Волшебное пианино',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Выбирай инструмент и играй!',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      VoiceManager.instance.speak('Выбирай инструмент и играй на волшебном пианино!');
                    },
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.white,
                            Colors.white.withValues(alpha: 0.8),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.volume_up_rounded,
                        color: Color(0xFF673AB7),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Выбор инструмента
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Выбери инструмент:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF673AB7),
                ),
              ),
            ),
            
            // Сетка инструментов
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                child: GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemCount: _instruments.length,
                  itemBuilder: (context, index) {
                    final instrument = _instruments[index];
                    final isSelected = _selectedInstrument == index;
                    
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedInstrument = index);
                        VoiceManager.instance.speak('Выбран ${instrument['name']}');
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: isSelected
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xFF673AB7),
                                    Color(0xFF9C27B0),
                                  ],
                                )
                              : LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    instrument['color'],
                                    instrument['color'].withValues(alpha: 0.8),
                                  ],
                                ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: Color(0xFF673AB7).withValues(alpha: 0.4),
                                    blurRadius: 15,
                                    offset: const Offset(0, 5),
                                  ),
                                ]
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                          border: Border.all(
                            color: isSelected ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              instrument['icon'],
                              style: TextStyle(fontSize: 40),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              instrument['name'],
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: isSelected ? Colors.white : Color(0xFF673AB7),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            
            // Клавиатура (упрощенная)
            Container(
              height: 120,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFE8F5E8),
                    Color(0xFFC8E6C9),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: List.generate(7, (index) {
                  final notes = ['до', 'ре', 'ми', 'фа', 'соль', 'ля', 'си'];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        VoiceManager.instance.speak(notes[index]);
                        // Здесь можно добавить воспроизведение звука
                      },
                      child: Container(
                        margin: EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            notes[index].toUpperCase(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF673AB7),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}