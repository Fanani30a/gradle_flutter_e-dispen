import 'dart:js_interop';
import 'dart:typed_data';

import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

@JS('window.open')
external void _jsWindowOpen(String url, String target);

bool get isDesktopNative => false;
bool get isWindowsOrLinux => false;
bool get supportsCameraScanner => false;

void openExternalUrl(String url) {
  _jsWindowOpen(url, '_blank');
}

Future<Uint8List?> readFileBytes(String path) async => null;

Future<String?> saveExportBytes(Uint8List bytes, String safeName) async => null;

void configurePlatformDio(Dio dio) {
  dio.httpClientAdapter = BrowserHttpClientAdapter()..withCredentials = true;
}

int? parseHttpDateMs(String raw) => null;
