import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sound_mixer/models/sound_track.dart';
import 'package:sound_mixer/providers/mixer_provider.dart';
import 'package:sound_mixer/providers/theme_provider.dart';
import 'package:sound_mixer/providers/timer_provider.dart';
import 'package:sound_mixer/screens/presets_screen.dart' show showSaveMixDialog;
import 'package:sound_mixer/widgets/sound_card.dart';

class MixerScreen extends StatelessWidget {
  const MixerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;
    final mixer = context.watch<MixerProvider>();
    final anyPlaying = mixer.activeCount > 0;

    final timer = context.watch<TimerProvider>();

    return Column(
      children: [
        _MixerHeader(isDark: isDark, activeCount: mixer.activeCount),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.82,
            ),
            itemCount: kSoundTracks.length,
            itemBuilder: (_, i) => SoundCard(track: kSoundTracks[i]),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: timer.isRunning
              ? _TimerIndicator(timer: timer, isDark: isDark)
              : const SizedBox.shrink(),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          child: anyPlaying
              ? _StopAllBar(isDark: isDark)
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _MixerHeader extends StatelessWidget {
  final bool isDark;
  final int activeCount;

  const _MixerHeader({required this.isDark, required this.activeCount});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();
    final mixer = context.read<MixerProvider>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Sound Mixer',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              Text(
                activeCount > 0
                    ? '$activeCount sound${activeCount == 1 ? '' : 's'} playing'
                    : 'Blend your perfect soundscape',
                style: TextStyle(
                  fontSize: 12,
                  color: activeCount > 0
                      ? const Color(0xFF7C4DFF)
                      : (isDark ? Colors.white38 : Colors.black38),
                  letterSpacing: 0.2,
                  fontWeight:
                      activeCount > 0 ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (activeCount > 0) ...[
            GestureDetector(
              onTap: () => showSaveMixDialog(
                context: context,
                isDark: isDark,
                mixer: mixer,
              ),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF7C4DFF).withValues(alpha: 0.13),
                ),
                child: const Icon(
                  Icons.bookmark_add_outlined,
                  size: 18,
                  color: Color(0xFF7C4DFF),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          _ThemeToggle(
            isDark: isDark,
            onTap: themeProvider.toggle,
          ),
        ],
      ),
    );
  }
}

class _ThemeToggle extends StatelessWidget {
  final bool isDark;
  final VoidCallback onTap;

  const _ThemeToggle({required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 64,
        height: 34,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          color: isDark ? const Color(0xFF1E2140) : const Color(0xFFDDE3F5),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              alignment:
                  isDark ? Alignment.centerLeft : Alignment.centerRight,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark ? const Color(0xFF3D4466) : Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    isDark ? '🌙' : '☀️',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerIndicator extends StatelessWidget {
  final TimerProvider timer;
  final bool isDark;

  const _TimerIndicator({required this.timer, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFF7C4DFF).withValues(alpha: 0.1),
          border: Border.all(
            color: const Color(0xFF7C4DFF).withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.timer_rounded,
                size: 15, color: Color(0xFF7C4DFF)),
            const SizedBox(width: 8),
            const Text(
              'Sleep timer',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF7C4DFF),
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              timer.timeString,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF7C4DFF),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopAllBar extends StatelessWidget {
  final bool isDark;

  const _StopAllBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: GestureDetector(
        onTap: () => context.read<MixerProvider>().stopAll(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: const LinearGradient(
              colors: [Color(0xFFFF6B6B), Color(0xFFFF4757)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF4757).withValues(alpha: 0.35),
                blurRadius: 12,
                spreadRadius: 1,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.stop_circle_outlined, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Stop All',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
