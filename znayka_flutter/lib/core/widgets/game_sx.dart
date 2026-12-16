import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'graphic_assets.dart';

/// Общие игровые компоненты WOW-редакции.
///
/// Важное правило оформления: в этом файле и во всех экранах приложения
/// вертикальная прокрутка запрещена. Коллекции показываются фиксированными
/// сетками или горизонтальными карточками, а длинный текст аккуратно
/// масштабируется через [FittedBox] вместо обрезания многоточием.
class GameStars extends StatelessWidget {
  const GameStars({super.key, this.filled = 3, this.total = 3, this.fontSize = 18});

  final int filled;
  final int total;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 2,
      children: List.generate(
        total,
        (index) => Text(
          index < filled ? '★' : '☆',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: index < filled ? const Color(0xFFFFC52F) : Colors.white54,
            shadows: const [Shadow(color: Color(0x66000000), offset: Offset(0, 1), blurRadius: 2)],
          ),
        ),
      ),
    );
  }
}

/// Пружинная игровая плитка с глянцем сверху и объёмной нижней кромкой.
class GameTile extends StatefulWidget {
  const GameTile({
    super.key,
    required this.child,
    required this.color,
    this.onTap,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(14),
  });

  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final double borderRadius;
  final EdgeInsets padding;

  @override
  State<GameTile> createState() => _GameTileState();
}

class _GameTileState extends State<GameTile> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!mounted || _pressed == value) return;
    setState(() => _pressed = value);
    if (value && widget.onTap != null) HapticFeedback.lightImpact().ignore();
  }

  @override
  Widget build(BuildContext context) {
    final light = Color.lerp(widget.color, Colors.white, .28)!;
    final dark = Color.lerp(widget.color, Colors.black, .24)!;
    final radius = BorderRadius.circular(widget.borderRadius);
    return AnimatedScale(
      scale: _pressed && widget.onTap != null ? .93 : 1,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: dark.withValues(alpha: _pressed ? .18 : .42),
              blurRadius: _pressed ? 8 : 16,
              offset: Offset(0, _pressed ? 3 : 9),
            ),
            const BoxShadow(color: Color(0x66FFFFFF), blurRadius: 4, offset: Offset(0, -2)),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: _setPressed,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [light, widget.color, dark],
                          stops: const [0, .48, 1],
                        ),
                        border: Border.all(color: Colors.white.withValues(alpha: .95), width: 2),
                        borderRadius: radius,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    right: 10,
                    top: 0,
                    height: 18,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.white.withValues(alpha: .55), Colors.transparent],
                        ),
                        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: widget.padding.copyWith(bottom: widget.padding.bottom + 5),
                    child: widget.child,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 7,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [dark.withValues(alpha: .55), dark],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Название, которое целиком вписывается в доступную ширину и максимум
/// две строки. Никаких «...» на видимых пользователю плашках.
class FitTitle extends StatelessWidget {
  const FitTitle(
    this.text, {
    super.key,
    this.fontSize = 15,
    this.color = Colors.white,
    this.fontWeight = FontWeight.w900,
    this.textAlign = TextAlign.center,
    this.maxLines = 2,
  });

  final String text;
  final double fontSize;
  final Color color;
  final FontWeight fontWeight;
  final TextAlign textAlign;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: textAlign == TextAlign.center ? Alignment.center : Alignment.centerLeft,
      child: Text(
        text,
        textAlign: textAlign,
        softWrap: maxLines > 1,
        maxLines: maxLines,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          height: 1.05,
          fontWeight: fontWeight,
          fontFamily: 'Fredoka',
          fontFamilyFallback: const ['Nunito', 'Roboto', 'sans-serif'],
        ),
      ),
    );
  }
}

/// Компактный заголовок внутреннего экрана: без вложенных прокруток.
class GameHeader extends StatelessWidget {
  const GameHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
    this.asset,
    this.icon = Icons.stars_rounded,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Color color;
  final String? asset;
  final IconData icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return GameTile(
      color: color,
      padding: const EdgeInsets.fromLTRB(16, 13, 16, 15),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                FitTitle(title, fontSize: 25, textAlign: TextAlign.left),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.white.withValues(alpha: .92), fontSize: 13, height: 1.2, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
          if (asset != null) ...[
            const SizedBox(width: 8),
            GraphicImage(asset!, width: 70, height: 70, fallbackIcon: icon, fallbackColor: Colors.white),
          ],
        ],
      ),
    );
  }
}

