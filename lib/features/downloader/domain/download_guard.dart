import 'package:flutter/services.dart';

import 'package:music_player/features/downloader/domain/download_engine.dart';

/// Android implementation of [DownloadProcessGuard]: asks a tiny platform
/// plugin to run/stop [DownloadGuardService] (a foreground service that
/// keeps the process alive while downloads run in the background).
class AndroidDownloadGuard implements DownloadProcessGuard {
  AndroidDownloadGuard({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('music_player/download_guard');

  final MethodChannel _channel;

  @override
  Future<void> start() => _channel.invokeMethod('guard_start');

  @override
  Future<void> stop() => _channel.invokeMethod('guard_stop');
}