import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sound_mixer/providers/mixer_provider.dart';

class TimerProvider extends ChangeNotifier {
  Timer? _timer;
  int _totalSeconds = 0;
  int _remainingSeconds = 0;
  bool _autoFade = true;
  MixerProvider? _mixer;
  Map<String, double> _savedVolumes = {};

  bool get isRunning => _timer != null;
  bool get autoFade => _autoFade;
  int get remainingSeconds => _remainingSeconds;
  int get totalSeconds => _totalSeconds;
  double get progress =>
      _totalSeconds > 0 ? _remainingSeconds / _totalSeconds : 1.0;

  String get timeString {
    final m = _remainingSeconds ~/ 60;
    final s = _remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  void setAutoFade(bool value) {
    _autoFade = value;
    notifyListeners();
  }

  void start(int minutes, MixerProvider mixer) {
    stop();
    _mixer = mixer;
    _totalSeconds = minutes * 60;
    _remainingSeconds = _totalSeconds;
    _savedVolumes = Map.from(mixer.currentVolumes);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;

        if (_autoFade) {
          final fadeThreshold = (_totalSeconds * 0.25).round();
          if (fadeThreshold > 0 && _remainingSeconds <= fadeThreshold) {
            final ratio = _remainingSeconds / fadeThreshold;
            for (final id in _mixer!.playingIds) {
              final saved = _savedVolumes[id] ?? 0.5;
              _mixer!.setVolumeSilent(id, saved * ratio);
            }
          }
        }

        if (_remainingSeconds == 0) {
          _mixer?.stopAll();
          _timer?.cancel();
          _timer = null;
        }
      }
      notifyListeners();
    });

    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    if (_savedVolumes.isNotEmpty && _mixer != null) {
      for (final entry in _savedVolumes.entries) {
        _mixer!.setVolumeSilent(entry.key, entry.value);
      }
    }
    _savedVolumes = {};
    _remainingSeconds = 0;
    _totalSeconds = 0;
    _mixer = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
