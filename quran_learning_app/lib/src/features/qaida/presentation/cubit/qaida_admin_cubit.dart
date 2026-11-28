import "dart:async";
import "dart:io";
import "package:file_picker/file_picker.dart";
import "package:flutter/foundation.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:injectable/injectable.dart";
import "package:just_audio/just_audio.dart";
import "package:path_provider/path_provider.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_lesson.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_admin_repository.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/check_qaida_admin_usecase.dart";
import "package:quran_learning/src/features/qaida/domain/usecases/upload_qaida_item_audio_usecase.dart";
import "package:quran_learning/src/features/qaida/presentation/cubit/qaida_admin_state.dart";
import "package:record/record.dart";

@injectable
class QaidaAdminCubit extends Cubit<QaidaAdminState> {
  final CheckQaidaAdminUseCase _checkAdminUseCase;
  final UploadQaidaItemAudioUseCase _uploadAudioUseCase;
  final IQaidaAdminRepository _adminRepository;
  final IQaidaRepository _qaidaRepository;

  final AudioPlayer _previewPlayer = AudioPlayer();
  final AudioRecorder _audioRecorder = AudioRecorder();
  Timer? _recordTimer;
  StreamSubscription<Amplitude>? _ampSub;
  StreamSubscription<bool>? _adminSub;
  StreamSubscription<PlayerState>? _previewSub;
  double _currentAmplitude = 0.0;

  double get currentAmplitude => _currentAmplitude;

  QaidaAdminCubit(
    this._checkAdminUseCase,
    this._uploadAudioUseCase,
    this._adminRepository,
    this._qaidaRepository,
  ) : super(const QaidaAdminState(isAdmin: true)) {
    _initAdminListener();
    _initPreviewListener();
  }

