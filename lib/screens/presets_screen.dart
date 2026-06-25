import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sound_mixer/models/preset.dart';
import 'package:sound_mixer/models/sound_track.dart';
import 'package:sound_mixer/providers/mixer_provider.dart';
import 'package:sound_mixer/providers/presets_provider.dart';
import 'package:sound_mixer/providers/theme_provider.dart';

class PresetsScreen extends StatelessWidget {
  const PresetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final presets = context.watch<PresetsProvider>();
    final mixer = context.watch<MixerProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PresetsHeader(isDark: isDark, mixer: mixer),
        if (mixer.activeCount > 0)
          _NowPlayingBar(isDark: isDark, mixer: mixer),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _SectionLabel(label: 'Your Saved Mixes', isDark: isDark),
              const SizedBox(height: 8),
              if (presets.userPresets.isEmpty)
                _EmptyPresets(isDark: isDark)
              else
                ...presets.userPresets.map(
                  (p) => _PresetCard(
                    preset: p,
                    isDark: isDark,
                    onTap: () =>
                        context.read<MixerProvider>().loadPreset(p.volumes),
                    onDelete: () =>
                        context.read<PresetsProvider>().deletePreset(p.id),
                  ),
                ),
              const SizedBox(height: 20),
              _SectionLabel(label: 'Built-in Scenes', isDark: isDark),
              const SizedBox(height: 10),
              _BuiltInGrid(
                presets: presets.builtInPresets,
                isDark: isDark,
                onTap: (p) => context.read<MixerProvider>().loadPreset(p.volumes),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PresetsHeader extends StatelessWidget {
  final bool isDark;
  final MixerProvider mixer;

  const _PresetsHeader({required this.isDark, required this.mixer});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Soundscapes',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                'Load a mix in one tap',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white38 : Colors.black38,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (mixer.activeCount > 0)
            _SaveButton(isDark: isDark, mixer: mixer),
        ],
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  final bool isDark;
  final MixerProvider mixer;

  const _SaveButton({required this.isDark, required this.mixer});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showSaveDialog(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFF7C4DFF).withValues(alpha: 0.15),
          border: Border.all(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.4),
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.add, color: Color(0xFF7C4DFF), size: 16),
            SizedBox(width: 4),
            Text(
              'Save Mix',
              style: TextStyle(
                color: Color(0xFF7C4DFF),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSaveDialog(BuildContext context) {
    showSaveMixDialog(context: context, isDark: isDark, mixer: mixer);
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool isDark;

  const _SectionLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: isDark ? Colors.white38 : Colors.black38,
      ),
    );
  }
}

class _EmptyPresets extends StatelessWidget {
  final bool isDark;

