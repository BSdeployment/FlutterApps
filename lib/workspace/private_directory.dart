import 'dart:io';

import 'package:flutter/services.dart';

Future<File> openStorageFile() async {
  final String directory;
  if (Platform.isWindows) {
    final local = Platform.environment['LOCALAPPDATA'];
    if (local == null || local.isEmpty) {
      throw StateError('Local AppData is unavailable');
    }
    directory = '$local${Platform.pathSeparator}TimeManager';
  } else {
    const channel = MethodChannel('time_manager/private_storage');
    directory = (await channel.invokeMethod<String>('directory'))!;
  }

  await Directory(directory).create(recursive: true);
  return File('$directory${Platform.pathSeparator}workspace.sqlite');
}
