import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/core/l10n/qaida_localized_extensions.dart";
import "package:quran_learning/src/core/theme/app_colors.dart";
import "package:quran_learning/src/core/widgets/mushaf_widgets.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_state.dart";

/// Teacher / Qari Voice Studio Recorder Sheet.
/// Supports instant 100% local offline saving AND optional Cloudflare R2 publishing.
class AdminAudioUploadSheet extends StatefulWidget {
  final String trackId;
  final String lessonId;
  final List<QaidaItem> allItems;
  final int initialIndex;
  final Map<String, QaidaAudioEntry> manifest;
  final VoidCallback onUploadSuccess;

  const AdminAudioUploadSheet({
    super.key,
    required this.trackId,
    required this.lessonId,
    required this.allItems,
    required this.initialIndex,
    required this.manifest,
    required this.onUploadSuccess,
  });

  static Future<void> show({
    required BuildContext context,
    required QaidaAdminCubit adminCubit,
    required String trackId,
    required String lessonId,
    required List<QaidaItem> allItems,
    required int initialIndex,
    required Map<String, QaidaAudioEntry> manifest,
    required VoidCallback onUploadSuccess,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: adminCubit,
        child: AdminAudioUploadSheet(
          trackId: trackId,
          lessonId: lessonId,
          allItems: allItems,
          initialIndex: initialIndex,
          manifest: manifest,
          onUploadSuccess: onUploadSuccess,
        ),
      ),
    );
  }

  @override
  State<AdminAudioUploadSheet> createState() => _AdminAudioUploadSheetState();
}

