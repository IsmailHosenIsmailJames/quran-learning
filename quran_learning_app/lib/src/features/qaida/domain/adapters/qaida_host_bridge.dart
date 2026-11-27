abstract class QaidaHostBridge {
  /// Pauses any running audio in the host app (e.g. Quran recitation).
  Future<void> pauseExternalAudio();

  /// Whether the host audio player is currently playing.
  bool get isExternalAudioPlaying;

  /// Stream of current signed-in user email (null if signed out or guest).
  Stream<String?> get currentUserEmailStream;

  /// Current signed-in user's email address.
  String? get currentUserEmail;

  /// Current signed-in user's unique identifier.
  String? get currentUserId;

  /// Current stored Cloudflare Studio session Bearer token, if signed in.
  String? get cloudSessionToken;

  /// Persists or clears the Cloudflare Studio session Bearer token.
  Future<void> setCloudSessionToken(String? token);

  /// Retrieves the current Firebase Auth ID token for verified requests.
  Future<String?> getFirebaseIdToken([bool forceRefresh = false]);

  /// Updates or switches the active Qari / Teacher email identity.
  Future<void> setActiveQariEmail(String? email);
}
