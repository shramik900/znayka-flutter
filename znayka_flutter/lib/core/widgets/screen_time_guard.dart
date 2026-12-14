import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/save_manager.dart';

/// Tracks time while the app is in the foreground and blocks app content
/// after the locally configured daily limit is reached.
class ScreenTimeGuard extends StatefulWidget {
  const ScreenTimeGuard({super.key, required this.child});

  final Widget child;

  @override
  State<ScreenTimeGuard> createState() => _ScreenTimeGuardState();
}

class _ScreenTimeGuardState extends State<ScreenTimeGuard>
    with WidgetsBindingObserver {
  static const _dateKey = 'screen_time_date';
  static const _secondsKey = 'screen_time_seconds';

  SharedPreferences? _preferences;
  Timer? _ticker;
  Stopwatch? _stopwatch;
  int _sessionBaseSeconds = 0;
  int _lastSavedSeconds = 0;
  bool _ready = false;
  bool _lastLimitReached = false;
  String _trackedDate = _dayKey(DateTime.now());

  static String _dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  int get _currentSeconds =>
      _sessionBaseSeconds + (_stopwatch?.elapsed.inSeconds ?? 0);

  bool get _limitReached =>
      _ready &&
      _currentSeconds >= SaveManager.instance.dailyLimitMinutes * 60;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    SaveManager.instance.addListener(_onSettingsChanged);
    _loadUsage();
  }

  Future<void> _loadUsage() async {
    final preferences = await SharedPreferences.getInstance();
    final today = _dayKey(DateTime.now());
    if (preferences.getString(_dateKey) != today) {
      await preferences.setString(_dateKey, today);
      await preferences.setInt(_secondsKey, 0);
    }

    if (!mounted) return;
    _preferences = preferences;
    _trackedDate = today;
    _sessionBaseSeconds = preferences.getInt(_secondsKey) ?? 0;
    _lastSavedSeconds = _sessionBaseSeconds;
    _lastLimitReached =
        _sessionBaseSeconds >= SaveManager.instance.dailyLimitMinutes * 60;
    setState(() => _ready = true);

    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      _startTracking();
    }
  }

  void _onSettingsChanged() {
    if (!_ready || !mounted) return;
    final limitReached =
        _currentSeconds >= SaveManager.instance.dailyLimitMinutes * 60;
    if (limitReached != _lastLimitReached) {
      _lastLimitReached = limitReached;
      if (limitReached) _saveCurrentUsage();
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startTracking();
    } else {
      _stopTracking();
    }
  }

  void _startTracking() {
    if (!_ready || _ticker != null) return;
    _stopwatch = Stopwatch()..start();
    _ticker = Timer.periodic(const Duration(seconds: 1), _onTick);
  }

  void _stopTracking() {
    _ticker?.cancel();
    _ticker = null;
    _saveCurrentUsage();
    _stopwatch?.stop();
    _stopwatch = null;
  }

  void _onTick(Timer timer) {
    final today = _dayKey(DateTime.now());
    if (today != _trackedDate) {
      _trackedDate = today;
      _sessionBaseSeconds = 0;
      _lastSavedSeconds = 0;
      _lastLimitReached = false;
      _stopwatch?.reset();
      final preferences = _preferences;
      if (preferences != null) {
        unawaited(preferences.setString(_dateKey, today));
        unawaited(preferences.setInt(_secondsKey, 0));
      }
      if (mounted) setState(() {});
      return;
    }

    final current = _currentSeconds;
    final limitReached =
        current >= SaveManager.instance.dailyLimitMinutes * 60;
    if (limitReached != _lastLimitReached) {
      _lastLimitReached = limitReached;
      _saveCurrentUsage();
      if (mounted) setState(() {});
      return;
    }

    if (current - _lastSavedSeconds >= 15) {
      _saveCurrentUsage();
    }
  }

  void _saveCurrentUsage() {
    final preferences = _preferences;
    if (preferences == null) return;

    _sessionBaseSeconds = _currentSeconds;
    _lastSavedSeconds = _sessionBaseSeconds;
    _stopwatch?.reset();
    unawaited(preferences.setInt(_secondsKey, _sessionBaseSeconds));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    SaveManager.instance.removeListener(_onSettingsChanged);
    _stopTracking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_limitReached)
          Positioned.fill(
            child: Material(
              color: const Color(0xFFF1F6FC),
              child: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: const BoxDecoration(
                              color: Color(0xFFE0EDFC),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.lock_clock_rounded,
                              size: 46,
                              color: Color(0xFF347BC0),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Дневной лимит исчерпан',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF173B70),
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'На сегодня учебное время завершено. '
                            'Знайка снова станет доступна после начала '
                            'следующего дня.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF647895),
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
