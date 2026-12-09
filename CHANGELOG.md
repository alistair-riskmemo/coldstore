n# Changelog

## 0.2.0

### Changed

- Collection files are encoded and decoded on a background isolate, so
  large collections no longer freeze the UI when read or saved.
- Collection saves are delayed by `collectionSaveDelay` (default 2 seconds)
  and batched, so a burst of changes, or the cache and server snapshots that
  arrive together on first watch, write the file once.
- `dispose()` writes any queued collection saves; `clear(null)` drops them.

### Added

- `getCollection`, `watchCollection` and `unwatchCollection` take a
  `cacheKey` (usually the collection path) for filtered queries. Firestore's
  `Query` doesn't expose its path, so filtered queries previously threw
  `NoSuchMethodError`; without a `cacheKey` they now throw a clear
  `ArgumentError`. Plain `CollectionReference`s don't need one.

### Fixed

- Query cache keys are now stable. They were built from the parameters'
  `hashCode`, which differs for every query object, so each call with a new
  query opened another listener and each app launch wrote a new file.
  Existing cache files for filtered queries are not read again after
  upgrading; they are removed by `clear(null)` or the cache size limit.

## 0.1.1 - 2025-07-30

### Changed

- Updated Firebase dependencies to latest versions
  - Firebase Core ^4.0.0 (previously ^2.24.2)
  - Cloud Firestore ^6.0.0 (previously ^4.14.0)
  - Path Provider ^2.1.5 (previously ^2.1.2)

## 0.1.0 - 2025-04-18

### Added

- Initial release with three-layer caching system
- DocumentReference-based API for type-safe operations
- Support for all Firestore data types (Timestamp, GeoPoint, DocumentReference)
- Memory caching layer for fast access
- Persistent JSON storage for offline capability
- Automatic document watching and syncing
- Clear API for cache management
- Comprehensive documentation and examples
- Cache size management with configurable limits (100MB default)
- Cache usage monitoring and statistics
- Tools for inspecting cached documents and collections
- Cache usage threshold warnings
- Automatic cleanup of old cache entries

### Breaking Changes

None (initial release)

### Dependencies

- Requires Flutter SDK >=3.0.0
- Firebase Core ^2.24.2
- Cloud Firestore ^4.14.0
- Path Provider ^2.1.2

## 1.0.0

- Initial version.
