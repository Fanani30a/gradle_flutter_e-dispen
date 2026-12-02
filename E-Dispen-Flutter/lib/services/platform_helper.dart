import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'platform_helper_io.dart' if (dart.library.js_interop) 'platform_helper_web.dart' as impl;

bool get isDesktopNative => impl.isDesktopNative;
bool get isWindowsOrLinux => impl.isWindowsOrLinux;
bool get supportsCameraScanner => impl.supportsCameraScanner;

void openExternalUrl(String url) => impl.openExternalUrl(url);

Future<Uint8List?> readFileBytes(String path) => impl.readFileBytes(path);

Future<String?> saveExportBytes(Uint8List bytes, String safeName) =>
    impl.saveExportBytes(bytes, safeName);

void configurePlatformDio(Dio dio) => impl.configurePlatformDio(dio);

int? parseHttpDateMs(String raw) => impl.parseHttpDateMs(raw);
