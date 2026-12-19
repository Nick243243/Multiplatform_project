import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'package:multiplatform_project/models/quest.dart';

final testFactory = createDatabaseFactoryFfiWeb(
    options: SqfliteFfiWebOptions(
  sharedWorkerUri: Uri.base.resolve('/data/sqflite_sw.js'),
  sqlite3WasmUri: Uri.base.resolve('/data/sqlite3.wasm'),
));

Future<String> testPath() async => 'test-${newRecordId()}.db';
