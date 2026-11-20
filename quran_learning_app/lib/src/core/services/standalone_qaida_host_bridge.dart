import "package:firebase_auth/firebase_auth.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";

@LazySingleton(as: QaidaHostBridge)
class StandaloneQaidaHostBridge implements QaidaHostBridge {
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
    if (auth == null) return const Stream.empty();
    return auth.authStateChanges().map((user) => user?.email);
  }

  @override
  String? get currentUserEmail => _auth?.currentUser?.email;

  @override
  String? get currentUserId => _auth?.currentUser?.uid;

  @override
  Future<String?> getFirebaseIdToken([bool forceRefresh = false]) async {
    final user = _auth?.currentUser;
    if (user == null) return null;
    return await user.getIdToken(forceRefresh);
  }
}
