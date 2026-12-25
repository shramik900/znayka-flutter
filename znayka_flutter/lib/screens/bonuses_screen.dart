import 'package:flutter/material.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_button.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/app_drawer.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/glossy_app_bar.dart';
import 'package:znayka/widgets/pixar_sky_background.dart';

class BonusesScreen extends StatefulWidget {
  const BonusesScreen({super.key});

  @override
  State<BonusesScreen> createState() => _BonusesScreenState();
}

class _BonusesScreenState extends State<BonusesScreen> {
  int _selected = 1;
  bool get _claimed => AppState.instance.isBonusClaimed('bonus_$_selected');

  static const List<List<String>> _rewards = [
    ['+50', 'За ежедневный вход', 'assets/images/icon_gift.png'],
    ['+100', 'За пройденный урок', 'assets/images/icon_cup.png'],
    ['+200', 'За победу в игре', 'assets/images/icon_chest.png'],
  ];

  void _claim() {
    if (_claimed) return;
    final bonus = [50, 100, 200][_selected];
    final ok = AppState.instance.claimBonus('bonus_$_selected', bonus);
    if (!ok) return;
    setState(() {});
    showCelebration(context, particles: 52);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Награда получена: +$bonus звёзд!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const GlossyAppBar(title: 'Бонусы и награды'),
      drawer: const AppDrawer(),
      body: PixarSkyBackground(
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(8, GlossyAppBar.heightFor(context) + 8, 8, 8),
            child: LayoutBuilder(
              builder: (context, c) {
                final isLandscape = c.maxWidth > c.maxHeight;
                final bannerH = isLandscape
                    ? (c.maxHeight * 0.36).clamp(80.0, 150.0)
                    : (c.maxHeight * 0.24).clamp(100.0, 190.0);
                final rewardsRow = Row(
                  crossAxisAlignment: isLandscape
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.stretch,
                  children: List.generate(_rewards.length, (i) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: i == _rewards.length - 1 ? 0 : 6,
                        ),
                        child: _RewardCard(
                          amount: _rewards[i][0],
                          label: _rewards[i][1],
                          icon: _rewards[i][2],
                          selected: _selected == i,
                          claimed: _claimed,
                          onTap: () => setState(() => _selected = i),
                        ),
                      ),
                    );
                  }),
                );
                return Column(
                  children: [
                    SizedBox(height: bannerH, child: _buildBanner()),
                    const SizedBox(height: 8),
                    if (!isLandscape) ...[
                      const SizedBox(
                        height: 20,
                        child: Center(
                          child: Text(
                            'Выбери награду:',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                    ],
                    Expanded(
                      child: isLandscape
                          ? rewardsRow
                          : Center(
                              child: SizedBox(
                                height: (c.maxHeight * 0.30)
                                    .clamp(108.0, 210.0)
                                    .toDouble(),
                                child: rewardsRow,
                              ),
                            ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 46,
                      child: Button3D(
                        text: _claimed ? 'Награда получена!' : 'Забрать награду',
                        leadingAsset: 'assets/images/icon_gift.png',
                        trailingIcon: _claimed
                            ? Icons.check_circle_rounded
                            : Icons.arrow_forward_rounded,
                        gradient:
                            _claimed ? AppTheme.greenGradient : AppTheme.orangeGradient,
                        fontSize: 16,
                        onPressed: _claim,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBanner() {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      radius: 24,
      alignment: Alignment.center,
      gradient: AppTheme.redOrangeGradient,
      child: LayoutBuilder(
        builder: (context, c) {
          final imageSize = (c.maxHeight - 8).clamp(40.0, 180.0).toDouble();
          final imageWidth =
              (c.maxWidth * 0.36).clamp(70.0, 200.0).toDouble();
          return Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ты молодец!',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Color(0x88000000),
                              blurRadius: 3,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Зарабатывай звёзды и получай награды!',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Text(
                          'Твои звёзды: ${AppState.instance.coins}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Image.asset(
                'assets/images/gift_big.png',
                width: imageWidth,
                height: imageSize,
                fit: BoxFit.contain,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  final String amount;
  final String label;
  final String icon;
  final bool selected;
  final bool claimed;
  final VoidCallback onTap;

  const _RewardCard({
    required this.amount,
    required this.label,
    required this.icon,
    required this.selected,
    required this.claimed,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      radius: 22,
      gradient: selected
          ? AppTheme.goldGradient
          : const LinearGradient(
              colors: [Colors.white, Color(0xFFE6F4FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
      onTap: onTap,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(icon, height: 34, fit: BoxFit.contain),
            const SizedBox(height: 1),
            Text(
              amount,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: selected ? const Color(0xFF4A2A00) : AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 1),
            SizedBox(
              width: 112,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected ? const Color(0xFF4A2A00) : AppTheme.textMuted,
                  height: 1.15,
                ),
              ),
            ),
            if (selected) ...[
              const SizedBox(height: 3),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: claimed ? AppTheme.accentGreen : const Color(0xFF4A2A00),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  claimed ? 'Получено' : 'Выбрано',
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
