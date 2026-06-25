import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sound_mixer/providers/mixer_provider.dart';
import 'package:sound_mixer/providers/presets_provider.dart';
import 'package:sound_mixer/providers/theme_provider.dart';
import 'package:sound_mixer/providers/timer_provider.dart';
import 'package:sound_mixer/screens/main_screen.dart';

void main() {

  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => MixerProvider()),
        ChangeNotifierProvider(create: (_) => PresetsProvider()),
        ChangeNotifierProvider(create: (_) => TimerProvider()),
      ],
      child: const SoundMixerApp(),
    ),
  );
}

class SoundMixerApp extends StatelessWidget {
  const SoundMixerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeProvider>().themeMode;
    return MaterialApp(
      title: 'Noava',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      home: const MainScreen(),
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0D0F1A),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF7C4DFF),
        surface: Color(0xFF131629),
      ),
      fontFamily: 'Roboto',
      sliderTheme: const SliderThemeData(
        trackHeight: 2.5,
      ),
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF0F4FF),
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF7C4DFF),
        surface: Color(0xFFFFFFFF),
      ),
      fontFamily: 'Roboto',
      sliderTheme: const SliderThemeData(
        trackHeight: 2.5,
      ),
    );
  }
}
