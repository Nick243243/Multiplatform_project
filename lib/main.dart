import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/local_database.dart';
import 'router.dart';
import 'state/account_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ProviderScope(overrides: [
    databaseFactoryProvider
        .overrideWithValue((path) => LocalDatabase(path: path)),
  ], child: const FocusQuest()));
}

class FocusQuest extends ConsumerWidget {
  const FocusQuest({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const ink = Color(0xff163d34);
    const green = Color(0xff12614e);
    const paper = Color(0xfff7f7f0);
    final scheme = ColorScheme.fromSeed(seedColor: green).copyWith(
        primary: green,
        onSurface: ink,
        surface: paper,
        secondaryContainer: const Color(0xffd5ecdc));
    final theme =
        ThemeData(colorScheme: scheme, scaffoldBackgroundColor: paper);
    return MaterialApp.router(
      title: 'FocusQuest',
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      theme: theme.copyWith(
        textTheme: theme.textTheme.copyWith(
          headlineLarge: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 32,
              color: ink,
              letterSpacing: -1),
          titleLarge: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 21, color: ink),
          titleMedium: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 17, color: ink),
        ),
        cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xffdfe6dc)))),
        filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        )),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
