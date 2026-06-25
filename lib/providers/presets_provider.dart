import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sound_mixer/models/preset.dart';

class PresetsProvider extends ChangeNotifier {
  static const _key = 'user_presets';

  List<Preset> _userPresets = [];
  List<Preset> get userPresets => List.unmodifiable(_userPresets);
  List<Preset> get builtInPresets => kBuiltInPresets;

  PresetsProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      _userPresets = list
          .map((e) => Preset.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(_userPresets.map((p) => p.toJson()).toList()),
    );
  }

  // Returns null on success, or an error message string on failure.
  Future<String?> savePreset(
      String name, String emoji, Map<String, double> volumes) async {
    final filtered = Map.fromEntries(volumes.entries.where((e) => e.value > 0));
    if (filtered.isEmpty) return 'No sounds are playing.';

    // Check for duplicate mix (same tracks at same volumes ±5%)
    for (final p in [...kBuiltInPresets, ..._userPresets]) {
      if (_isSameMix(filtered, p.volumes)) {
        return '"${p.name}" already has this exact mix.';
      }
    }

    final preset = Preset(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      emoji: emoji,
      volumes: filtered,
    );
    _userPresets.insert(0, preset);
    notifyListeners();
    await _save();
    return null;
  }

  Future<void> deletePreset(String id) async {
    _userPresets.removeWhere((p) => p.id == id);
    notifyListeners();
    await _save();
  }

  bool _isSameMix(Map<String, double> a, Map<String, double> b) {
    final aActive = Map.fromEntries(a.entries.where((e) => e.value > 0));
    final bActive = Map.fromEntries(b.entries.where((e) => e.value > 0));
    if (aActive.length != bActive.length) return false;
    for (final entry in aActive.entries) {
      final bVal = bActive[entry.key];
      if (bVal == null) return false;
      // Round to nearest 5% before comparing
      if ((entry.value * 20).round() != (bVal * 20).round()) return false;
    }
    return true;
  }
}
