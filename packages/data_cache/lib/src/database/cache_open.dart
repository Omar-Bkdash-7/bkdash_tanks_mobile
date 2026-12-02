import 'dart:io';

import 'package:drift/native.dart';

import 'bkd_cache_database.dart';

/// Opens the cache at [file], migrating an older database in place.
///
/// The apps give this their own files under the application-support directory,
/// one per environment, so a staging build never reads a production cache.
BkdCacheDatabase openBkdCacheFile(File file) => BkdCacheDatabase(NativeDatabase(file));

/// An empty cache, for tests and for a first run with no file yet.
BkdCacheDatabase openBkdCacheInMemory() => BkdCacheDatabase(NativeDatabase.memory());
