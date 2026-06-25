import 'package:flutter/material.dart';

class EqualizerWidget extends StatefulWidget {
  final bool isActive;
  final Color color;

  const EqualizerWidget({
    super.key,
    required this.isActive,
    required this.color,
  });

  @override
  State<EqualizerWidget> createState() => _EqualizerWidgetState();
}

class _EqualizerWidgetState extends State<EqualizerWidget>
    with TickerProviderStateMixin {
  static const _durations = [380, 560, 460, 680, 420];
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(5, (i) {
      return AnimationController(
        vsync: this,
        duration: Duration(milliseconds: _durations[i]),
      );
    });
    _animations = _controllers.map((c) {
      return Tween<double>(begin: 0.1, end: 1.0).animate(
        CurvedAnimation(parent: c, curve: Curves.easeInOut),
      );
    }).toList();

    if (widget.isActive) _startAnimations();
  }

  void _startAnimations() {
    for (int i = 0; i < _controllers.length; i++) {
      Future.delayed(Duration(milliseconds: i * 60), () {
        if (mounted) _controllers[i].repeat(reverse: true);
      });
    }
  }

  void _stopAnimations() {
    for (int i = 0; i < _controllers.length; i++) {
      _controllers[i].animateTo(0.15, duration: const Duration(milliseconds: 300));
    }
  }

  @override
  void didUpdateWidget(EqualizerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive != oldWidget.isActive) {
      if (widget.isActive) {
        _startAnimations();
      } else {
        _stopAnimations();
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(5, (i) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: AnimatedBuilder(
              animation: _animations[i],
              builder: (_, __) {
                return Container(
                  width: 3,
                  height: 24 * _animations[i].value,
                  decoration: BoxDecoration(
                    color: widget.isActive
                        ? widget.color
                        : widget.color.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}
