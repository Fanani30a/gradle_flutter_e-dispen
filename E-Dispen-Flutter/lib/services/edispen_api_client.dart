import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/edispen_models.dart';
import 'persistent_cookie_jar.dart';
import 'platform_helper.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode = 0});

  final String message;
  final int statusCode;

  @override
  String toString() => message;
}

class EDispenApiClient {
  EDispenApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 35),
        sendTimeout: const Duration(seconds: 45),
        headers: const {'Accept': 'application/json'},
      ),
    );

    configurePlatformDio(_dio);

    if (!kIsWeb) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final cookie = await _cookieJar.cookieHeaderFor(options.uri);
            if (cookie.isNotEmpty) {
              options.headers['cookie'] = cookie;
            }
            handler.next(options);
          },
          onResponse: (response, handler) async {
            await _cookieJar.saveFromHeaders(
              response.requestOptions.uri,
              response.headers['set-cookie'],
            );
            handler.next(response);
          },
          onError: (err, handler) async {
            final res = err.response;
            if (res != null) {
              await _cookieJar.saveFromHeaders(
                res.requestOptions.uri,
                res.headers['set-cookie'],
              );
            }
            handler.next(err);
          },
        ),
      );
    }
  }

  static const String _prefServerUrlKey = 'edispen_server_url';
  static const String cloudServerUrl = 'https://e-dispen.vercel.app';
  static const String localWifiExampleUrl = 'http://192.168.1.245:8001';
  static const String localHostUrl = 'http://127.0.0.1:8001';
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static String? _savedBaseUrl;

  static String get defaultBaseUrl {
    if (_envBaseUrl.trim().isNotEmpty) return _normalizeUrl(_envBaseUrl);
    if (kIsWeb) return Uri.base.origin;
    if (isDesktopNative) {
      return localHostUrl;
    }
    return cloudServerUrl;
  }

  static String get baseUrl => _savedBaseUrl ?? defaultBaseUrl;

  static String _normalizeUrl(String raw) {
    var v = raw.trim();
    if (v.isEmpty) return '';
    if (!v.startsWith('http://') && !v.startsWith('https://')) {
      v = 'http://$v';
    }
    return v.replaceFirst(RegExp(r'/+$'), '');
  }

  Future<void> loadSavedBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefServerUrlKey);
    if (saved != null && saved.trim().isNotEmpty) {
      _savedBaseUrl = _normalizeUrl(saved);
    } else {
      _savedBaseUrl = null;
    }
    _dio.options.baseUrl = baseUrl;
  }

  Future<void> setBaseUrl(String rawUrl) async {
    final normalized = _normalizeUrl(rawUrl);
    final prefs = await SharedPreferences.getInstance();
    if (normalized.isEmpty) {
      await prefs.remove(_prefServerUrlKey);
      _savedBaseUrl = null;
    } else {
      await prefs.setString(_prefServerUrlKey, normalized);
      _savedBaseUrl = normalized;
    }
    _dio.options.baseUrl = baseUrl;
    _csrfToken = null;
  }

  Future<void> resetBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefServerUrlKey);
    _savedBaseUrl = null;
    _dio.options.baseUrl = baseUrl;
    _csrfToken = null;
  }
  static const int _maxAvatarBytes = 2 * 1024 * 1024;
  static const int _maxAttachmentBytes = 5 * 1024 * 1024;

  final PersistentCookieJar _cookieJar = PersistentCookieJar();
  late final Dio _dio;
  String? _csrfToken;

  String? resolveUrl(String? pathOrUrl) {
    if (pathOrUrl == null || pathOrUrl.trim().isEmpty) return null;
    final trimmed = pathOrUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return '$baseUrl/${trimmed.replaceFirst(RegExp(r'^/+'), '')}';
  }

  Future<Map<String, String>> authImageHeaders() async {
    if (kIsWeb) return const {};
    final cookie = await _cookieJar.cookieHeaderFor(Uri.parse(baseUrl));
    if (cookie.isEmpty) return const {};
    return {'cookie': cookie};
  }

  Future<BootstrapPayload> fetchBootstrap() async {
    try {
      final response = await _dio.get<dynamic>('/api/bootstrap');
      final payload = BootstrapPayload.fromJson(_requireMap(response.data));
      if (payload.csrfToken != null && payload.csrfToken!.isNotEmpty) {
        _csrfToken = payload.csrfToken;
      }
      return payload;
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<ApiActionResponse> login({
    required String role,
    required String identifier,
    required String password,
  }) {
    return _withCsrfRetry((token) async {
      final response = await _dio.post<dynamic>(
        '/login',
        data: {
          'role': role,
          'identifier': identifier.trim(),
          'password': password,
          'remember': true,
        },
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> register({
    required String role,
    required String name,
    required String email,
    required String identityNumber,
    required String password,
    int? schoolClassId,
    String? subjectName,
  }) {
    return _withCsrfRetry((token) async {
      final payload = <String, dynamic>{
        'role': role,
        'name': name.trim(),
        'email': email.trim(),
        'identity_number': identityNumber.trim(),
        'password': password,
      };
      if (schoolClassId != null) {
        payload['school_class_id'] = schoolClassId;
      }
      if (subjectName != null && subjectName.trim().isNotEmpty) {
        payload['subject_name'] = subjectName.trim();
      }
      final response = await _dio.post<dynamic>(
        '/register',
        data: payload,
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> logout() async {
    try {
      return await _withCsrfRetry((token) async {
        final response = await _dio.post<dynamic>(
          '/logout',
          options: _csrfHeaders(token),
        );
        return ApiActionResponse.fromJson(_requireMap(response.data));
      });
    } finally {
      await _cookieJar.clear();
      _csrfToken = null;
    }
  }

  Future<ApiActionResponse> createDispensation({
    required String category,
    required String dateIso,
    String? timeRange,
    required String reason,
    String? attachmentPath,
    Uint8List? attachmentBytes,
    String? attachmentName,
  }) async {
    MultipartFile? attachmentFile;
    Uint8List? resolvedBytes = attachmentBytes;
    if (resolvedBytes == null && attachmentPath != null && attachmentPath.isNotEmpty) {
      resolvedBytes = await readFileBytes(attachmentPath);
      if (resolvedBytes == null) {
        throw ApiException('Berkas lampiran tidak ditemukan.');
      }
    }
    if (resolvedBytes != null) {
      if (resolvedBytes.length > _maxAttachmentBytes) {
        throw ApiException('Ukuran lampiran melebihi batas maksimal 5 MB.');
      }
      final resolvedName = (attachmentName != null && attachmentName.isNotEmpty)
          ? attachmentName
          : (attachmentPath?.split(RegExp(r'[/\\]')).last ?? 'lampiran.pdf');
      final ext = resolvedName.split('.').last.toLowerCase();
      if (!{'pdf', 'jpg', 'jpeg', 'png'}.contains(ext)) {
        throw ApiException('Format lampiran harus PDF, JPG, JPEG, atau PNG.');
      }
      attachmentFile = MultipartFile.fromBytes(resolvedBytes, filename: resolvedName);
    }

    return _withCsrfRetry((token) async {
      final map = <String, dynamic>{
        'category': category,
        'dispensation_date': dateIso,
        'reason': reason.trim(),
      };
      if (timeRange != null && timeRange.trim().isNotEmpty) {
        map['time_range'] = timeRange.trim();
      }
      if (attachmentFile != null) {
        map['lampiran'] = attachmentFile;
      }

      final response = await _dio.post<dynamic>(
        '/api/siswa/dispensations',
        data: FormData.fromMap(map),
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> cancelDispensation(int id) {
    return _withCsrfRetry((token) async {
      final response = await _dio.post<dynamic>(
        '/api/siswa/dispensations/$id/cancel',
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> approveDispensation({
    required int id,
    String? timeRange,
    String? decisionNote,
  }) {
    return _withCsrfRetry((token) async {
      final payload = <String, dynamic>{};
      if (timeRange != null && timeRange.trim().isNotEmpty) {
        payload['time_range'] = timeRange.trim();
      }
      if (decisionNote != null && decisionNote.trim().isNotEmpty) {
        payload['decision_note'] = decisionNote.trim();
      }
      final response = await _dio.post<dynamic>(
        '/api/piket/dispensations/$id/approve',
        data: payload,
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> rejectDispensation({
    required int id,
    required String rejectReason,
  }) {
    return _withCsrfRetry((token) async {
      final response = await _dio.post<dynamic>(
        '/api/piket/dispensations/$id/reject',
        data: {'reject_reason': rejectReason.trim()},
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<DispensationDto> lookupQr(String qrToken) async {
    final result = await _withCsrfRetry((token) async {
      final response = await _dio.post<dynamic>(
        '/api/guru-mapel/scans/lookup',
        data: {'qr_token': qrToken.trim()},
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
    final disp = result.dispensation;
    if (disp == null) {
      throw ApiException('Data dispensasi QR tidak ditemukan.');
    }
    return disp;
  }

  Future<ApiActionResponse> recordQrScan({
    required String qrToken,
    String? subjectName,
    String? notes,
  }) {
    return _withCsrfRetry((token) async {
      final payload = <String, dynamic>{'qr_token': qrToken.trim()};
      if (subjectName != null && subjectName.trim().isNotEmpty) {
        payload['subject_name'] = subjectName.trim();
      }
      if (notes != null && notes.trim().isNotEmpty) {
        payload['notes'] = notes.trim();
      }
      final response = await _dio.post<dynamic>(
        '/api/guru-mapel/scans',
        data: payload,
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> markNotificationRead(int id) {
    return _withCsrfRetry((token) async {
      final response = await _dio.post<dynamic>(
        '/api/notifications/$id/read',
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> markAllNotificationsRead() {
    return _withCsrfRetry((token) async {
      final response = await _dio.post<dynamic>(
        '/api/notifications/read-all',
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> uploadAvatar(Uint8List imageBytes, String fileName) async {
    if (imageBytes.isEmpty) {
      throw ApiException('File gambar kosong atau tidak valid.');
    }
    if (imageBytes.length > _maxAvatarBytes) {
      throw ApiException('Ukuran foto profil melebihi batas maksimal 2 MB.');
    }
    final ext = fileName.split('.').last.toLowerCase();
    if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(ext)) {
      throw ApiException('Format foto harus JPG, JPEG, PNG, atau WEBP.');
    }

    return _withCsrfRetry((token) async {
      final form = FormData.fromMap({
        'avatar': MultipartFile.fromBytes(imageBytes, filename: fileName),
      });
      final response = await _dio.post<dynamic>(
        '/api/profile/avatar',
        data: form,
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> deleteAvatar() {
    return _withCsrfRetry((token) async {
      final response = await _dio.delete<dynamic>(
        '/api/profile/avatar',
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<ApiActionResponse> updatePassword({
    required String currentPassword,
    required String password,
    required String confirmation,
  }) {
    return _withCsrfRetry((token) async {
      final response = await _dio.post<dynamic>(
        '/api/profile/password',
        data: {
          'current_password': currentPassword,
          'password': password,
          'password_confirmation': confirmation,
        },
        options: _csrfHeaders(token),
      );
      return ApiActionResponse.fromJson(_requireMap(response.data));
    });
  }

  Future<String?> downloadFile(String relativeUrl, String fallbackName) async {
    final target = resolveUrl(relativeUrl);
    if (target == null) {
      throw ApiException('Tautan unduhan tidak tersedia.');
    }

    if (kIsWeb) {
      openExternalUrl(target);
      return null;
    }

    try {
      final response = await _dio.get<List<int>>(
        target,
        options: Options(
          responseType: ResponseType.bytes,
          headers: const {'Accept': '*/*'},
        ),
      );
      final bytes = response.data;
      if (bytes == null || bytes.isEmpty) {
        throw ApiException('File unduhan kosong.');
      }

      final dispHeader = response.headers.value('content-disposition');
      final rawName = _parseContentDisposition(dispHeader) ?? fallbackName;
      final safeName = rawName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');

      return await saveExportBytes(Uint8List.fromList(bytes), safeName);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Future<T> _withCsrfRetry<T>(Future<T> Function(String token) block) async {
    final token = await _resolveCsrfToken();
    try {
      final result = await block(token);
      _captureCsrfFromResult(result);
      return result;
    } on DioException catch (e) {
      final mapped = _mapDioException(e);
      if (mapped.statusCode == 419) {
        final refreshed = (await fetchBootstrap()).csrfToken ?? '';
        if (refreshed.isEmpty) throw mapped;
        _csrfToken = refreshed;
        try {
          final retried = await block(refreshed);
          _captureCsrfFromResult(retried);
          return retried;
        } on DioException catch (retryErr) {
          throw _mapDioException(retryErr);
        }
      }
      throw mapped;
    }
  }

  void _captureCsrfFromResult(Object? result) {
    if (result is ApiActionResponse) {
      final t = result.bootstrap?.csrfToken;
      if (t != null && t.isNotEmpty) {
        _csrfToken = t;
      }
    }
  }

  Future<String> _resolveCsrfToken() async {
    final existing = _csrfToken;
    if (existing != null && existing.isNotEmpty) return existing;

    final fetched = (await fetchBootstrap()).csrfToken;
    if (fetched == null || fetched.isEmpty) {
      throw ApiException('Gagal mengambil token keamanan server.');
    }
    return fetched;
  }

  Options _csrfHeaders(String token) => Options(
        headers: {
          'X-CSRF-TOKEN': token,
          'X-Requested-With': 'XMLHttpRequest',
        },
      );

  Map<String, dynamic> _requireMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw ApiException('Respons server tidak valid.');
  }

  String? _parseContentDisposition(String? header) {
    if (header == null || header.isEmpty) return null;
    final match = RegExp(r'filename="?([^";]+)"?').firstMatch(header);
    return match?.group(1)?.trim();
  }

  ApiException _mapDioException(DioException e) {
    final status = e.response?.statusCode ?? 0;
    final data = e.response?.data;

    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final firstVal = errors.values.first;
        if (firstVal is List && firstVal.isNotEmpty) {
          final msg = firstVal.first?.toString() ?? '';
          if (msg.isNotEmpty) return ApiException(msg, statusCode: status);
        }
      }
      final msg = data['message']?.toString() ?? '';
      if (msg.isNotEmpty) return ApiException(msg, statusCode: status);
    }

    if (status == 401) {
      return ApiException('Sesi Anda telah berakhir. Silakan masuk kembali.', statusCode: 401);
    }
    if (status == 403) {
      return ApiException('Anda tidak memiliki izin untuk aksi ini.', statusCode: 403);
    }
    if (status == 404) {
      return ApiException('Data tidak ditemukan di server.', statusCode: 404);
    }
    if (status == 419) {
      return ApiException('Sesi keamanan kedaluwarsa, silakan coba ulang.', statusCode: 419);
    }
    if (status == 422) {
      return ApiException('Data yang dimasukkan belum valid.', statusCode: 422);
    }
    if (status >= 500) {
      return ApiException('Terjadi gangguan sementara pada server ($status).', statusCode: status);
    }

    return ApiException(
      'Tidak dapat terhubung ke server $baseUrl. Pastikan server Laravel aktif dan koneksi jaringan sesuai.',
      statusCode: status,
    );
  }
}
