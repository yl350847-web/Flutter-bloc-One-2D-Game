import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/storage/app_local_storage.dart';
import '../features/menu/main_menu_page.dart';
import '../features/settings/cubit/settings_cubit.dart';
import '../features/settings/model/desktop_settings.dart';

class StarCoreApp extends StatelessWidget {
  const StarCoreApp({
    super.key,
    required this.storage,
    required this.initialDesktopSettings,
  });

  final AppLocalStorage storage;
  final DesktopSettings initialDesktopSettings;

  @override
  Widget build(BuildContext context) {
    final baseTheme = ThemeData.dark(useMaterial3: true);
    final colorScheme = baseTheme.colorScheme.copyWith(
      primary: const Color(0xFF69D2E7),
      secondary: const Color(0xFFFFC857),
      surface: const Color(0xFF142033),
    );
    final textTheme = baseTheme.textTheme
        .copyWith(
          displayLarge: baseTheme.textTheme.displayLarge?.copyWith(
            fontFamily: 'KenneyFuture',
            fontWeight: FontWeight.w700,
          ),
          displayMedium: baseTheme.textTheme.displayMedium?.copyWith(
            fontFamily: 'KenneyFuture',
            fontWeight: FontWeight.w700,
          ),
          displaySmall: baseTheme.textTheme.displaySmall?.copyWith(
            fontFamily: 'KenneyFuture',
            fontWeight: FontWeight.w700,
          ),
          headlineLarge: baseTheme.textTheme.headlineLarge?.copyWith(
            fontFamily: 'KenneyFuture',
          ),
          headlineMedium: baseTheme.textTheme.headlineMedium?.copyWith(
            fontFamily: 'KenneyFuture',
          ),
          headlineSmall: baseTheme.textTheme.headlineSmall?.copyWith(
            fontFamily: 'KenneyFuture',
          ),
          titleLarge: baseTheme.textTheme.titleLarge?.copyWith(
            fontFamily: 'KenneyFuture',
          ),
          titleMedium: baseTheme.textTheme.titleMedium?.copyWith(
            fontFamily: 'KenneyFuture',
          ),
          titleSmall: baseTheme.textTheme.titleSmall?.copyWith(
            fontFamily: 'KenneyFuture',
          ),
        )
        .apply(
          bodyColor: const Color(0xFFEFF7FF),
          displayColor: const Color(0xFFEFF7FF),
        );

    return RepositoryProvider.value(
      value: storage,
      child: BlocProvider(
        create: (_) => SettingsCubit(
          storage: storage,
          initialSettings: initialDesktopSettings,
        ),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: '星核守护者',
          theme: baseTheme.copyWith(
            scaffoldBackgroundColor: const Color(0xFF08111F),
            colorScheme: colorScheme,
            textTheme: textTheme,
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF69D2E7),
                foregroundColor: const Color(0xFF061018),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontFamily: 'KenneyFuture',
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFF1FAFF),
                textStyle: const TextStyle(fontFamily: 'KenneyFuture'),
                side: const BorderSide(color: Color(0x334F8CB4)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          home: const MainMenuPage(),
        ),
      ),
    );
  }
}
