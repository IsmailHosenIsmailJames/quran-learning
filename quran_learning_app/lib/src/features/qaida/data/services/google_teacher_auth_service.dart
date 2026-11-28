import "package:flutter/foundation.dart";
import "package:google_sign_in/google_sign_in.dart";
import "package:injectable/injectable.dart";
import "package:quran_learning/src/core/l10n/app_strings.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_manifest_remote_ds.dart";
import "package:quran_learning/src/features/qaida/data/datasources/qaida_progress_hive_ds.dart";
import "package:quran_learning/src/features/qaida/domain/adapters/qaida_host_bridge.dart";
import "package:quran_learning/src/features/qaida/domain/entities/qaida_reciter.dart";

@lazySingleton
class GoogleTeacherAuthService {
  static const String webServerClientId =
      "562324718404-qcit8fhnjk81cvgj1b6k8sbargh5ohdm.apps.googleusercontent.com";

  final QaidaManifestRemoteDataSource _manifestDs;
  final QaidaProgressHiveDataSource _hiveDs;
  final QaidaHostBridge _hostBridge;

  bool _initialized = false;

  GoogleTeacherAuthService(
    this._manifestDs,
    this._hiveDs,
    this._hostBridge,
  );

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: webServerClientId,
    );
    _initialized = true;
  }

  /// Derives a clean readable display name from a Gmail display name or email.
  static String deriveDisplayName({
    String? googleDisplayName,
    required String email,
  }) {
    final trimmed = googleDisplayName?.trim() ?? "";
    if (trimmed.isNotEmpty) return trimmed;

    final local = email.trim().toLowerCase().split("@").first;
    final cleaned = local
        .replaceAll(RegExp(r"\d+$"), "")
        .replaceAll(RegExp(r"[._+-]+"), " ")
        .trim();
    if (cleaned.isEmpty) {
      return local.isNotEmpty ? local : "Teacher";
    }
    return cleaned
        .split(RegExp(r"\s+"))
        .where((w) => w.isNotEmpty)
        .map((w) => "${w[0].toUpperCase()}${w.substring(1)}")
        .join(" ");
  }

  /// Signs in a global teacher using Google Sign-In and provisions/restores
  /// their Cloudflare teacher workspace. Returns `null` if cancelled by user.
  Future<
      ({
        String email,
        String role,
        QaidaReciter reciter,
        bool isNewProfile,
        String suggestedName,
      })?> signInWithGoogle() async {
    try {
      await _ensureInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw Exception(AppStrings.current.errGoogleSignInUnsupported);
      }

      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.trim().isEmpty) {
        throw Exception(AppStrings.current.errGoogleSignInMissingToken);
      }

      final fallbackName = deriveDisplayName(
        googleDisplayName: account.displayName,
        email: account.email,
      );

      final session = await _manifestDs.signInTeacherWithGoogleIdToken(
        idToken: idToken,
        displayName: fallbackName,
        avatarUrl: account.photoUrl,
      );

      final effectiveName = session.reciter.name.trim().isNotEmpty
          ? session.reciter.name.trim()
          : fallbackName;

      await _hostBridge.setActiveQariEmail(session.email);
      await _hostBridge.setCloudSessionToken(session.token);
      await _hiveDs.setLinkedReciterId(session.reciter.id);
      await _hiveDs.setActiveUserRole(session.role);
      await _hiveDs.setActiveTeacherJoinCode(session.reciter.joinCode);
      await _hiveDs.setActiveTeacherName(effectiveName);

      return (
        email: session.email,
        role: session.role,
        reciter: session.reciter,
        isNewProfile: session.isNewProfile,
        suggestedName: effectiveName,
      );
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return null;
      }
      debugPrint("GoogleSignInException: ${e.code} ${e.description}");
      throw Exception(
        e.description ?? AppStrings.current.errGoogleSignInFailed,
      );
    }
  }

  Future<void> signOut() async {
    try {
      if (_initialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    await _hostBridge.setActiveQariEmail(null);
    await _hostBridge.setCloudSessionToken(null);
    await _hiveDs.setLinkedReciterId(null);
    await _hiveDs.setActiveUserRole(null);
    await _hiveDs.setActiveTeacherJoinCode(null);
    await _hiveDs.setActiveTeacherName(null);
  }
}
