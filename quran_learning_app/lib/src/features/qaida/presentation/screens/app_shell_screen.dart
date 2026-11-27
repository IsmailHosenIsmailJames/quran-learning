import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/makhraj_atlas_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/practice_hub_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_home_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/settings_and_audio_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/teacher_students_screen.dart";

/// 4-Tab Application Shell adapting seamlessly between Learner Mode & Teacher Mode.
class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key});

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isTeacherMode =
        context.watch<AppPreferencesCubit>().state.isTeacherMode;

    final pages = [
      const QaidaHomeScreen(),
      isTeacherMode
          ? const TeacherStudentsScreen()
          : const PracticeHubScreen(),
      const MakhrajAtlasScreen(),
      const SettingsAndAudioScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: p.border, width: 1)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          destinations: [
            const NavigationDestination(
              icon: Icon(FluentIcons.book_open_24_regular),
              selectedIcon: Icon(FluentIcons.book_open_24_filled),
              label: "পাঠ",
            ),
            NavigationDestination(
              icon: Icon(
                isTeacherMode
                    ? FluentIcons.people_community_24_regular
                    : FluentIcons.pen_sparkle_24_regular,
              ),
              selectedIcon: Icon(
                isTeacherMode
                    ? FluentIcons.people_community_24_filled
                    : FluentIcons.pen_sparkle_24_filled,
              ),
              label: isTeacherMode ? "শিক্ষার্থী" : "অনুশীলন",
            ),
            const NavigationDestination(
              icon: Icon(FluentIcons.sound_wave_circle_24_regular),
              selectedIcon: Icon(FluentIcons.sound_wave_circle_24_filled),
              label: "মাখরাজ",
            ),
            const NavigationDestination(
              icon: Icon(FluentIcons.settings_24_regular),
              selectedIcon: Icon(FluentIcons.settings_24_filled),
              label: "অডিও ও সেটিংস",
            ),
          ],
        ),
      ),
    );
  }
}
