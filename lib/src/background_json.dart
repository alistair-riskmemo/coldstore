import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

/// JSON file work for large collections, run on a background isolate (a
/// separate Dart thread with its own memory) so encoding or decoding
/// thousands of documents doesn't freeze the app's UI.

/// Encodes [data] as JSON and writes it to [filePath] on a background
/// isolate. Returns the length of the JSON written, for cache-size tracking.
///
/// [data] must already be plain JSON types (see `_convertForStorage`):
/// it is copied to the isolate, and Firestore objects can't be.
Future<int> writeJsonInBackground(String filePath, Object data) =>
    Isolate.run(() {
      final json = jsonEncode(data);
      File(filePath).writeAsStringSync(json);
      return json.length;
    });

/// Reads [filePath] and decodes its JSON on a background isolate.
/// The decoded result is handed back without being copied.
Future<Object?> readJsonInBackground(String filePath) =>
    Isolate.run(() => jsonDecode(File(filePath).readAsStringSync()));

/// A cache key for a query that is the same every time the app runs.
///
/// Built from the query's parameters as text, not their `hashCode`: a Map's
/// hashCode depends on the object, so each new query object (and each app
/// launch) got a different key, a new listener and a new cache file.
/// FNV-1a is a small, fixed hash function, unlike `String.hashCode`, which
/// Dart doesn't promise stays the same between runs.
String stableQueryKey(String path, String parameters) {
  var hash = 0x811c9dc5;
  for (final unit in utf8.encode(parameters)) {
    hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
  }
  return '${path}_${hash.toRadixString(16)}';
}
