import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import '../models/edispen_models.dart';
import '../services/edispen_api_client.dart';
import '../services/platform_helper.dart';

class ToastNotification {
  const ToastNotification({required this.message, this.isError = false});

  final String message;
  final bool isError;
}

class EDispenController extends ChangeNotifier {
  EDispenController() {
    initialize();
  }

  final EDispenApiClient _api = EDispenApiClient();

  bool isInitialLoading = true;
  bool isRefreshing = false;
  bool isSubmitting = false;
  bool isLookingUpQr = false;
  String? initialLoadError;

  BootstrapPayload? bootstrap;
  AppRole selectedLoginRole = AppRole.siswa;
  DispensationDto? scannedDispensation;
  String? recentRegisteredEmail;
  Map<String, String> imageHeaders = const {};

  ToastNotification? pendingToast;

  String? resolveMediaUrl(String? pathOrUrl) => _api.resolveUrl(pathOrUrl);
  String get currentServerUrl => EDispenApiClient.baseUrl;
  String get defaultServerUrl => EDispenApiClient.defaultBaseUrl;

  Future<void> changeServerUrl(String url) async {
    await _api.setBaseUrl(url);
    bootstrap = null;
    scannedDispensation = null;
    imageHeaders = const {};
    await initialize();
  }

  Future<void> resetServerUrl() async {
    await _api.resetBaseUrl();
    bootstrap = null;
    scannedDispensation = null;
    imageHeaders = const {};
    await initialize();
  }

  void consumeToast() {
    pendingToast = null;
  }

  void consumeRegisteredEmail() {
    recentRegisteredEmail = null;
  }

  void selectLoginRole(AppRole role) {
    selectedLoginRole = role;
    notifyListeners();
  }

  void clearScannedDispensation() {
    scannedDispensation = null;
    notifyListeners();
  }

  void showToast(String message, {bool isError = false}) {
    pendingToast = ToastNotification(message: message, isError: isError);
    notifyListeners();
  }