class _AdminAudioUploadSheetState extends State<AdminAudioUploadSheet> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.allItems.length - 1);
  }

  void _goToPrevious(QaidaAdminCubit cubit) {
    if (_currentIndex > 0) {
      cubit.clearSelectedFile();
      cubit.cancelRecording();
      setState(() => _currentIndex--);
    }
  }

  void _goToNext(QaidaAdminCubit cubit) {
    if (_currentIndex < widget.allItems.length - 1) {
      cubit.clearSelectedFile();
      cubit.cancelRecording();
      setState(() => _currentIndex++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final item = widget.allItems[_currentIndex];
    final liveAudio = widget.manifest[item.itemId];
    final currentAudioUrl = liveAudio?.url;
    final currentVersion = liveAudio?.version ?? 0;
    final hint = item.localizedHint(l10n);

    return Container(
      decoration: BoxDecoration(
        color: p.paper,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: BlocConsumer<QaidaAdminCubit, QaidaAdminState>(
        listener: (context, state) {
          if (state.successMessage != null && !state.isUploading) {
            widget.onUploadSuccess();
          }
        },
        builder: (context, state) {
          final cubit = context.read<QaidaAdminCubit>();
          final file = state.selectedAudioFile;

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const Gap(14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: p.goldSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      FluentIcons.mic_sparkle_24_regular,
                      color: p.gold,
                      size: 20,
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.ustadQariVoiceStudio,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: p.ink,
                          ),
                        ),
                        Text(
                          l10n.itemCounterId(
                            _currentIndex + 1,
                            widget.allItems.length,
                            item.itemId,
                          ),
                          style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed:
                        _currentIndex > 0 ? () => _goToPrevious(cubit) : null,
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 16),
                    tooltip: l10n.previous,
                  ),
                  IconButton(
                    onPressed: _currentIndex < widget.allItems.length - 1
                        ? () => _goToNext(cubit)
                        : null,
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    tooltip: l10n.next,
                  ),
                ],
              ),
              const Gap(14),
              MushafCard(
                backgroundColor: p.recessed.withValues(alpha: 0.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  children: [
                    Text(
                      item.arabicIndopak,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontFamily: "IndopakNastaleeq",
                        fontSize: 40,
                        height: 1.4,
                        color: p.ink,
                      ),
                    ),
                    const Gap(6),
                    Text(
                      l10n.isBangla
                          ? "${item.transliterationBn} · ${item.transliterationEn}"
                          : item.transliterationEn,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: p.emerald,
                      ),
                    ),
                    if (hint != null && hint.isNotEmpty) ...[
                      const Gap(6),
                      Text(
                        hint,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11.5, color: p.mutedInk),
                      ),
                    ],
                  ],
                ),
              ),
              const Gap(12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: (currentAudioUrl != null ? p.success : p.warning)
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (currentAudioUrl != null ? p.success : p.warning)
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      currentAudioUrl != null
                          ? FluentIcons.checkmark_circle_16_filled
                          : FluentIcons.info_16_regular,
                      size: 16,
                      color: currentAudioUrl != null ? p.success : p.warning,
                    ),
                    const Gap(8),
                    Expanded(
                      child: Text(
                        currentAudioUrl != null
                            ? (currentAudioUrl.startsWith("file://")
                                ? l10n.offlineLocalRecSaved
                                : l10n.audioReadyVersion(currentVersion))
                            : l10n.noAudioRecordedYet,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color:
                              currentAudioUrl != null ? p.success : p.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(14),
              if (state.isRecording) ...[
                MushafCard(
                  backgroundColor: p.danger.withValues(alpha: 0.08),
                  accentColor: p.danger,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 14,
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.recordingTimer(
                          state.recordingDuration.toString().padLeft(2, '0'),
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          color: p.danger,
                        ),
                      ),
                      const Gap(12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: cubit.cancelRecording,
                            icon: const Icon(Icons.close_rounded, size: 17),
                            label: Text(l10n.cancel),
                          ),
                          const Gap(12),
                          FilledButton.icon(
                            onPressed: cubit.stopRecording,
                            style: FilledButton.styleFrom(
                              backgroundColor: p.danger,
                            ),
                            icon: const Icon(Icons.stop_rounded, size: 18),
                            label: Text(l10n.recordingComplete),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else if (file != null) ...[
                MushafCard(
                  padding: const EdgeInsets.all(12),
                  isActive: true,
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: state.isUploading
                            ? null
                            : cubit.togglePreviewPlayback,
                        icon: Icon(
                          state.isPreviewPlaying
                              ? FluentIcons.pause_20_filled
                              : FluentIcons.play_20_filled,
                        ),
                      ),
                      const Gap(10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              file.uri.pathSegments.last,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: p.ink,
                              ),
                            ),
                            Text(
                              l10n.readyFileSize(
                                (file.lengthSync() / 1024).toStringAsFixed(1),
                              ),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: p.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed:
                            state.isUploading ? null : cubit.clearSelectedFile,
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        tooltip: l10n.reRecord,
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: FilledButton.icon(
                        onPressed:
                            state.isUploading ? null : cubit.startRecording,
                        style: FilledButton.styleFrom(
                          backgroundColor: p.danger,
                        ),
                        icon: const Icon(FluentIcons.mic_24_filled, size: 19),
                        label: Text(l10n.recordNow),
                      ),
                    ),
                    const Gap(8),
                    Expanded(
                      flex: 4,
                      child: OutlinedButton.icon(
                        onPressed:
                            state.isUploading ? null : cubit.pickAudioFile,
                        icon: const Icon(
                          FluentIcons.folder_open_20_regular,
                          size: 18,
                        ),
                        label: Text(l10n.fileBtn),
                      ),
                    ),
                  ],
                ),
              ],
              if (state.errorMessage != null) ...[
                const Gap(8),
                Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.danger, fontSize: 12),
                ),
              ],
              if (state.successMessage != null) ...[
                const Gap(8),
                Text(
                  state.successMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: p.success,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
              const Gap(14),
              if (state.isUploading)
                Column(
                  children: [
                    LinearProgressIndicator(
                      value:
                          state.uploadProgress > 0 ? state.uploadProgress : null,
                      borderRadius: BorderRadius.circular(8),
                      color: p.emerald,
                    ),
                    const Gap(6),
                    Text(
                      l10n.savingPercent((state.uploadProgress * 100).toInt()),
                      style: TextStyle(fontSize: 12, color: p.mutedInk),
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: file == null
                            ? null
                            : () => cubit.saveLocalAudio(
                                  trackId: widget.trackId,
                                  lessonId: widget.lessonId,
                                  itemId: item.itemId,
                                ),
                        icon: const Icon(
                          FluentIcons.save_20_filled,
                          size: 18,
                        ),
                        label: Text(l10n.saveOffline),
                      ),
                    ),
                    const Gap(8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: file == null
                            ? null
                            : () => cubit.uploadAudio(
                                  trackId: widget.trackId,
                                  lessonId: widget.lessonId,
                                  itemId: item.itemId,
                                ),
                        icon: const Icon(
                          FluentIcons.cloud_arrow_up_20_regular,
                          size: 18,
                        ),
                        label: Text(l10n.uploadToCloud),
                      ),
                    ),
                  ],
                ),
              const Gap(8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed:
                        _currentIndex > 0 ? () => _goToPrevious(cubit) : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    label: Text(l10n.prevItem),
                  ),
                  TextButton.icon(
                    onPressed: _currentIndex < widget.allItems.length - 1
                        ? () => _goToNext(cubit)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    label: Text(l10n.nextItem),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
