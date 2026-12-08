import 'package:video_player/video_player.dart';

/// Preloading manager for drama series episodes.
/// Keeps at most 1 pre-warmed controller so hardware video decoders
/// on Android devices (such as Vivo) are never exhausted.
class WatchEpisodesPreloadManager {
  WatchEpisodesPreloadManager._();

  static final Map<String, VideoPlayerController> _controllerCache = <String, VideoPlayerController>{};
  static final Set<String> _inFlightUrls = <String>{};
  static int _generation = 0;

  /// Takes a pre-warmed initialized controller for [url], if available.
  static VideoPlayerController? takePrewarmed(String url) {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return null;
    final c = _controllerCache.remove(cleanUrl);
    if (c != null && c.value.isInitialized) {
      return c;
    }
    try {
      c?.dispose();
    } catch (_) {}
    return null;
  }

  /// Checks if [url] is already pre-warmed and ready.
  static bool hasPrewarmed(String url) {
    final cleanUrl = url.trim();
    final c = _controllerCache[cleanUrl];
    return c != null && c.value.isInitialized;
  }

  /// Disposes any cached controller whose URL does not match [keepUrl].
  static void disposeExcept(String keepUrl) {
    final cleanKeep = keepUrl.trim();
    final keysToRemove = _controllerCache.keys.where((k) => k != cleanKeep).toList();
    for (final k in keysToRemove) {
      final c = _controllerCache.remove(k);
      try {
        c?.dispose();
      } catch (_) {}
    }
  }

  /// Pre-warms and buffers the video start for [url] in the background.
  static Future<void> preloadUrl(String url) async {
    final cleanUrl = url.trim();
    if (cleanUrl.isEmpty) return;
    if (_controllerCache.containsKey(cleanUrl) || _inFlightUrls.contains(cleanUrl)) return;

    // Only allow 1 in-flight preload at a time to avoid decoder contention
    if (_inFlightUrls.isNotEmpty) return;

    final gen = _generation;
    _inFlightUrls.add(cleanUrl);
    VideoPlayerController? c;
    try {
      final isHls = cleanUrl.contains('.m3u8') || cleanUrl.contains('/hls/');
      final isMp4 = cleanUrl.toLowerCase().endsWith('.mp4') || cleanUrl.contains('.mp4?');

      c = VideoPlayerController.networkUrl(
        Uri.parse(cleanUrl),
        formatHint: isHls ? VideoFormat.hls : (isMp4 ? VideoFormat.other : null),
      );

      await c.initialize().timeout(const Duration(seconds: 10));
      if (gen != _generation) {
        try {
          await c.dispose();
        } catch (_) {}
        return;
      }

      await c.setLooping(false);

      // Keep maximum 1 pre-warmed controller to prevent MediaCodec exhaustion on Vivo
      while (_controllerCache.isNotEmpty) {
        final oldestKey = _controllerCache.keys.first;
        final oldest = _controllerCache.remove(oldestKey);
        try {
          oldest?.dispose();
        } catch (_) {}
      }
      _controllerCache[cleanUrl] = c;
    } catch (_) {
      try {
        await c?.dispose();
      } catch (_) {}
    } finally {
      _inFlightUrls.remove(cleanUrl);
    }
  }

  /// Disposes all cached pre-warmed controllers and cancels pending preloads.
  static void disposeAll() {
    _generation++;
    for (final c in _controllerCache.values) {
      try {
        c.dispose();
      } catch (_) {}
    }
    _controllerCache.clear();
    _inFlightUrls.clear();
  }
}
