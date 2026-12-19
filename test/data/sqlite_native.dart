import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

DatabaseFactory get testFactory {
  sqfliteFfiInit();
  return databaseFactoryFfi;
}

Future<String> testPath() async {
  final folder = await Directory.systemTemp.createTemp('focusquest-');
  addTearDown(() => folder.delete(recursive: true));
  return '${folder.path}/test.db';
}
