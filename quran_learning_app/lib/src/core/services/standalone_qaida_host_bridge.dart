import "dart:async";
import "package:firebase_auth/firebase_auth.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";

@LazySingleton(as: QaidaHostBridge)
class StandaloneQaidaHostBridge implements QaidaHostBridge {
  final QaidaProgressHiveDataSource _progressHiveDs;
  final StreamController<String?> _emailController =
      StreamController<String?>.broadcast();

  StandaloneQaidaHostBridge(this._progressHiveDs);

  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> pauseExternalAudio() async {
    // In standalone Quran Learning app, there is no background Quran recitation player
  }

  @override
  bool get isExternalAudioPlaying => false;

  @override
  Stream<String?> get currentUserEmailStream {
    final auth = _auth;
    if (auth == null) {
      return _emailController.stream;
    }
    return StreamGroup.merge([
      auth.authStateChanges().map((user) => user?.email ?? _progressHiveDs.getActiveQariEmailSync()),
      _emailController.stream,
    ]);
  }

  @override
  String? get currentUserEmail {
    final firebaseEmail = _auth?.currentUser?.email;
    if (firebaseEmail != null && firebaseEmail.isNotEmpty) {
      return firebaseEmail;
    }
    return _progressHiveDs.getActiveQariEmailSync();
  }

  @override
  String? get currentUserId => _auth?.currentUser?.uid ?? "qari_default_uid";

  @override
  Future<String?> getFirebaseIdToken([bool forceRefresh = false]) async {
    final user = _auth?.currentUser;
    if (user == null) return null;
    return await user.getIdToken(forceRefresh);
  }

  @override
  Future<void> setActiveQariEmail(String? email) async {
    await _progressHiveDs.setActiveQariEmail(email);
    _emailController.add(email);
  }
}

/// Helper for merging streams without async package dependency
class StreamGroup {
  static Stream<T> merge<T>(Iterable<Stream<T>> streams) {
    final controller = StreamController<T>.broadcast();
    final List<StreamSubscription<T>> subscriptions = [];
    int active = streams.length;

    for (final stream in streams) {
      subscriptions.add(
        stream.listen(
          controller.add,
          onError: controller.addError,
          onDone: () {
            active--;
            if (active <= 0 && !controller.isClosed) {
              controller.close();
            }
          },
        ),
      );
    }

    controller.onCancel = () {
      for (final sub in subscriptions) {
        sub.cancel();
      }
    };

    return controller.stream;
  }
}
