import 'dart:async';

typedef FrictionEventCallback = void Function(String fieldName, double durationSeconds);

class FrictionTrackingService {
  FrictionTrackingService({
    required this.fieldName,
    required this.onFrictionDetected,
    int thresholdSeconds = 5,
  }) : _thresholdSeconds = thresholdSeconds;

  final String fieldName;
  final FrictionEventCallback onFrictionDetected;
  final int _thresholdSeconds;

  Timer? _timer;
  DateTime? _focusStart;
  bool _frictionFired = false;

  void onFocus() {
    _focusStart = DateTime.now();
    _frictionFired = false;
    _startTimer();
  }

  void onInteraction() {
    _frictionFired = false;
    _restartTimer();
  }

  void onBlur() {
    _cancelTimer();
    _focusStart = null;
  }

  void _startTimer() {
    _cancelTimer();
    _timer = Timer(Duration(seconds: _thresholdSeconds), _onThresholdReached);
  }

  void _restartTimer() {
    _cancelTimer();
    if (_focusStart != null) {
      _timer = Timer(Duration(seconds: _thresholdSeconds), _onThresholdReached);
    }
  }

  void _onThresholdReached() {
    if (_frictionFired) return;
    _frictionFired = true;

    final now = DateTime.now();
    final duration = _focusStart != null
        ? now.difference(_focusStart!).inMilliseconds / 1000.0
        : _thresholdSeconds.toDouble();

    final timestamp = now.toUtc().toIso8601String();
    print('[UI_FRICTION_LOG] Timestamp: $timestamp | Field: $fieldName | Hesitation Duration: ${duration.toStringAsFixed(1)}s');

    onFrictionDetected(fieldName, duration);
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    _cancelTimer();
  }
}
