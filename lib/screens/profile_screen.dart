import 'package:flutter/material.dart';
import 'package:znayka/models/user_model.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late User _user;

  @override
  void initState() {
    super.initState();
    _user = User(
      id: '1',
      name: 'Иван',
      grade: '5 класс',
      coins: 1280,
      progress: 0.78,
      achievements: [
        Achievement(
          id: '1',
          title: 'Первые шаги',
          description: 'Пройдено первое занятие',
          icon: '🎯',
          color: Colors.amber,
          unlockedAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        Achievement(
          id: '2',
          title: 'Умник',
          description: 'Набрано 1000 монет',
          icon: '💰',
          color: Colors.amber,
          unlockedAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
        Achievement(
          id: '3',
          title: 'Знаток',
          description: 'Пройдено 10 уроков',
          icon: '🏆',
          color: Colors.amber,
          unlockedAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
        Achievement(
          id: '4',
          title: 'Чемпион',
          description: 'Победа в олимпиаде',
          icon: '🥇',
          color: Colors.amber,
          unlockedAt: DateTime.now().subtract(const Duration(days: 7)),
        ),
        Achievement(
          id: '5',
          title: 'Творец',
          description: 'Создана собственная игра',
          icon: '🎨',
          color: Colors.amber,
          unlockedAt: DateTime.now().subtract(const Duration(days: 10)),
        ),
      ],
      lastLogin: DateTime.now(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        backgroundColor: AppTheme.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.skyGradient,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProfileHeader(),
              const SizedBox(height: 24),
              _buildStatsSection(),
              const SizedBox(height: 24),
              _buildAchievementsSection(),
              const SizedBox(height: 24),
              _buildSettingsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Card3D(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, AppTheme.accentOrange],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 50,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _user.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          Text(
            _user.grade,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.monetization_on,
                color: AppTheme.accentGold,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                '${_user.coins} монет',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.accentGold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Статистика',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        Card3D(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        CircularProgress3D(
                          progress: _user.progress,
                          size: 60,
                          text: '${(_user.progress * 100).toInt()}%',
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Общий прогресс',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '${_user.achievements.length}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.accentGold,
                          ),
                        ),
                        const Text(
                          'Достижений',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          '5',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        const Text(
                          'Класс',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black,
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
      ],
    );
  }

  Widget _buildAchievementsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Достижения',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1,
          ),
          itemCount: _user.achievements.length,
          itemBuilder: (context, index) {
            final achievement = _user.achievements[index];
            return Card3D(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    achievement.icon,
                    style: const TextStyle(
                      fontSize: 32,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    achievement.title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Настройки',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 16),
        Card3D(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildSettingItem('Уведомления', Icons.notifications, true),
              const SizedBox(height: 12),
              _buildSettingItem('Звук', Icons.volume_up, true),
              const SizedBox(height: 12),
              _buildSettingItem('Тема', Icons.dark_mode, false),
              const SizedBox(height: 12),
              _buildSettingItem('Язык', Icons.language, false),
              const SizedBox(height: 12),
              _buildSettingItem('О приложении', Icons.info, false),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem(String title, IconData icon, bool isEnabled) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.primaryBlue,
          size: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ),
        Switch(
          value: isEnabled,
          onChanged: (value) {
            setState(() {
              // Update setting
            });
          },
          activeThumbColor: AppTheme.primaryBlue,
        ),
      ],
    );
  }
}