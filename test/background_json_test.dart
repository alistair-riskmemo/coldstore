import 'dart:io';

import 'package:coldstore/src/background_json.dart';
import 'package:flutter_test/flutter_test.dart';

/// Covers the helpers that keep large collection files off the UI thread and
/// give queries the same cache key on every run. Needs no Firebase.
void main() {
  test('writes and reads back JSON on a background isolate', () async {
    final dir = await Directory.systemTemp.createTemp('coldstore_bg_');
    addTearDown(() => dir.delete(recursive: true));
    final file = '${dir.path}/c.json';
    final docs = [
      {
        'id': 'a',
        'data': {'n': 1, 'tags': ['x']}
      },
    ];

    final length = await writeJsonInBackground(file, docs);

    expect(length, File(file).lengthSync());
    expect(await readJsonInBackground(file), docs);
  });

  test('query keys depend on the parameters, not the object', () {
    const params = '{where: [[FieldPath([archived]), ==, false]]}';
    // Same text from two different query objects: same key.
    expect(stableQueryKey('companies/c/equipment', params),
        stableQueryKey('companies/c/equipment', params.substring(0)));
    // Different filter or path: different key.
    expect(stableQueryKey('companies/c/equipment', params),
        isNot(stableQueryKey('companies/c/equipment', '{}')));
    expect(stableQueryKey('companies/c/equipment', params),
        isNot(stableQueryKey('companies/d/equipment', params)));
    // Fixed value, so it can't silently change between versions/runs.
    expect(stableQueryKey('p', ''), 'p_811c9dc5');
  });
}
