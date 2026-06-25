import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sound_mixer/models/sound_track.dart';
import 'package:sound_mixer/providers/mixer_provider.dart';
import 'package:sound_mixer/widgets/waveform_widget.dart';

class SoundCard extends StatelessWidget {
  final SoundTrack track;

  const SoundCard({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    final mixer = context.watch<MixerProvider>();
    final active = mixer.isPlaying(track.id);
    final vol = mixer.volume(track.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: isDark
            ? (active ? const Color(0xFF1E2140) : const Color(0xFF151829))
            : (active ? Colors.white : const Color(0xFFF5F5F5)),
        border: Border.all(
          color: active ? track.color.withValues(alpha: 0.7) : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: active
            ? [
                BoxShadow(
                  color: track.color.withValues(alpha: 0.35),
                  blurRadius: 18,
                  spreadRadius: 2,
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () async {
            try {
              await context.read<MixerProvider>().toggleSound(track);
            } catch (_) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Audio file for "${track.name}" not found.\nAdd ${track.assetPath} to play.',
                    ),
                    backgroundColor: Colors.red.shade700,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      track.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    const Spacer(),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: active ? track.color : Colors.transparent,
                        border: Border.all(
                          color: active ? track.color : Colors.grey.withValues(alpha: 0.4),
                          width: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      track.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.3,
                        color: active
                            ? (isDark ? Colors.white : Colors.black87)
                            : (isDark ? Colors.white60 : Colors.black45),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(vol * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: active
                            ? track.color
                            : (isDark
                                ? Colors.white30
                                : Colors.black26),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                WaveformWidget(isActive: active, color: track.color),
                const SizedBox(height: 10),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2.5,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                    activeTrackColor: active ? track.color : Colors.grey.withValues(alpha: 0.4),
                    inactiveTrackColor: Colors.grey.withValues(alpha: 0.2),
                    thumbColor: active ? track.color : Colors.grey.withValues(alpha: 0.5),
                    overlayColor: track.color.withValues(alpha: 0.15),
                  ),
                  child: Slider(
                    value: vol,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (v) => context.read<MixerProvider>().setVolume(track.id, v),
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
