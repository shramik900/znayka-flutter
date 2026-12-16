import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// «Парящее» стеклянное нижнее меню: визуально — плавающая пилюля с блюром,
/// по сути — настоящий [NavigationBar] (тесты и семантика вкладок не меняются).
///
/// central slot behaviour: SafeArea + горизонтальные отступы дают эффект
/// парения без `extendBody`, поэтому контент не уходит под меню.
class FloatingGlassNav extends StatelessWidget {
  const FloatingGlassNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<Widget> destinations;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                color: Color(0x332B4788),
                blurRadius: 26,
                offset: Offset(0, 12),
              ),
              BoxShadow(
                color: Color(0x55FFFFFF),
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: NavigationBar(
                selectedIndex: selectedIndex,
                onDestinationSelected: (index) {
                  HapticFeedback.selectionClick().ignore();
                  onDestinationSelected(index);
                },
                destinations: destinations,
                height: 82,
                backgroundColor: Colors.white.withOpacity(0.72),
                elevation: 0,
                indicatorColor: const Color(0xFFDCEEFF),
                indicatorShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                labelTextStyle: WidgetStateProperty.resolveWith((states) {
                  final selected = states.contains(WidgetState.selected);
                  return TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w900 : FontWeight.w800,
                    color:
                        selected ? const Color(0xFF123A80) : const Color(0xFF5B7596),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
