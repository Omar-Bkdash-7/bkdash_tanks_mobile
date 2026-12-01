import 'package:bkdash_core/bkdash_core.dart';

/// Ids that are the same on every run, so an expectation can name them.
///
/// [count] canonical version-4 UUIDs, `…0001` upwards.
FixedIdGenerator fixedIds({int count = 8}) => FixedIdGenerator([
  for (var index = 1; index <= count; index++)
    '00000000-0000-4000-8000-${index.toString().padLeft(12, '0')}',
]);

/// Short readable ids (`line-1`, `line-2`), for a test that asserts a list
/// without wanting UUIDs in the failure message.
FixedIdGenerator sequentialIds(int count, {String prefix = 'id'}) =>
    FixedIdGenerator([for (var index = 1; index <= count; index++) '$prefix-$index']);
