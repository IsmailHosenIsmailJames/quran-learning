import "package:cupertino_ui/cupertino_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:flutter_localizations/flutter_localizations.dart"
    show GlobalWidgetsLocalizations;
import "package:hive_ce_flutter/hive_flutter.dart";
import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/theme/app_theme.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_teacher_local_ds.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/app_shell_screen.dart";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize 100% local Hive CE storage
  await Hive.initFlutter();

  // 2. Configure Dependency Injection
  await configureDependencies();

  // 3. Pre-open all local Hive boxes & load user preferences
  await getIt<QaidaProgressHiveDataSource>().ensureBoxesOpen();
  await getIt<QaidaTeacherLocalDataSource>().ensureBoxesOpen();
  await getIt<AppPreferencesCubit>().load();

  runApp(const QuranLearningApp());
}

class QuranLearningApp extends StatelessWidget {
  const QuranLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: getIt<AppPreferencesCubit>(),
      child: BlocBuilder<AppPreferencesCubit, AppPreferencesState>(
        builder: (context, prefs) {
          return MaterialApp(
            onGenerateTitle: (ctx) => ctx.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            locale: prefs.locale,
            theme: AppTheme.light(isBangla: prefs.isBangla),
            darkTheme: AppTheme.dark(isBangla: prefs.isBangla),
            themeMode: prefs.themeMode,
            localizationsDelegates: const [
              AppStrings.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale("en", "US"),
              Locale("bn", "BD"),
            ],
            home: const AppShellScreen(),
          );
        },
      ),
    );
  }
}
