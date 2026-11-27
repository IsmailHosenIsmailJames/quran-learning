import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/app_preferences_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/makhraj_atlas_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/practice_hub_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_home_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/settings_and_audio_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/teacher_students_screen.dart";

/// 4-Tab Application Shell adapting seamlessly between Learner Mode & Teacher Mode,
/// and switching to a NavigationRail + centered max-width layout on wide viewports.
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
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 840;
    final isExtended = width >= 1120;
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

    final secondLabel = isTeacherMode ? "শিক্ষার্থী" : "অনুশীলন";
    final secondIcon = isTeacherMode
        ? FluentIcons.people_community_24_regular
        : FluentIcons.pen_sparkle_24_regular;
    final secondSelectedIcon = isTeacherMode
        ? FluentIcons.people_community_24_filled
        : FluentIcons.pen_sparkle_24_filled;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _selectedIndex,
              extended: isExtended,
              backgroundColor: p.paper,
              indicatorColor: p.emeraldSoft,
              selectedIconTheme: IconThemeData(color: p.emerald, size: 22),
              unselectedIconTheme: IconThemeData(color: p.mutedInk, size: 22),
              selectedLabelTextStyle: TextStyle(
                color: p.emerald,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              unselectedLabelTextStyle: TextStyle(
                color: p.mutedInk,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
              onDestinationSelected: (idx) =>
                  setState(() => _selectedIndex = idx),
              labelType: isExtended
                  ? NavigationRailLabelType.none
                  : NavigationRailLabelType.all,
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(FluentIcons.book_open_24_regular),
                  selectedIcon: Icon(FluentIcons.book_open_24_filled),
                  label: Text("পাঠ"),
                ),
                NavigationRailDestination(
                  icon: Icon(secondIcon),
                  selectedIcon: Icon(secondSelectedIcon),
                  label: Text(secondLabel),
                ),
                const NavigationRailDestination(
                  icon: Icon(FluentIcons.sound_wave_circle_24_regular),
                  selectedIcon: Icon(FluentIcons.sound_wave_circle_24_filled),
                  label: Text("মাখরাজ"),
                ),
                const NavigationRailDestination(
                  icon: Icon(FluentIcons.settings_24_regular),
                  selectedIcon: Icon(FluentIcons.settings_24_filled),
                  label: Text("অডিও ও সেটিংস"),
                ),
              ],
            ),
            VerticalDivider(width: 1, thickness: 1, color: p.border),
            Expanded(
              child: ResponsiveCenter(
                maxWidth: 920,
                child: IndexedStack(
                  index: _selectedIndex,
                  children: pages,
                ),
              ),
            ),
          ],
        ),
      );
    }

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
              icon: Icon(secondIcon),
              selectedIcon: Icon(secondSelectedIcon),
              label: secondLabel,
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
