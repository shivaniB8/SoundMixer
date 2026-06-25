import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sound_mixer/providers/theme_provider.dart';
import 'package:sound_mixer/screens/mixer_screen.dart';
import 'package:sound_mixer/screens/presets_screen.dart';
import 'package:sound_mixer/screens/timer_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  int _index = 0;
  late AnimationController _themeController;
  late Animation<double> _overlayOpacity;
  bool _prevIsDark = true;

  @override
  void initState() {
    super.initState();
    _themeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _overlayOpacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.85), weight: 35),
      TweenSequenceItem(tween: Tween(begin: 0.85, end: 0.0), weight: 65),
    ]).animate(_themeController);
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeProvider>().isDark;

    if (isDark != _prevIsDark) {
      _prevIsDark = isDark;
      _themeController.forward(from: 0.0);
    }

    final bgColors = isDark
        ? const [Color(0xFF0D0F1A), Color(0xFF131629), Color(0xFF0A0D1C)]
        : const [Color(0xFFF0F4FF), Color(0xFFE8EFFA), Color(0xFFF5F0FF)];

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: bgColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: SafeArea(
              child: IndexedStack(
                index: _index,
                children: const [
                  MixerScreen(),
                  PresetsScreen(),
                  TimerScreen(),
                ],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _overlayOpacity,
            builder: (_, __) => IgnorePointer(
              child: Container(
                color: (isDark ? Colors.black : Colors.white)
                    .withValues(alpha: _overlayOpacity.value),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        index: _index,
        isDark: isDark,
        onTap: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final bool isDark;
  final ValueChanged<int> onTap;

  const _BottomNav({
    required this.index,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64 + MediaQuery.of(context).padding.bottom,
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0D0F1A) : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.07)
                : Colors.black.withValues(alpha: 0.07),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.tune_rounded,
            label: 'Mixer',
            active: index == 0,
            isDark: isDark,
            onTap: () => onTap(0),
          ),
          _NavItem(
            icon: Icons.library_music_rounded,
            label: 'Presets',
            active: index == 1,
            isDark: isDark,
            onTap: () => onTap(1),
          ),
          _NavItem(
            icon: Icons.timer_rounded,
            label: 'Timer',
            active: index == 2,
            isDark: isDark,
            onTap: () => onTap(2),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final bool isDark;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = const Color(0xFF7C4DFF);
    final inactiveColor = isDark
        ? Colors.white.withValues(alpha: 0.35)
        : Colors.black.withValues(alpha: 0.35);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: active
                    ? activeColor.withValues(alpha: 0.15)
                    : Colors.transparent,
              ),
              child: Icon(
                icon,
                size: 22,
                color: active ? activeColor : inactiveColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w400,
                color: active ? activeColor : inactiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
