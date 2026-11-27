import "dart:async";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";

/// Pure local host bridge (zero Firebase Auth dependency).
@LazySingleton(as: QaidaHostBridge)
class StandaloneQaidaHostBridge implements QaidaHostBridge {
  final QaidaProgressHiveDataSource _progressHiveDs;
  final StreamController<String?> _emailController =
      StreamController<String?>.broadcast();

  StandaloneQaidaHostBridge(this._progressHiveDs);

  @override
  Future<void> pauseExternalAudio() async {}

  @override
  bool get isExternalAudioPlaying => false;

  @override
  Stream<String?> get currentUserEmailStream => _emailController.stream;

  @override
  String? get currentUserEmail => _progressHiveDs.getActiveQariEmailSync();

  @override
  String? get currentUserId => currentUserEmail ?? "local_teacher";

  @override
  String? get cloudSessionToken => _progressHiveDs.getCloudSessionTokenSync();

  @override
  Future<void> setCloudSessionToken(String? token) =>
      _progressHiveDs.setCloudSessionToken(token);

  @override
  Future<String?> getFirebaseIdToken([bool forceRefresh = false]) async => null;

  @override
  Future<void> setActiveQariEmail(String? email) async {
    await _progressHiveDs.setActiveQariEmail(email);
    if (!_emailController.isClosed) {
      _emailController.add(email);
    }
  }
}
