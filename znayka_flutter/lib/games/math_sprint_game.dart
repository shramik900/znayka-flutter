import 'package:flutter/material.dart';
import 'package:znayka/games/game_ui.dart';
import 'dart:async';
import 'dart:math';

class MathSprintGame extends StatefulWidget {
  final String asset;

  const MathSprintGame({super.key, required this.asset});

  @override
  State<MathSprintGame> createState() => _MathSprintGameState();
}

class _MathSprintGameState extends State<MathSprintGame> {
  int _score = 0;
  int _lives = 3;
  int _timeLeft = 60;
  bool _isPlaying = false;
  String _currentQuestion = '';
  List<String> _currentOptions = [];
  int _correctAnswer = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _lives = 3;
      _timeLeft = 60;
      _isPlaying = true;
    });
    
    _generateQuestion();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 1), () {
      if (!mounted) return;
      
      setState(() {
        _timeLeft--;
        if (_timeLeft <= 0) {
          _loseLife();
        }
      });
    });
  }

  void _generateQuestion() {
    final a = (Random().nextInt(10) + 1).toString();
    final b = (Random().nextInt(10) + 1).toString();
    final operations = ['+', '-', '×'];
    final operation = operations[Random().nextInt(operations.length)];
    
    int answer;
    switch (operation) {
      case '+':
        answer = int.parse(a) + int.parse(b);
        break;
      case '-':
        answer = int.parse(a) - int.parse(b);
        break;
      case '×':
        answer = int.parse(a) * int.parse(b);
        break;
      default:
        answer = int.parse(a) + int.parse(b);
    }
    
    final question = '$a $operation $b = ?';
    
    // Генерируем варианты ответов
    final options = [answer.toString()];
    while (options.length < 4) {
      final wrongAnswer = answer + (Random().nextInt(10) - 5);
      if (wrongAnswer > 0 && !options.contains(wrongAnswer.toString())) {
        options.add(wrongAnswer.toString());
      }
    }
    options.shuffle();
    
    setState(() {
      _currentQuestion = question;
      _currentOptions = options;
      _correctAnswer = options.indexOf(answer.toString());
    });
  }

  void _onAnswerSelected(int index) {
    if (!_isPlaying) return;
    
    setState(() {
      _isPlaying = false;
    });
    
    if (index == _correctAnswer) {
      setState(() {
        _score += 10;
        _timeLeft = (_timeLeft + 5).clamp(0, 60); // Добавляем время за правильный ответ
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Правильно! +10 очков'),
          backgroundColor: Colors.green,
          duration: Duration(milliseconds: 500),
        ),
      );
      
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _isPlaying = true;
          });
          _generateQuestion();
        }
      });
    } else {
      _loseLife();
    }
  }

  void _loseLife() {
    setState(() {
      _lives--;
      _timer?.cancel();
    });
    
    if (_lives <= 0) {
      _endGame();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Неправильно! Попробуй ещё.'),
          backgroundColor: Colors.red,
          duration: Duration(milliseconds: 1000),
        ),
      );
      
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            _isPlaying = true;
          });
          _generateQuestion();
          _startTimer();
        }
      });
    }
  }

  void _endGame() {
    _timer?.cancel();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Игра окончена!'),
        content: Text('Твой счёт: $_score очков'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _startGame();
            },
            child: const Text('Играть снова'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Математический спринт',
      child: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 20),
                Image.asset(
                  widget.asset,
                  height: 100,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.calculate,
                        size: 50,
                        color: Colors.blue,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber),
                        Text(
                          ' $_score',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.favorite, color: Colors.red),
                        Text(
                          ' $_lives',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.timer, color: Colors.blue),
                        Text(
                          ' $_timeLeft',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.blue),
                  ),
                  child: Text(
                    _currentQuestion,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: _currentOptions.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _onAnswerSelected(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Center(
                            child: Text(
                              _currentOptions[index],
                              style: const TextStyle(
                                fontSize: 24,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _startGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Новая игра'),
            ),
          ),
        ],
      ),
    );
  }
}