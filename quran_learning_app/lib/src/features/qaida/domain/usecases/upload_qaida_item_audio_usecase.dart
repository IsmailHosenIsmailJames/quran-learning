import "dart:io";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_audio_entry.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_admin_repository.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class UploadQaidaItemAudioUseCase {
  final IQaidaAdminRepository _adminRepository;

  UploadQaidaItemAudioUseCase(this._adminRepository);

  Future<QaidaAudioEntry> call({
    required String trackId,
    required String lessonId,
    required String itemId,
    required File audioFile,
    void Function(double progress)? onProgress,
  }) {
    return _adminRepository.uploadItemAudio(
      trackId: trackId,
      lessonId: lessonId,
      itemId: itemId,
      audioFile: audioFile,
      onProgress: onProgress,
    );
  }
}
