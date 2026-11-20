import "package:quran_learning/src/features/qaida/domain/repositories/i_qaida_admin_repository.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class CheckQaidaAdminUseCase {
  final IQaidaAdminRepository _adminRepository;

  CheckQaidaAdminUseCase(this._adminRepository);

  Future<bool> call() => _adminRepository.checkIsAdmin();

  Stream<bool> watch() => _adminRepository.watchIsAdmin();

  String? get currentAdminEmail => _adminRepository.currentAdminEmail;
}
