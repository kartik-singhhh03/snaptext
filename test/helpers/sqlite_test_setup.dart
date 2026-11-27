import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

bool _ffiReady = false;

/// Initializes sqflite FFI once for Windows VM / flutter test.
void ensureSqfliteFfi() {
  if (_ffiReady) return;
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  _ffiReady = true;
}