/// Одна фиксированная страница карусели: карточка, прогресс и кнопка ИГРАТЬ.
class CarouselLevelCard extends StatelessWidget {
  const CarouselLevelCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onPlay,
    this.asset,
    this.icon = Icons.play_arrow_rounded,
    this.stars = 3,
    this.badge,
  });

  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onPlay;
  final String? asset;
  final IconData icon;
  final int stars;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    // Фиксированный дизайн масштабируется под любую высоту ячейки:
    // карточка никогда не переполняется и не требует вертикальной прокрутки.
    return GameTile(
      color: color,
      padding: const EdgeInsets.all(14),
      onTap: onPlay,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: 520,
          height: 430,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                if (badge != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .24),
                        borderRadius: BorderRadius.circular(999),
                        border:
                            Border.all(color: Colors.white.withValues(alpha: .7)),
                      ),
                      child: Text(badge!,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w900)),
                    ),
                  ),
                Expanded(
                  child: Center(
                    child: asset == null
                        ? Icon(icon, size: 110, color: Colors.white)
                        : GraphicImage(asset!,
                            width: 150,
                            height: 150,
                            fallbackIcon: icon,
                            fallbackColor: Colors.white),
                  ),
                ),
                FitTitle(title, fontSize: 30),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: .94),
                      fontSize: 16,
                      height: 1.22,
                      fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                GameStars(filled: stars, fontSize: 27),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: GameTile(
                    color: const Color(0xFFFFB52E),
                    borderRadius: 20,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    onTap: onPlay,
                    child: const Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 30),
                          SizedBox(width: 9),
                          Flexible(
                            child: FitTitle('ИГРАТЬ',
                                fontSize: 20, maxLines: 1),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Горизонтальная карусель крупных карточек: показывается одна страница,
/// листание — кнопками ‹ › и свайпом. Никакой вертикальной прокрутки.
class GameCarousel extends StatefulWidget {
  const GameCarousel({
    super.key,
    required this.children,
    this.height,
    this.initialPage = 0,
    this.onPageChanged,
  });

  final List<Widget> children;
  final double? height;
  final int initialPage;
  final ValueChanged<int>? onPageChanged;

  @override
  State<GameCarousel> createState() => _GameCarouselState();
}

class _GameCarouselState extends State<GameCarousel> {
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.children.isEmpty
        ? 0
        : widget.initialPage.clamp(0, widget.children.length - 1);
  }

  @override
  void didUpdateWidget(covariant GameCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.children.isEmpty) {
      _page = 0;
    } else if (_page > widget.children.length - 1) {
      _page = widget.children.length - 1;
    }
  }

  void _go(int page) {
    final clamped = page.clamp(0, widget.children.length - 1);
    if (clamped == _page) return;
    setState(() => _page = clamped);
    widget.onPageChanged?.call(clamped);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.children.isEmpty) return const SizedBox.shrink();
    final page = _page.clamp(0, widget.children.length - 1);
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            onHorizontalDragEnd: (details) {
              if (details.primaryVelocity == null) return;
              if (details.primaryVelocity! < -240) {
                _go(page + 1);
              } else if (details.primaryVelocity! > 240) {
                _go(page - 1);
              }
            },
            child: widget.children[page],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _arrow(Icons.arrow_back_ios_new_rounded, page == 0,
                () => _go(page - 1)),
            const SizedBox(width: 10),
            for (var i = 0; i < widget.children.length; i++)
              GestureDetector(
                onTap: () => _go(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: i == page ? 26 : 10,
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: i == page
                        ? const Color(0xFF1689F5)
                        : const Color(0xFFC7D8EE),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            const SizedBox(width: 10),
            _arrow(
                Icons.arrow_forward_ios_rounded,
                page == widget.children.length - 1,
                () => _go(page + 1)),
          ],
        ),
      ],
    );
  }

  Widget _arrow(IconData icon, bool disabled, VoidCallback onTap) {
    return GameTile(
      color: disabled ? const Color(0xFFC7D8EE) : const Color(0xFF1689F5),
      borderRadius: 14,
      padding: const EdgeInsets.all(7),
      onTap: disabled ? null : onTap,
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}

/// Равномерно распределённая таблица фиксированных карточек.
/// Высота делится между строками; содержимое масштабируется, а не прокручивается.
class FixedCardGrid extends StatelessWidget {
  const FixedCardGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.spacing = 10,
  });

  final List<Widget> children;
  final int columns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = this.columns.clamp(1, 6);
        final rows = <List<Widget>>[];
        for (var i = 0; i < children.length; i += columns) {
          rows.add(children.sublist(i, (i + columns).clamp(0, children.length)));
        }
        final double effectiveSpacing = rows.length <= 1
            ? spacing
            : constraints.maxHeight.isFinite &&
                    constraints.maxHeight >
                        spacing * (rows.length - 1) + 2
                ? spacing
                : 0;
        if (!constraints.maxHeight.isFinite ||
            constraints.maxHeight <= effectiveSpacing * (rows.length - 1) + 2) {
          return const SizedBox.shrink();
        }
        return Column(
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) SizedBox(height: effectiveSpacing),
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < rows[r].length; i++) ...[
                      if (i > 0) SizedBox(width: effectiveSpacing),
                      Expanded(child: rows[r][i]),
                    ],
                    for (var i = rows[r].length; i < columns; i++) ...[
                      SizedBox(width: effectiveSpacing),
                      const Expanded(child: SizedBox.shrink()),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
