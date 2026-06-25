import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sound_mixer/main.dart';
import 'package:sound_mixer/providers/mixer_provider.dart';
import 'package:sound_mixer/providers/presets_provider.dart';
import 'package:sound_mixer/providers/theme_provider.dart';
import 'package:sound_mixer/providers/timer_provider.dart';
import 'package:sound_mixer/screens/main_screen.dart';

void main() {
  testWidgets('MainScreen renders', (WidgetTester tester) async {
    await tester.pumpWidget(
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
    await tester.pump();
    expect(find.byType(MainScreen), findsOneWidget);
  });
}