  void _initAdminListener() {
    _checkAdminUseCase().then((isAdmin) {
      if (!isClosed) emit(state.copyWith(isAdmin: isAdmin));
    });

    _adminSub = _checkAdminUseCase.watch().listen((isAdmin) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isAdmin: isAdmin,
            isStudioMode: isAdmin ? state.isStudioMode : false,
          ),
        );
      }
    });
  }

  void _initPreviewListener() {
    _previewSub = _previewPlayer.playerStateStream.listen((playerState) {
      if (!isClosed) {
        final isPlaying = playerState.playing &&
            playerState.processingState != ProcessingState.completed;
        emit(state.copyWith(isPreviewPlaying: isPlaying));
      }
    });
  }

  void toggleStudioMode() {
    emit(state.copyWith(isStudioMode: !state.isStudioMode));
  }

  void setStudioMode(bool active) {
    emit(state.copyWith(isStudioMode: active));
  }

  void toggleShowMissingOnly() {
    emit(state.copyWith(showMissingOnly: !state.showMissingOnly));
  }

  // ─── Direct In-App Audio Recording ──────────────────────────────────────

  Future<bool> startRecording() async {
    try {
      await _previewPlayer.stop();
      if (await _audioRecorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final filePath =
            "${tempDir.path}/ustad_rec_${DateTime.now().millisecondsSinceEpoch}.m4a";

        await _audioRecorder.start(
          const RecordConfig(
            encoder: AudioEncoder.aacLc,
            bitRate: 64000,
            numChannels: 1,
            sampleRate: 44100,
          ),
          path: filePath,
        );

        _ampSub?.cancel();
        _ampSub = _audioRecorder
            .onAmplitudeChanged(const Duration(milliseconds: 120))
            .listen((amp) {
          // Normalize dBFS (-60..0) to 0.0..1.0
          final normalized = ((amp.current + 60) / 60).clamp(0.0, 1.0);
          _currentAmplitude = normalized;
        });

        _recordTimer?.cancel();
        emit(
          state.copyWith(
            isRecording: true,
            recordingDuration: 0,
            selectedAudioFile: null,
            errorMessage: null,
            successMessage: null,
          ),
        );

        _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (!isClosed && state.isRecording) {
            emit(state.copyWith(recordingDuration: state.recordingDuration + 1));
          }
        });
        return true;
      } else {
        emit(
          state.copyWith(
            errorMessage: AppStrings.current.micPermissionNeeded,
          ),
        );
        return false;
      }
    } catch (e) {
      debugPrint("Error starting recording: $e");
      emit(
        state.copyWith(
          isRecording: false,
          errorMessage: AppStrings.current.errRecordStart("$e"),
        ),
      );
      return false;
    }
  }

  Future<File?> stopRecording() async {
    _recordTimer?.cancel();
    _ampSub?.cancel();
    _currentAmplitude = 0.0;
    try {
      final path = await _audioRecorder.stop();
      if (path != null) {
        final file = File(path);
        emit(
          state.copyWith(
            isRecording: false,
            selectedAudioFile: file,
            errorMessage: null,
          ),
        );
        return file;
      }
    } catch (e) {
      debugPrint("Error stopping recording: $e");
      emit(
        state.copyWith(
          isRecording: false,
          errorMessage: AppStrings.current.errRecordStop("$e"),
        ),
      );
    }
    emit(state.copyWith(isRecording: false));
    return null;
  }

  Future<void> cancelRecording() async {
    _recordTimer?.cancel();
    _ampSub?.cancel();
    _currentAmplitude = 0.0;
    try {
      await _audioRecorder.cancel();
    } catch (_) {}
    emit(state.copyWith(isRecording: false, recordingDuration: 0));
  }

  // ─── File Selection & Preview ───────────────────────────────────────────

  Future<File?> pickAudioFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ["m4a", "mp3", "wav", "ogg", "aac"],
      );

      if (files.isNotEmpty && files.first.path != null) {
        final file = File(files.first.path!);
        emit(
          state.copyWith(
            selectedAudioFile: file,
            errorMessage: null,
            successMessage: null,
          ),
        );
        return file;
      }
    } catch (e) {
      emit(state.copyWith(errorMessage: AppStrings.current.errFilePick("$e")));
    }
    return null;
  }

  void clearSelectedFile() {
    _previewPlayer.stop();
    emit(
      state.copyWith(
        selectedAudioFile: null,
        isPreviewPlaying: false,
        errorMessage: null,
        successMessage: null,
      ),
    );
  }

  Future<void> togglePreviewPlayback() async {
    if (state.selectedAudioFile == null) return;

    if (_previewPlayer.playing) {
      await _previewPlayer.stop();
      emit(state.copyWith(isPreviewPlaying: false));
    } else {
      try {
        await _previewPlayer.stop();
        await _previewPlayer.setFilePath(state.selectedAudioFile!.path);
        await _previewPlayer.play();
        emit(state.copyWith(isPreviewPlaying: true));
      } catch (e) {
        debugPrint("Error previewing audio: $e");
        emit(
          state.copyWith(
            errorMessage: AppStrings.current.errPreviewPlay("$e"),
          ),
        );
      }
    }
  }

  // ─── Save Locally (100% Offline) ────────────────────────────────────────

  Future<QaidaAudioEntry?> saveLocalAudio({
    required String trackId,
    required String lessonId,
    required String itemId,
    File? overrideFile,
  }) async {
    final file = overrideFile ?? state.selectedAudioFile;
    if (file == null) {
      emit(
        state.copyWith(
          errorMessage: AppStrings.current.errRecordOrSelectFirst,
        ),
      );
      return null;
    }

    await _previewPlayer.stop();
    emit(
      state.copyWith(
        isUploading: true,
        uploadProgress: 0.4,
        uploadingItemId: itemId,
        errorMessage: null,
        successMessage: null,
      ),
    );

    try {
      final entry = await _adminRepository.saveLocalItemAudio(
        trackId: trackId,
        lessonId: lessonId,
        itemId: itemId,
        audioFile: file,
      );

      emit(
        state.copyWith(
          isUploading: false,
          uploadProgress: 1.0,
          uploadingItemId: null,
          selectedAudioFile: null,
          successMessage: AppStrings.current.msgSavedOfflineAudio,
        ),
      );
      return entry;
    } catch (e) {
      emit(
        state.copyWith(
          isUploading: false,
          uploadProgress: 0.0,
          uploadingItemId: null,
          errorMessage: e.toString(),
        ),
      );
      return null;
    }
  }

  // ─── Cloud Upload Action (Optional R2 Publish) ──────────────────────────

  Future<QaidaAudioEntry?> uploadAudio({
    required String trackId,
    required String lessonId,
    required String itemId,
    File? overrideFile,
  }) async {
    final file = overrideFile ?? state.selectedAudioFile;
    if (file == null) {
      emit(
        state.copyWith(
          errorMessage: AppStrings.current.errRecordOrSelectFirst,
        ),
      );
      return null;
    }

    await _previewPlayer.stop();
    emit(
      state.copyWith(
        isUploading: true,
        uploadProgress: 0.0,
        uploadingItemId: itemId,
        errorMessage: null,
        successMessage: null,
      ),
    );

    try {
      final entry = await _uploadAudioUseCase(
        trackId: trackId,
        lessonId: lessonId,
        itemId: itemId,
        audioFile: file,
        onProgress: (progress) {
          if (!isClosed) emit(state.copyWith(uploadProgress: progress));
        },
      );

      emit(
        state.copyWith(
          isUploading: false,
          uploadProgress: 1.0,
          uploadingItemId: null,
          selectedAudioFile: null,
          successMessage: AppStrings.current.msgPublishedToCloud,
        ),
      );
      return entry;
    } catch (e) {
      emit(
        state.copyWith(
          isUploading: false,
          uploadProgress: 0.0,
          uploadingItemId: null,
          errorMessage: e.toString().replaceFirst("Exception: ", ""),
        ),
      );
      return null;
    }
  }

  // ─── Coverage Analytics ─────────────────────────────────────────────────

  Future<void> loadCoverageStats(
    List<QaidaLesson> lessons, {
    String trackId = "noorani",
  }) async {
    try {
      final stats = await _adminRepository.getAudioCoverageStats(lessons);
      final allCustomItems =
          await _qaidaRepository.getAllCustomLessonItems(trackId);
      final Map<String, int> customCounts = {
        for (final entry in allCustomItems.entries)
          entry.key: entry.value.length,
      };

      if (!isClosed) {
        emit(
          state.copyWith(
            coverageTotal: stats.total,
            coverageUploaded: stats.uploaded,
            lessonCoverageMap: stats.lessonUploadedCounts,
            lessonCustomItemCounts: customCounts,
          ),
        );
      }
    } catch (e) {
      debugPrint("Error loading audio coverage stats: $e");
    }
  }

  @override
  Future<void> close() {
    _adminSub?.cancel();
    _previewSub?.cancel();
    _ampSub?.cancel();
    _recordTimer?.cancel();
    _audioRecorder.dispose();
    _previewPlayer.dispose();
    return super.close();
  }
}