  Future<void> initialize() async {
    isInitialLoading = true;
    initialLoadError = null;
    notifyListeners();

    try {
      await _api.loadSavedBaseUrl();
      final payload = await _api.fetchBootstrap();
      imageHeaders = await _api.authImageHeaders();
      bootstrap = payload;
      initialLoadError = null;
    } catch (e) {
      initialLoadError = e.toString();
    } finally {
      isInitialLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (isRefreshing) return;
    isRefreshing = true;
    notifyListeners();

    try {
      final payload = await _api.fetchBootstrap();
      imageHeaders = await _api.authImageHeaders();
      bootstrap = payload;
      initialLoadError = null;
    } catch (e) {
      pendingToast = ToastNotification(message: e.toString(), isError: true);
    } finally {
      isRefreshing = false;
      notifyListeners();
    }
  }

  Future<bool> login(AppRole role, String identifier, String password) async {
    if (identifier.trim().isEmpty || password.isEmpty) {
      showToast('Masukkan NIS/Email dan kata sandi terlebih dahulu.', isError: true);
      return false;
    }
    return _runMutation(
      action: () => _api.login(role: role.key, identifier: identifier, password: password),
      fallbackSuccess: 'Berhasil masuk ke aplikasi E-DISPEN.',
    );
  }

  Future<bool> register({
    required AppRole role,
    required String name,
    required String email,
    required String identityNumber,
    required String password,
    int? schoolClassId,
    String? subjectName,
  }) async {
    if (name.trim().isEmpty ||
        email.trim().isEmpty ||
        identityNumber.trim().isEmpty ||
        password.length < 8) {
      showToast(
        'Lengkapi semua kolom wajib dan pastikan kata sandi minimal 8 karakter.',
        isError: true,
      );
      return false;
    }

    isSubmitting = true;
    notifyListeners();
    try {
      final res = await _api.register(
        role: role.key,
        name: name,
        email: email,
        identityNumber: identityNumber,
        password: password,
        schoolClassId: schoolClassId,
        subjectName: subjectName,
      );
      selectedLoginRole = role;
      recentRegisteredEmail = res.email ?? email.trim();
      pendingToast = ToastNotification(
        message: res.message ?? 'Akun berhasil didaftarkan. Silakan masuk.',
      );
      return true;
    } catch (e) {
      pendingToast = ToastNotification(message: e.toString(), isError: true);
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    isSubmitting = true;
    notifyListeners();

    try {
      final res = await _api.logout();
      bootstrap = res.bootstrap ?? const BootstrapPayload(authenticated: false);
      scannedDispensation = null;
      imageHeaders = const {};
      pendingToast = ToastNotification(
        message: res.message ?? 'Anda telah keluar dari sesi.',
      );
    } catch (_) {
      bootstrap = const BootstrapPayload(authenticated: false);
      scannedDispensation = null;
      imageHeaders = const {};
      await refresh();
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> submitDispensation({
    required String category,
    required String dateIso,
    String? timeRange,
    required String reason,
    String? attachmentPath,
    Uint8List? attachmentBytes,
    String? attachmentName,
  }) {
    if (reason.trim().length < 5) {
      showToast('Alasan dispensasi minimal 5 karakter.', isError: true);
      return Future.value(false);
    }
    return _runMutation(
      action: () => _api.createDispensation(
        category: category,
        dateIso: dateIso,
        timeRange: timeRange,
        reason: reason,
        attachmentPath: attachmentPath,
        attachmentBytes: attachmentBytes,
        attachmentName: attachmentName,
      ),
      fallbackSuccess: 'Pengajuan dispensasi berhasil dikirim ke Guru Piket.',
    );
  }

  Future<bool> cancelDispensation(int id) => _runMutation(
        action: () => _api.cancelDispensation(id),
        fallbackSuccess: 'Pengajuan dispensasi dibatalkan.',
      );

  Future<DispensationDto?> approveDispensation({
    required int id,
    String? timeRange,
    String? decisionNote,
  }) async {
    DispensationDto? approved;
    final ok = await _runMutation(
      action: () async {
        final res = await _api.approveDispensation(
          id: id,
          timeRange: timeRange,
          decisionNote: decisionNote,
        );
        approved = res.dispensation;
        return res;
      },
      fallbackSuccess: 'Dispensasi disetujui dan QR aktif diterbitkan.',
    );
    return ok ? approved : null;
  }

  Future<bool> rejectDispensation({
    required int id,
    required String rejectReason,
  }) {
    if (rejectReason.trim().length < 5) {
      showToast('Alasan penolakan minimal 5 karakter.', isError: true);
      return Future.value(false);
    }
    return _runMutation(
      action: () => _api.rejectDispensation(id: id, rejectReason: rejectReason),
      fallbackSuccess: 'Pengajuan dispensasi telah ditolak.',
    );
  }

  Future<bool> lookupQr(String rawToken) async {
    final token = extractQrToken(rawToken);
    if (token.isEmpty) {
      showToast('Masukkan atau pindai kode token QR terlebih dahulu.', isError: true);
      return false;
    }

    isLookingUpQr = true;
    notifyListeners();
    try {
      scannedDispensation = await _api.lookupQr(token);
      return true;
    } catch (e) {
      scannedDispensation = null;
      pendingToast = ToastNotification(message: e.toString(), isError: true);
      return false;
    } finally {
      isLookingUpQr = false;
      notifyListeners();
    }
  }

  Future<bool> recordQrScan({
    required String rawToken,
    String? subjectName,
    String? notes,
  }) {
    final token = extractQrToken(rawToken);
    if (token.isEmpty) {
      showToast('Token QR tidak valid.', isError: true);
      return Future.value(false);
    }
    return _runMutation(
      action: () => _api.recordQrScan(qrToken: token, subjectName: subjectName, notes: notes),
      fallbackSuccess: 'Kehadiran dispensasi siswa berhasil dikonfirmasi.',
      onSuccess: (_) => scannedDispensation = null,
    );
  }

  Future<void> markNotificationRead(int id) async {
    try {
      final res = await _api.markNotificationRead(id);
      if (res.bootstrap != null) {
        bootstrap = res.bootstrap;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<bool> markAllNotificationsRead() => _runMutation(
        action: _api.markAllNotificationsRead,
        fallbackSuccess: 'Semua notifikasi ditandai sudah dibaca.',
      );

  Future<bool> uploadAvatar(Uint8List imageBytes, String fileName) => _runMutation(
        action: () => _api.uploadAvatar(imageBytes, fileName),
        fallbackSuccess: 'Foto profil berhasil diperbarui.',
      );

  Future<bool> deleteAvatar() => _runMutation(
        action: _api.deleteAvatar,
        fallbackSuccess: 'Foto profil berhasil dihapus.',
      );

  Future<bool> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmation,
  }) {
    if (currentPassword.isEmpty || newPassword.length < 6) {
      showToast('Kata sandi baru minimal 6 karakter.', isError: true);
      return Future.value(false);
    }
    if (newPassword != confirmation) {
      showToast('Konfirmasi kata sandi tidak sama.', isError: true);
      return Future.value(false);
    }
    return _runMutation(
      action: () => _api.updatePassword(
        currentPassword: currentPassword,
        password: newPassword,
        confirmation: confirmation,
      ),
      fallbackSuccess: 'Kata sandi berhasil diperbarui.',
    );
  }

  Future<void> downloadAndShare(String? relativeUrl, String fallbackName) async {
    if (relativeUrl == null || relativeUrl.isEmpty) {
      showToast('Berkas tidak tersedia di server.', isError: true);
      return;
    }

    isSubmitting = true;
    notifyListeners();
    try {
      final savedPath = await _api.downloadFile(relativeUrl, fallbackName);
      if (kIsWeb) {
        pendingToast = const ToastNotification(message: 'Mengunduh berkas di browser...');
      } else if (savedPath != null && isWindowsOrLinux) {
        pendingToast = ToastNotification(message: 'Berkas disimpan: $savedPath');
      } else if (savedPath != null) {
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(savedPath)],
            subject: fallbackName,
          ),
        );
      }
    } catch (e) {
      pendingToast = ToastNotification(message: e.toString(), isError: true);
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> _runMutation({
    required Future<ApiActionResponse> Function() action,
    required String fallbackSuccess,
    void Function(ApiActionResponse res)? onSuccess,
  }) async {
    isSubmitting = true;
    notifyListeners();

    try {
      final res = await action();
      imageHeaders = await _api.authImageHeaders();
      if (res.bootstrap != null) {
        bootstrap = res.bootstrap;
      }
      onSuccess?.call(res);
      pendingToast = ToastNotification(message: res.message ?? fallbackSuccess);
      return true;
    } catch (e) {
      if (e is ApiException && e.statusCode == 401) {
        bootstrap = const BootstrapPayload(authenticated: false);
        imageHeaders = const {};
      }
      pendingToast = ToastNotification(message: e.toString(), isError: true);
      return false;
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  static String extractQrToken(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(r'(DSP-\d{4}-[A-Z0-9]+)', caseSensitive: false).firstMatch(trimmed);
    return (match?.group(1) ?? trimmed).toUpperCase();
  }
}
