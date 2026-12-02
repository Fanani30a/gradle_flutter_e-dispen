import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

bool get isDesktopNative =>
    Platform.isWindows || Platform.isLinux || Platform.isMacOS;

bool get isWindowsOrLinux => Platform.isWindows || Platform.isLinux;

bool get supportsCameraScanner =>
    Platform.isAndroid || Platform.isIOS || Platform.isMacOS;

void openExternalUrl(String url) {
  if (Platform.isWindows) {
    Process.start('cmd', ['/c', 'start', '', url], runInShell: false);
  } else if (Platform.isMacOS) {
    Process.start('open', [url]);
  } else if (Platform.isLinux) {
    Process.start('xdg-open', [url]);
  }
}

Future<Uint8List?> readFileBytes(String path) async {
  final file = File(path);
  if (!await file.exists()) return null;
  return file.readAsBytes();
}

Future<String?> saveExportBytes(Uint8List bytes, String safeName) async {
  final tempDir = await getTemporaryDirectory();
  final exportsDir = Directory('${tempDir.path}/exports');
  if (!await exportsDir.exists()) {
    await exportsDir.create(recursive: true);
  }
  final outFile = File('${exportsDir.path}/$safeName');
  await outFile.writeAsBytes(bytes, flush: true);
  return outFile.path;
}

void configurePlatformDio(Dio dio) {}

int? parseHttpDateMs(String raw) {
  try {
    return HttpDate.parse(raw).millisecondsSinceEpoch;
  } catch (_) {
    return null;
  }
}
