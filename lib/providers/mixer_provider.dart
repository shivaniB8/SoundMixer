import 'dart:async';
import 'dart:convert';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sound_mixer/models/sound_track.dart';

class MixerProvider extends ChangeNotifier {
  static const _volumeKey = 'volumes';

  final Map<String, AudioPlayer> _players = {};
  final Map<String, double> _volumes = {};
  final Set<String> _playing = {};

  bool isPlaying(String id) => _playing.contains(id);
  double volume(String id) => _volumes[id] ?? 0.5;
  int get activeCount => _playing.length;
  List<String> get playingIds => List.unmodifiable(_playing.toList());
  Map<String, double> get currentVolumes => Map.from(_volumes);

  // Only the tracks that are currently playing — use this for saving presets
  Map<String, double> get currentMix => Map.fromEntries(
        _volumes.entries.where((e) => _playing.contains(e.key)),
      );

  MixerProvider() {
    _init();
  }

  Future<void> _init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration(
        avAudioSessionCategory: AVAudioSessionCategory.playback,
        avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions.mixWithOthers,
        avAudioSessionMode: AVAudioSessionMode.defaultMode,
        avAudioSessionRouteSharingPolicy: AVAudioSessionRouteSharingPolicy.defaultPolicy,
        avAudioSessionSetActiveOptions: AVAudioSessionSetActiveOptions.none,
        androidAudioAttributes: AndroidAudioAttributes(
          contentType: AndroidAudioContentType.music,
          flags: AndroidAudioFlags.none,
          usage: AndroidAudioUsage.media,
        ),
        androidAudioFocusGainType: AndroidAudioFocusGainType.gain,
        androidWillPauseWhenDucked: false,
      ));
    } catch (_) {}
    await _loadVolumes();
  }

  Future<void> _loadVolumes() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_volumeKey);
    if (raw != null) {
      final map = Map<String, dynamic>.from(jsonDecode(raw));
      for (final e in map.entries) {
        _volumes[e.key] = (e.value as num).toDouble();
      }
    }
    notifyListeners();
  }

  Future<void> _saveVolumes() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_volumeKey, jsonEncode(_volumes));
  }

  AudioPlayer _getOrCreate(String id) {
    return _players.putIfAbsent(id, () => AudioPlayer());
  }

  Future<void> toggleSound(SoundTrack track) async {
    if (_playing.contains(track.id)) {
      await _stopSound(track.id);
    } else {
      await _playSound(track);
    }
  }

  Future<void> _playSound(SoundTrack track) async {
    try {
      final player = _getOrCreate(track.id);
      await player.setAsset(track.assetPath);
      await player.setLoopMode(LoopMode.one);
      await player.setVolume(0.0); // silent start — fade in below
      _playing.add(track.id);
      notifyListeners();
      unawaited(player.play());
      unawaited(_fadeIn(track.id, _volumes[track.id] ?? 0.5));
    } catch (_) {
      _playing.remove(track.id);
      notifyListeners();
      rethrow;
    }
  }

  // Ramps volume from 0 → target over ~200ms to mask MP3 decoder click
  Future<void> _fadeIn(String id, double target) async {
    const steps = 8;
    const stepDelay = Duration(milliseconds: 25);
    for (int i = 1; i <= steps; i++) {
      await Future.delayed(stepDelay);
      if (!_playing.contains(id)) return;
      _players[id]?.setVolume((target * i / steps).clamp(0.0, 1.0));
    }
    _players[id]?.setVolume(target);
  }

  Future<void> _stopSound(String id) async {
    final player = _players[id];
    if (player != null) {
      await player.stop();
    }
    _playing.remove(id);
    notifyListeners();
  }

  Future<void> setVolume(String id, double value) async {
    _volumes[id] = value;
    final player = _players[id];
    if (player != null && _playing.contains(id)) {
      await player.setVolume(value);
    }
    notifyListeners();
    await _saveVolumes();
  }

  // No prefs write; used by timer fade — still notifies so sliders animate
  void setVolumeSilent(String id, double value) {
    _volumes[id] = value.clamp(0.0, 1.0);
    _players[id]?.setVolume(_volumes[id]!);
    notifyListeners();
  }

  Future<void> stopAll() async {
    for (final id in List<String>.from(_playing)) {
      await _stopSound(id);
    }
  }

  Future<void> loadPreset(Map<String, double> volumes) async {
    // 1. Stop tracks not in this preset
    for (final id in List<String>.from(_playing)) {
      if ((volumes[id] ?? 0.0) == 0.0) {
        await _players[id]?.stop();
        _playing.remove(id);
      }
    }

    // 2. Apply target volumes to state
    for (final entry in volumes.entries) {
      _volumes[entry.key] = entry.value;
    }

    // 3. Load assets sequentially (no simultaneous decoding) — don't play yet
    final newIds = <String>[];
    for (final entry in volumes.entries) {
      if (entry.value <= 0) continue;
      final match = kSoundTracks.where((t) => t.id == entry.key).firstOrNull;
      if (match == null) continue;
      if (_playing.contains(entry.key)) {
        await _players[entry.key]?.setVolume(entry.value);
      } else {
        final player = _getOrCreate(entry.key);
        await player.setAsset(match.assetPath);
        await player.setLoopMode(LoopMode.one);
        await player.setVolume(0.0); // silent — fade in after play()
        _playing.add(entry.key);
        newIds.add(entry.key);
      }
    }

    // 4. Update UI — cards light up before audio starts
    notifyListeners();
    await _saveVolumes();

    // 5. Stagger play() + fade-in: 80ms apart per track
    for (int i = 0; i < newIds.length; i++) {
      final id = newIds[i];
      unawaited(_players[id]!.play());
      unawaited(_fadeIn(id, _volumes[id] ?? 0.5));
      if (i < newIds.length - 1) {
        await Future.delayed(const Duration(milliseconds: 80));
      }
    }
  }

  @override
  void dispose() {
    for (final p in _players.values) {
      p.dispose();
    }
    super.dispose();
  }
}
