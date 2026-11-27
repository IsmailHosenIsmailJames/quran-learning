import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/di/injection.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_state.dart";
import "package:quran_learning/src/features/qaida/presentation/screens/qaida_lesson_screen.dart";
import "package:quran_learning/src/features/qaida/presentation/widgets/add_lesson_item_sheet.dart";

/// Redesigned Teacher / Qari Audio Coverage & Recording Studio supporting
/// both Noorani & Nadiatul tracks.
class QaidaAdminDashboardScreen extends StatelessWidget {
  final List<QaidaTrack> tracks;
  final List<QaidaLesson> allLessons;

  const QaidaAdminDashboardScreen({
    super.key,
    required this.tracks,
    required this.allLessons,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<QaidaAdminCubit>()..loadCoverageStats(allLessons),
      child: _QaidaAdminDashboardView(tracks: tracks, allLessons: allLessons),
    );
  }
}

class _QaidaAdminDashboardView extends StatefulWidget {
  final List<QaidaTrack> tracks;
  final List<QaidaLesson> allLessons;

  const _QaidaAdminDashboardView({
    required this.tracks,
    required this.allLessons,
  });

  @override
  State<_QaidaAdminDashboardView> createState() =>
      _QaidaAdminDashboardViewState();
}

class _QaidaAdminDashboardViewState extends State<_QaidaAdminDashboardView> {
  String _selectedTrackId = "noorani";

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text("ক্বারী অডিও স্টুডিও"),
      ),
      body: BlocBuilder<QaidaAdminCubit, QaidaAdminState>(
        builder: (context, state) {
          final filteredLessons = widget.allLessons
              .where((l) => l.trackId == _selectedTrackId)
              .toList();

          int trackTotal = 0;
          int trackUploaded = 0;
          for (final l in filteredLessons) {
            trackTotal += l.items.length;
            trackUploaded += state.lessonCoverageMap[l.lessonId] ?? 0;
          }
          final percent =
              trackTotal > 0 ? (trackUploaded / trackTotal).clamp(0.0, 1.0) : 0.0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text("নূরানী কায়দা")),
                      selected: _selectedTrackId == "noorani",
                      onSelected: (_) {
                        setState(() => _selectedTrackId = "noorani");
                        context.read<QaidaAdminCubit>().loadCoverageStats(
                              widget.allLessons,
                              trackId: "noorani",
                            );
                      },
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text("নাদিয়াতুল কায়দা")),
                      selected: _selectedTrackId == "nadiatul",
                      onSelected: (_) {
                        setState(() => _selectedTrackId = "nadiatul");
                        context.read<QaidaAdminCubit>().loadCoverageStats(
                              widget.allLessons,
                              trackId: "nadiatul",
                            );
                      },
                    ),
                  ),
                ],
              ),
              const Gap(14),
              MushafCard(
                backgroundColor: p.emeraldSoft.withValues(alpha: 0.65),
                accentColor: p.emerald,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          FluentIcons.mic_sparkle_24_filled,
                          color: p.emerald,
                        ),
                        const Gap(8),
                        Text(
                          "অডিও কভারেজ",
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15.5,
                            color: p.ink,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "${BanglaNumeralHelper.toBanglaDigits((percent * 100).round())}%",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: p.emerald,
                          ),
                        ),
                      ],
                    ),
                    const Gap(12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: percent,
                        minHeight: 8,
                        backgroundColor: p.paper,
                        valueColor: AlwaysStoppedAnimation<Color>(p.emerald),
                      ),
                    ),
                    const Gap(8),
                    Text(
                      "${BanglaNumeralHelper.toBanglaDigits(trackUploaded)} / ${BanglaNumeralHelper.toBanglaDigits(trackTotal)}টি হরফে অডিও যুক্ত আছে",
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: p.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(20),
              SectionHeader(
                title:
                    "অধ্যায়সমূহ (${BanglaNumeralHelper.toBanglaDigits(filteredLessons.length)}টি)",
                padding: EdgeInsets.zero,
              ),
              const Gap(10),
              ...filteredLessons.map((lesson) {
                final totalItems = lesson.items.length;
                final uploadedCount =
                    state.lessonCoverageMap[lesson.lessonId] ?? 0;
                final customCount =
                    state.lessonCustomItemCounts[lesson.lessonId] ?? 0;
                final isComplete =
                    totalItems > 0 && uploadedCount >= totalItems;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: MushafCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        AyahMedallion(
                          number: lesson.order,
                          size: 40,
                          isCompleted: isComplete,
                        ),
                        const Gap(12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lesson.titleBn,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: p.ink,
                                ),
                              ),
                              const Gap(2),
                              Text(
                                "${BanglaNumeralHelper.toBanglaDigits(uploadedCount)} / ${BanglaNumeralHelper.toBanglaDigits(totalItems)} অডিও সম্পন্ন",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isComplete ? p.success : p.mutedInk,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (customCount > 0)
                                Text(
                                  "${BanglaNumeralHelper.toBanglaDigits(customCount)}টি কাস্টম শব্দ",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: p.gold,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            FluentIcons.add_circle_20_regular,
                            color: p.gold,
                          ),
                          onPressed: () {
                            AddLessonItemSheet.show(
                              context: context,
                              trackId: lesson.trackId,
                              lesson: lesson,
                              onItemSaved: () => context
                                  .read<QaidaAdminCubit>()
                                  .loadCoverageStats(
                                    widget.allLessons,
                                    trackId: _selectedTrackId,
                                  ),
                            );
                          },
                        ),
                        FilledButton.tonal(
                          onPressed: () {
                            Navigator.of(context)
                                .push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        QaidaLessonScreen(lesson: lesson),
                                  ),
                                )
                                .then((_) {
                              if (context.mounted) {
                                context
                                    .read<QaidaAdminCubit>()
                                    .loadCoverageStats(
                                      widget.allLessons,
                                      trackId: _selectedTrackId,
                                    );
                              }
                            });
                          },
                          child: const Text("খুলুন"),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