  const _EmptyPresets({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.03),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : Colors.black.withValues(alpha: 0.07),
        ),
      ),
      child: Center(
        child: Text(
          'Play some sounds and tap\n"Save Mix" to create a preset.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white38 : Colors.black38,
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

class _PresetCard extends StatelessWidget {
  final Preset preset;
  final bool isDark;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const _PresetCard({
    required this.preset,
    required this.isDark,
    required this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final chips = preset.volumes.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isDark ? const Color(0xFF151829) : Colors.white,
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.07)
                    : Colors.black.withValues(alpha: 0.07),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.12),
                  ),
                  child: Center(
                    child: Text(
                      preset.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        preset.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: chips.take(4).map((e) {
                          final match =
                              kSoundTracks.where((t) => t.id == e.key);
                          final name =
                              match.isNotEmpty ? match.first.name : e.key;
                          final trackColor = match.isNotEmpty
                              ? match.first.color
                              : const Color(0xFF7C4DFF);
                          final pct = (e.value * 100).round();
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: trackColor.withValues(alpha: 0.12),
                              border: Border.all(
                                color: trackColor.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              '$name $pct%',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: trackColor,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (onDelete != null)
                  GestureDetector(
                    onTap: onDelete,
                    child: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: isDark ? Colors.white30 : Colors.black26,
                    ),
                  )
                else
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: isDark ? Colors.white24 : Colors.black26,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BuiltInGrid extends StatelessWidget {
  final List<Preset> presets;
  final bool isDark;
  final void Function(Preset) onTap;

  const _BuiltInGrid({
    required this.presets,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.35,
      children: presets.map((p) => _BuiltInTile(
            preset: p,
            isDark: isDark,
            onTap: () => onTap(p),
          )).toList(),
    );
  }
}

class _BuiltInTile extends StatelessWidget {
  final Preset preset;
  final bool isDark;
  final VoidCallback onTap;

  const _BuiltInTile({
    required this.preset,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Pick the dominant track's color as the tile accent
    final dominant = preset.volumes.entries
        .where((e) => e.value > 0)
        .fold<MapEntry<String, double>?>(null,
            (prev, e) => prev == null || e.value > prev.value ? e : prev);
    final track = dominant != null
        ? kSoundTracks.where((t) => t.id == dominant.key).firstOrNull
        : null;
    final accentColor = track?.color ?? const Color(0xFF7C4DFF);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: accentColor.withValues(alpha: isDark ? 0.12 : 0.09),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.3),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                preset.emoji,
                style: const TextStyle(fontSize: 30),
              ),
              const SizedBox(height: 8),
              Text(
                preset.name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${preset.volumes.values.where((v) => v > 0).length} sounds',
                style: TextStyle(
                  fontSize: 11,
                  color: accentColor.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NowPlayingBar extends StatelessWidget {
  final bool isDark;
  final MixerProvider mixer;

  const _NowPlayingBar({required this.isDark, required this.mixer});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [
              const Color(0xFF7C4DFF).withValues(alpha: isDark ? 0.18 : 0.10),
              const Color(0xFF7C4DFF).withValues(alpha: isDark ? 0.08 : 0.05),
            ],
          ),
          border: Border.all(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            // Pulsing dot
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF7C4DFF),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Now Playing',
                  style: TextStyle(
                    fontSize: 11,
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  '${mixer.activeCount} sound${mixer.activeCount == 1 ? '' : 's'} active',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => context.read<MixerProvider>().stopAll(),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF4757)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF4757).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Row(
                  children: [
                    Icon(Icons.stop_rounded, size: 15, color: Colors.white),
                    SizedBox(width: 5),
                    Text(
                      'Stop All',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Shared dialog — called from both PresetsScreen and MixerScreen
void showSaveMixDialog({
  required BuildContext context,
  required bool isDark,
  required MixerProvider mixer,
}) {
  final nameController = TextEditingController();
  String selectedEmoji = '🎵';
  String? errorText;
  const emojis = ['🎵', '🌙', '☀️', '🎯', '🌿', '🔥', '🌊', '☕', '🕯️', '🌅'];

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E2140) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Save Current Mix',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              children: emojis.map((e) {
                final sel = e == selectedEmoji;
                return GestureDetector(
                  onTap: () => setDialogState(() => selectedEmoji = e),
                  child: Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: sel
                          ? const Color(0xFF7C4DFF).withValues(alpha: 0.2)
                          : (isDark
                              ? Colors.white.withValues(alpha: 0.06)
                              : Colors.black.withValues(alpha: 0.04)),
                      border: sel
                          ? Border.all(
                              color: const Color(0xFF7C4DFF), width: 1.5)
                          : null,
                    ),
                    child: Center(
                      child: Text(e, style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              autofocus: true,
              onChanged: (_) {
                if (errorText != null) setDialogState(() => errorText = null);
              },
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'Give this mix a name…',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.black.withValues(alpha: 0.04),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                errorText: errorText,
                errorStyle: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              final name = nameController.text.trim();
              if (name.isEmpty) {
                setDialogState(() => errorText = 'Please enter a name.');
                return;
              }
              final error = await context.read<PresetsProvider>().savePreset(
                    name,
                    selectedEmoji,
                    mixer.currentMix,
                  );
              if (error != null) {
                setDialogState(() => errorText = error);
                return;
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text(
              'Save',
              style: TextStyle(
                color: Color(0xFF7C4DFF),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
