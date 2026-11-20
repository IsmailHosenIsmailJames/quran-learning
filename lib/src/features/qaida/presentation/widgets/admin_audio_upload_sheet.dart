import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_item.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_cubit.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_state.dart";
import "package:fluentui_system_icons/fluentui_system_icons.dart";
import "package:flutter/material.dart";
import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:gap/gap.dart";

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
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final item = widget.allItems[_currentIndex];
    final liveAudio = widget.manifest[item.itemId];
    final currentAudioUrl = liveAudio?.url;
    final currentVersion = liveAudio?.version ?? 0;

    return Container(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
              // Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: theme.dividerColor.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const Gap(14),

              // Top Bar with Item Navigation
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      FluentIcons.mic_sparkle_24_regular,
                      color: primaryColor,
                      size: 20,
                    ),
                  ),
                  const Gap(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "হাফেজ ক্বারী স্টুডিও (Creator)",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          "আইটেম ${_currentIndex + 1}/${widget.allItems.length} • ${item.itemId}",
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Prev / Next Mini Controls
                  IconButton(
                    onPressed: _currentIndex > 0
                        ? () => _goToPrevious(cubit)
                        : null,
                    icon: const Icon(Icons.arrow_back_ios_rounded, size: 16),
                    tooltip: "পূর্ববর্তী",
                  ),
                  IconButton(
                    onPressed: _currentIndex < widget.allItems.length - 1
                        ? () => _goToNext(cubit)
                        : null,
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    tooltip: "পরবর্তী",
                  ),
                ],
              ),

              const Gap(14),

              // Central Letter Presentation Card
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: primaryColor.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  children: [
                    // Large Arabic Script
                    Text(
                      item.arabicIndopak,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        fontFamily: "IndopakNastaleeq",
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                      ),
                    ),
                    const Gap(6),
                    // Transliterations
                    Text(
                      "${item.transliterationBn}  •  ${item.transliterationEn}",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                      ),
                    ),

                    // Special Guidance / Makhraj / Breakdown
                    if (item.breakdownComponents != null &&
                        item.breakdownComponents!.isNotEmpty) ...[
                      const Gap(8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            "হরফ বিভাজন: ",
                            style: TextStyle(fontSize: 11.5, color: Colors.grey),
                          ),
                          ...item.breakdownComponents!.map(
                            (c) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                c,
                                style: TextStyle(
                                  fontFamily: "IndopakNastaleeq",
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],

                    if (item.hintBn != null) ...[
                      const Gap(6),
                      Text(
                        item.hintBn!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.amber.shade900,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const Gap(12),

              // Live Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: currentAudioUrl != null
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: currentAudioUrl != null
                        ? Colors.green.withValues(alpha: 0.3)
                        : Colors.orange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      currentAudioUrl != null
                          ? Icons.check_circle_outline
                          : Icons.info_outline,
                      size: 16,
                      color: currentAudioUrl != null ? Colors.green : Colors.orange,
                    ),
                    const Gap(8),
                    Expanded(
                      child: Text(
                        currentAudioUrl != null
                            ? "অডিও লাইভ আছে (v$currentVersion)"
                            : "এখনো অডিও রেকর্ড/আপলোড করা হয়নি",
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: currentAudioUrl != null
                              ? Colors.green.shade800
                              : Colors.orange.shade800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Gap(14),

              // ─── Recording & File Input Section ──────────────────────────
              if (state.isRecording) ...[
                // Active Recording View
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                          )
                              .animate(onPlay: (c) => c.repeat(reverse: true))
                              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.3, 1.3), duration: 600.ms),
                          const Gap(10),
                          Text(
                            "ভয়েস রেকর্ড হচ্ছে... 00:${state.recordingDuration.toString().padLeft(2, '0')}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const Gap(14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          OutlinedButton.icon(
                            onPressed: cubit.cancelRecording,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text("বাতিল"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.grey.shade700,
                            ),
                          ),
                          const Gap(14),
                          FilledButton.icon(
                            onPressed: cubit.stopRecording,
                            icon: const Icon(Icons.stop_rounded, size: 20),
                            label: const Text("রেকর্ডিং সম্পন্ন করুন"),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else if (file != null) ...[
                // Recorded / Picked File Ready for Preview
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: primaryColor.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: state.isUploading
                            ? null
                            : () => cubit.togglePreviewPlayback(),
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
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            Text(
                              "রেকর্ডিং প্রস্তুত • ${(file.lengthSync() / 1024).toStringAsFixed(1)} KB",
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: state.isUploading
                            ? null
                            : () => cubit.clearSelectedFile(),
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        tooltip: "পুনরায় রেকর্ড করুন",
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Dual Action Buttons: In-App Voice Record OR File Pick
                Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: FilledButton.icon(
                        onPressed: state.isUploading
                            ? null
                            : () => cubit.startRecording(),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.red.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(FluentIcons.mic_24_filled),
                        label: const Text(
                          "এখনই রেকর্ড করুন",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const Gap(8),
                    Expanded(
                      flex: 4,
                      child: OutlinedButton.icon(
                        onPressed: state.isUploading
                            ? null
                            : () => cubit.pickAudioFile(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(FluentIcons.folder_open_20_regular, size: 18),
                        label: const Text(
                          "ফাইল বেছে নিন",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              if (state.errorMessage != null) ...[
                const Gap(8),
                Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],

              if (state.successMessage != null) ...[
                const Gap(8),
                Text(
                  state.successMessage!,
                  style: TextStyle(
                    color: Colors.green.shade800,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              const Gap(14),

              // Upload Action or Advance Button
              if (state.isUploading) ...[
                Column(
                  children: [
                    LinearProgressIndicator(
                      value: state.uploadProgress > 0 ? state.uploadProgress : null,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const Gap(6),
                    Text(
                      "আপলোড হচ্ছে... ${(state.uploadProgress * 100).toInt()}%",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                FilledButton.icon(
                  onPressed: file == null
                      ? null
                      : () => cubit.uploadAudio(
                            trackId: widget.trackId,
                            lessonId: widget.lessonId,
                            itemId: item.itemId,
                          ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(FluentIcons.cloud_arrow_up_24_filled),
                  label: Text(
                    currentAudioUrl != null
                        ? "নতুন ভার্সনে আপডেট করুন (v${currentVersion + 1})"
                        : "আপলোড ও লাইভ করুন",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],

              const Gap(10),

              // Bottom Quick Next / Finish Navigation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: _currentIndex > 0
                        ? () => _goToPrevious(cubit)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    label: const Text("পূর্ববর্তী হরফ"),
                  ),
                  TextButton.icon(
                    onPressed: _currentIndex < widget.allItems.length - 1
                        ? () => _goToNext(cubit)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    label: const Text("পরবর্তী হরফ"),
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
