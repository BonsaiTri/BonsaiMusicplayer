import 'dart:io';

import 'package:music_player/core/services/file_service.dart';
import 'package:music_player/database/repositories/library_repository.dart';
import 'package:music_player/database/repositories/playlist_settings_history_repository.dart';
import 'package:music_player/features/media_import/domain/import_service.dart';

/// Outcome of a music-folder rescan.
class MusicFolderRescanResult {
  const MusicFolderRescanResult({
    required this.scanned,
    required this.added,
    required this.skippedUnchanged,
    required this.duplicates,
    required this.errors,
  });

  /// Audio files found in the folder (recursive).
  final int scanned;

  /// New tracks added to the library.
  final int added;

  /// Files already in the library with an identical size (not re-hashed).
  final int skippedUnchanged;

  /// Candidates that turned out to be duplicates by content hash.
  final int duplicates;

  /// Files that failed to import.
  final int errors;

  String get summary {
    final parts = [
      '$added track(s) added',
      if (skippedUnchanged > 0) '$skippedUnchanged already in library',
      if (duplicates > 0) '$duplicates duplicate(s)',
      if (errors > 0) '$errors error(s)',
    ];
    return parts.join(' · ');
  }
}

/// The folder-first library: the user picks ONE root folder (e.g.
/// `/storage/emulated/0/Music`), drops audio files there, and the app
/// populates the library from it.
///
/// The folder path is persisted in the settings table and rescanned on
/// demand (and at startup). Rescans are incremental: files already in the
/// library whose size is unchanged are skipped without re-hashing, so a
/// large library only pays for new or changed files.
class MusicFolderService {
  MusicFolderService({
    required this.settings,
    required this.importer,
    required this.tracks,
    required this.files,
  });

  /// Settings key holding the absolute folder path.
  static const String settingsKey = 'library.musicFolder';

  final SettingsRepository settings;
  final ImportService importer;
  final TrackRepository tracks;
  final FileService files;

  /// The configured folder, or null when none is set.
  Future<String?> getFolder() async {
    final value = await settings.get(settingsKey);
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> setFolder(String path) => settings.set(settingsKey, path);

  /// Forgets the folder. The library and files are untouched.
  Future<void> clear() => settings.delete(settingsKey);

  /// Scans the configured folder and imports everything new.
  ///
  /// Throws [StateError] when no folder is set and [FileSystemException]
  /// when the configured folder no longer exists.
  Future<MusicFolderRescanResult> rescan({
    void Function(int done, int total, String current)? onProgress,
  }) async {
    final folder = await getFolder();
    if (folder == null) throw StateError('No music folder set');
    final dir = Directory(folder);
    if (!dir.existsSync()) {
      throw FileSystemException('Music folder no longer exists', folder);
    }

    final all = await importer.scanDirectory(folder);

    // Incremental filter: skip files whose library record still matches
    // by path and size (no hashing needed for untouched files).
    final known = <String, int?>{
      for (final t in await tracks.allTracks()) t.filePath: t.fileSize,
    };
    final candidates = <String>[];
    var unchanged = 0;
    for (final path in all) {
      if (known.containsKey(path)) {
        int currentSize = -2; // sentinel: unreadable files never match
        try {
          currentSize = File(path).lengthSync();
        } catch (_) {
          // Unreadable file: keep it as a candidate so the import reports it.
        }
        if (known[path] == currentSize) {
          unchanged++;
          continue;
        }
      }
      candidates.add(path);
    }

    final result = candidates.isEmpty
        ? const ImportResult()
        : await importer.importPaths(candidates, onProgress: onProgress);

    return MusicFolderRescanResult(
      scanned: all.length,
      added: result.added,
      skippedUnchanged: unchanged,
      duplicates: result.duplicates,
      errors: result.errors,
    );
  }

  /// Maps a folder picked through the Android SAF document picker back to
  /// a real filesystem path. Tree URIs over the primary ("internal")
  /// storage map deterministically to `/storage/emulated/0/...`; anything
  /// else (SD cards, remote providers) returns null — the caller should
  /// ask the user for a plain path instead.
  static String? resolvePickedFolder(String picked) {
    const treePrefix = 'content://com.android.externalstorage.documents/tree/';
    if (picked.startsWith(treePrefix)) {
      final docId = Uri.decodeComponent(picked.substring(treePrefix.length));
      if (docId.startsWith('primary:')) {
        final rest = docId.substring('primary:'.length);
        return rest.isEmpty ? '/storage/emulated/0' : '/storage/emulated/0/$rest';
      }
      return null;
    }
    return picked;
  }
}