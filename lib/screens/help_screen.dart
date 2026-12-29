import 'package:flutter/material.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';

class _HelpTopic {
  final String title;
  final IconData icon;
  final Gradient gradient;
  final String body;

  const _HelpTopic({
    required this.title,
    required this.icon,
    required this.gradient,
    required this.body,
  });
}

class HelpScreen extends StatefulWidget {
  const HelpScreen({super.key});

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  int _selected = 0;

  static const List<_HelpTopic> _topics = [
    _HelpTopic(
      title: 'Частые вопросы',
      icon: Icons.question_answer_rounded,
      gradient: AppTheme.sapphireGradient,
      body:
          'Как начать урок? Выбери предмет в разделе «Школа» и нажми «Начать урок».\n'
          'Как получить награду? Заходи каждый день в «Бонусы и награды» и забирай звёзды.\n'
          'Где смотреть успехи? В разделе «Достижения» и «Профиль».',
    ),
    _HelpTopic(
      title: 'Руководство пользователя',
      icon: Icons.menu_book_rounded,
      gradient: AppTheme.greenGradient,
      body:
          '1. Изучай теорию в карточке урока.\n'
          '2. Переходи к заданиям и выбирай верный ответ.\n'
          '3. Играй в развивающие мини-игры.\n'
          '4. Собирай звёзды, открывай достижения и становись лучшим учеником!',
    ),
    _HelpTopic(
      title: 'Обратная связь',
      icon: Icons.chat_bubble_rounded,
      gradient: AppTheme.orangeGradient,
      body:
          'Напиши нам, если заметил ошибку или придумал новую игру!\n'
          'Почта поддержки: help@znayka.ru\n'
          'Мы читаем каждое письмо и стараемся отвечать быстро.',
    ),
    _HelpTopic(
      title: 'О приложении',
      icon: Icons.info_rounded,
      gradient: AppTheme.purpleGradient,
      body:
          '«Знайка» — увлекательное приложение для школьников 1–11 классов.\n'
          'Уроки, мини-игры, олимпиады и экзамены собраны в одном месте.\n'
          'Версия приложения: 1.0.0.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlossyAppBar(title: 'Помощь'),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, GlossyAppBar.heightFor(context) + 8, 8, 8),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                final hero = _HelpHero(compact: isLandscape);
                final body = _buildBody();

                if (isLandscape) {
                  return Row(
                    children: [
                      Expanded(flex: 4, child: hero),
                      const SizedBox(width: 8),
                      Expanded(flex: 6, child: body),
                    ],
                  );
                }
                final heroH = (c.maxHeight * 0.22).clamp(78.0, 140.0);
                return Column(
                  children: [
                    SizedBox(height: heroH, child: hero),
                    const SizedBox(height: 7),
                    Expanded(child: body),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        Expanded(
          flex: 4,
          child: FittedGrid(
            itemCount: _topics.length,
            crossAxisCount: 2,
            spacing: 6,
            itemBuilder: (context, i) {
              final active = i == _selected;
              final t = _topics[i];
              return Card3D(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                radius: 18,
                gradient: active
                    ? t.gradient
                    : const LinearGradient(
                        colors: [Colors.white, Color(0xFFE6F4FF)],
                      ),
                onTap: () => setState(() => _selected = i),
                child: Row(
                  children: [
                    Icon(
                      t.icon,
                      size: 22,
                      color: active ? Colors.white : AppTheme.primaryBlue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          t.title,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: active ? Colors.white : AppTheme.textDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 7),
        Expanded(
          flex: 5,
          child: Card3D(
            padding: const EdgeInsets.all(10),
            radius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(_topics[_selected].icon,
                        size: 20, color: AppTheme.primaryBlue),
                    const SizedBox(width: 6),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _topics[_selected].title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 360,
                        child: Text(
                          _topics[_selected].body,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textMuted,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HelpHero extends StatelessWidget {
  final bool compact;
  const _HelpHero({required this.compact});

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Image.asset('assets/images/boy_help.png', fit: BoxFit.contain),
    );
    final text = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: compact ? Alignment.center : Alignment.centerLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            compact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: const [
          Text(
            'Мы всегда рады!',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: AppTheme.textDark,
              shadows: [Shadow(color: Colors.white, blurRadius: 3, offset: Offset(0, 2))],
            ),
          ),
          SizedBox(height: 3),
          Text(
            'Поможем разобраться и подскажем,\nс чего начать обучение.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppTheme.textMuted,
              height: 1.25,
            ),
          ),
        ],
      ),
    );

    return Card3D(
      padding: const EdgeInsets.all(9),
      radius: 24,
      gradient: const LinearGradient(
        colors: [Color(0xFFEAF7FF), Color(0xFFCDEBFF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: compact
          ? Row(
              children: [
                Expanded(child: image),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: text),
              ],
            )
          : Column(
              children: [
                Expanded(child: image),
                const SizedBox(height: 4),
                text,
              ],
            ),
    );
  }
}
