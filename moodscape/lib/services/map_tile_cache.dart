import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:http_cache_file_store/http_cache_file_store.dart';
import 'package:path_provider/path_provider.dart';

import '../utils/constants.dart';

/// OSM tile cache — disk on mobile/desktop, in-memory on web.
abstract final class MapTileCache {
  static CacheStore? _store;
  static CachedTileProvider? _provider;
  static final CachedTileProvider _memoryFallback =
      CachedTileProvider(store: MemCacheStore());

  static Future<void> initialize() async {
    if (_provider != null) return;

    if (kIsWeb) {
      _store = MemCacheStore();
    } else {
      try {
        final dir = await getTemporaryDirectory();
        _store = FileCacheStore('${dir.path}/moodscape_map_tiles');
      } catch (e) {
        debugPrint('MapTileCache: disk cache unavailable ($e), using memory.');
        _store = MemCacheStore();
      }
    }

    _provider = CachedTileProvider(
      store: _store!,
      maxStale: AppConstants.mapTileMaxStale,
    );
  }

  static CachedTileProvider get provider => _provider ?? _memoryFallback;
}
