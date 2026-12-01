import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

class _StoredCookie {
  _StoredCookie({
    required this.name,
    required this.value,
    required this.domain,
    required this.path,
    this.expiresAtMs,
    this.secure = false,
  });

  final String name;
  final String value;
  final String domain;
  final String path;
  final int? expiresAtMs;
  final bool secure;

  bool get isExpired {
    final exp = expiresAtMs;
    if (exp == null) return false;
    return DateTime.now().millisecondsSinceEpoch >= exp;
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'value': value,
        'domain': domain,
        'path': path,
        'expiresAtMs': expiresAtMs,
        'secure': secure,
      };

  static _StoredCookie? fromJson(Map<String, dynamic> json) {
    final name = json['name']?.toString();
    final value = json['value']?.toString();
    final domain = json['domain']?.toString();
    if (name == null || name.isEmpty || value == null || domain == null) {
      return null;
    }
    return _StoredCookie(
      name: name,
      value: value,
      domain: domain,
      path: json['path']?.toString() ?? '/',
      expiresAtMs: json['expiresAtMs'] is int ? json['expiresAtMs'] as int : null,
      secure: json['secure'] == true,
    );
  }
}

/// Menyimpan cookie sesi Laravel secara persisten menggunakan SharedPreferences.
class PersistentCookieJar {
  static const _prefsKey = 'edispen_http_cookies_v1';

  final List<_StoredCookie> _cookies = [];
  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _cookies.clear();
        for (final entry in decoded) {
          if (entry is Map) {
            final parsed = _StoredCookie.fromJson(Map<String, dynamic>.from(entry));
            if (parsed != null && !parsed.isExpired) {
              _cookies.add(parsed);
            }
          }
        }
      }
    } catch (_) {
      // Abaikan cache korup dan mulai sesi baru.
    }
  }

  Future<String> cookieHeaderFor(Uri uri) async {
    await ensureLoaded();
    final removed = _cookies.any((c) => c.isExpired);
    if (removed) {
      _cookies.removeWhere((c) => c.isExpired);
      await _persist();
    }

    final host = uri.host.toLowerCase();
    final path = uri.path.isEmpty ? '/' : uri.path;
    final isHttps = uri.scheme == 'https';

    final matching = _cookies.where((c) {
      if (c.secure && !isHttps) return false;
      final domainMatch = host == c.domain || host.endsWith('.${c.domain}');
      final pathMatch = path.startsWith(c.path);
      return domainMatch && pathMatch;
    });

    return matching.map((c) => '${c.name}=${c.value}').join('; ');
  }

  Future<void> saveFromHeaders(Uri uri, List<String>? setCookieHeaders) async {
    if (setCookieHeaders == null || setCookieHeaders.isEmpty) return;
    await ensureLoaded();

    for (final rawHeader in setCookieHeaders) {
      final parsed = _parseSetCookie(uri, rawHeader);
      if (parsed == null) continue;
      _cookies.removeWhere(
        (existing) =>
            existing.name == parsed.name &&
            existing.domain == parsed.domain &&
            existing.path == parsed.path,
      );
      if (!parsed.isExpired && parsed.value != 'deleted') {
        _cookies.add(parsed);
      }
    }

    _cookies.removeWhere((c) => c.isExpired);
    await _persist();
  }

  Future<void> clear() async {
    _cookies.clear();
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = _cookies.map((c) => c.toJson()).toList();
    await prefs.setString(_prefsKey, jsonEncode(payload));
  }

  _StoredCookie? _parseSetCookie(Uri uri, String raw) {
    final parts = raw.split(';');
    if (parts.isEmpty) return null;
    final nameVal = parts.first.trim();
    final eqIdx = nameVal.indexOf('=');
    if (eqIdx <= 0) return null;

    final name = nameVal.substring(0, eqIdx).trim();
    final value = nameVal.substring(eqIdx + 1).trim();

    var domain = uri.host.toLowerCase();
    var path = '/';
    int? expiresAtMs;
    var secure = false;

    for (final attrRaw in parts.skip(1)) {
      final attr = attrRaw.trim();
      final lower = attr.toLowerCase();
      if (lower == 'secure') {
        secure = true;
      } else if (lower.startsWith('domain=')) {
        domain = attr.substring(7).trim().replaceFirst(RegExp(r'^\.'), '').toLowerCase();
      } else if (lower.startsWith('path=')) {
        final p = attr.substring(5).trim();
        if (p.isNotEmpty) path = p;
      } else if (lower.startsWith('max-age=')) {
        final sec = int.tryParse(attr.substring(8).trim());
        if (sec != null) {
          expiresAtMs = DateTime.now().millisecondsSinceEpoch + (sec * 1000);
        }
      } else if (lower.startsWith('expires=') && expiresAtMs == null) {
        try {
          expiresAtMs = HttpDate.parse(attr.substring(8).trim()).millisecondsSinceEpoch;
        } catch (_) {}
      }
    }

    return _StoredCookie(
      name: name,
      value: value,
      domain: domain,
      path: path,
      expiresAtMs: expiresAtMs,
      secure: secure,
    );
  }
}
