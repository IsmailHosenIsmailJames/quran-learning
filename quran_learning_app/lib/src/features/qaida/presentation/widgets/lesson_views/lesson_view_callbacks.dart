import "package:material_ui/material_ui.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/student_profile.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_lesson_state.dart";

/// Unified configuration passed to all 5 modular Mushaf lesson views.
class LessonViewConfig {
  final QaidaLesson lesson;
  final QaidaLessonState state;
  final QaidaLessonCubit cubit;
  final QaidaAdminCubit adminCubit;
  final bool isStudioMode;
  final bool showMissingOnly;
  final StudentProfile? activeStudent;
  final void Function(QaidaItem item) onItemTap;
  final void Function(QaidaItem item) onItemLongPress;
  final void Function(QaidaItem item) onAdminRecordTap;
  final void Function(QaidaItem item, bool mastered)? onMarkStudentItem;
  final List<Widget> topSlivers;

  const LessonViewConfig({
    required this.lesson,
    required this.state,
    required this.cubit,
    required this.adminCubit,
    required this.isStudioMode,
    required this.showMissingOnly,
    this.activeStudent,
    required this.onItemTap,
    required this.onItemLongPress,
    required this.onAdminRecordTap,
    this.onMarkStudentItem,
    this.topSlivers = const [],
  });

  List<QaidaItem> get visibleItems {
    if (isStudioMode && showMissingOnly) {
      return lesson.items
          .where((i) => state.manifest[i.itemId]?.url == null)
          .toList();
    }
    return lesson.items;
  }

  /// Helper to render a subtle studio audio status dot or student mastery dot.
  bool? studentMasteryFor(QaidaItem item) {
    final s = activeStudent;
    if (s == null) return null;
    final key = "${lesson.lessonId}::${item.itemId}";
    if (s.masteredItemIds.contains(key)) return true;
    if (s.revisionItemIds.contains(key)) return false;
    return null;
  }
}

/// Shared FilterChip strip for lesson categories and inline compact actions.
class LessonFilterStrip extends StatelessWidget {
  final List<({String id, String label, Color? accent})> filters;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const LessonFilterStrip({
    super.key,
    required this.filters,
    required this.selectedId,
    required this.onSelected,
    this.leading,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(16, 6, 16, 4),
  });

  /// Returns `true` only when [distinctCategories] splits [items] into
  /// genuine subsets (2+ categories, or 1 tagged subset mixed with untagged items).
  static bool shouldShowCategories(
    List<QaidaItem> items,
    Set<String> distinctCategories,
  ) {
    if (distinctCategories.length >= 2) return true;
    if (distinctCategories.length == 1) {
      return items.any(
        (i) => i.vowelCategory == null || i.vowelCategory!.isEmpty,
      );
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final hasCategories = filters.length > 1;
    if (!hasCategories && leading == null && trailing == null) {
      return const SizedBox.shrink();
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          if (leading != null)
            Padding(
              padding: EdgeInsets.only(
                right: (hasCategories || trailing != null) ? 8 : 0,
              ),
              child: leading!,
            ),
          if (leading != null && hasCategories)
            Container(
              width: 1,
              height: 20,
              margin: const EdgeInsets.only(right: 8),
              color: Theme.of(context).dividerColor.withValues(alpha: 0.45),
            ),
          if (hasCategories)
            ...filters.map((f) {
              final isSelected = f.id == selectedId;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(f.label),
                  selected: isSelected,
                  onSelected: (_) => onSelected(f.id),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              );
            }),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
