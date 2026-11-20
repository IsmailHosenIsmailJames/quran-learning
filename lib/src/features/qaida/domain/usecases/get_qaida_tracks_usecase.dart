import "package:quran_learning/src/features/qaida/domain/entities/qaida_track.dart";
import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_repository.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class GetQaidaTracksUseCase {
  final IQaidaRepository _repository;

  GetQaidaTracksUseCase(this._repository);

  Future<List<QaidaTrack>> call() => _repository.getTracks();
}
