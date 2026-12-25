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

  static const List<List<String>> _accessories = [
    ['hat_magistrate', 'Шапочка магистра', 'assets/images/hat_magistrate.png'],
    ['glasses_super', 'Супер-очки', 'assets/images/glasses_super.png'],
    ['crown', 'Корона', 'assets/images/crown_gold.png'],
    ['jetpack', 'Реактивный ранец', 'assets/images/jetpack.png'],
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

  Future<void> _buyAccessory(String type) async {
    final cost = 300;
    final ok = await AppState.instance.spendCoins(cost);
    if (!ok) return;
    showCelebration(context, particles: 18);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Экипировка приобретена!'),
        duration: Duration(seconds: 1),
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
                    // Mascot accessories shop section
                    if (!_claimed && AppState.instance.coins >= 300) ...[
                      const Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Text(
                          'Магазин экипировки для Зайчика',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(_accessories.length, (i) {
                          final acc = _accessories[i];
                          return _AccessoryCard(
                            asset: acc[2],
                            label: acc[1],
                            cost: 300,
                            onTap: () => _buyAccessory(acc[0]),
                          );
                        }),
                      ),
                      const SizedBox(height: 8),
                    ],
                    const SizedBox(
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
}

class _AccessoryCard extends StatelessWidget {
  final String asset;
  final String label;
  final int cost;
  final VoidCallback onTap;

  const _AccessoryCard({
    required this.asset,
    required this.label,
    required this.cost,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card3D(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      radius: 22,
      gradient: const LinearGradient(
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
            Image.asset(asset, height: 34, fit: BoxFit.contain),
            const SizedBox(height: 1),
            Text(
              cost.toString(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryBlue,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppTheme.textMuted,
                height: 1.15,
              ),
            ),
          ],
        ),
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