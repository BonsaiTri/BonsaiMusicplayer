// MusicFolderService: folder-first library — set a root folder, scan,
// incremental rescan skips unchanged files, new files get added.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:music_player/core/services/artwork_service.dart';
import 'package:music_player/core/services/file_lock_manager.dart';
import 'package:music_player/core/services/file_service.dart';
import 'package:music_player/core/services/metadata_service.dart';
import 'package:music_player/database/database.dart';
import 'package:music_player/database/repositories/library_repository.dart';
import 'package:music_player/database/repositories/playlist_settings_history_repository.dart';
import 'package:music_player/features/media_import/domain/import_service.dart';
import 'package:music_player/features/media_import/domain/music_folder_service.dart';

/// 1 s of silence as a valid WAV (16-bit PCM mono).
List<int> _wavBytes({int seconds = 1}) {
  final byteRate = 44100 * 2;
  final dataLen = seconds * byteRate;
  final b = BytesBuilder();
  void u32(int v) {
    b.addByte(v & 0xff);
    b.addByte((v >> 8) & 0xff);
    b.addByte((v >> 16) & 0xff);
    b.addByte((v >> 24) & 0xff);
  }
  void u16(int v) {
    b.addByte(v & 0xff);
    b.addByte((v >> 8) & 0xff);
  }
  void ascii(String s) => b.add(s.codeUnits);
  ascii('RIFF');
  u32(36 + dataLen);
  ascii('WAVE');
  ascii('fmt ');
  u32(16);
  u16(1);
  u16(1);
  u32(44100);
  u32(byteRate);
  u16(2);
  u16(16);
  ascii('data');
  u32(dataLen);
  b.addByte(0);
  b.add(Uint8List(dataLen - 1));
  return b.toBytes();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory temp;
  late Directory musicFolder;
  late FileService files;
  late AppDatabase db;
  late MusicFolderService service;

  setUp(() async {
    temp = Directory.systemTemp.createTempSync('music_folder_');
    musicFolder = Directory(p.join(temp.path, 'Music'))..createSync();
    files = FileService(p.join(temp.path, 'data'));
    db = AppDatabase.withFile(
        File(p.join(files.databaseDir, 'test.sqlite')));
    final tracks = TrackRepository(db);
    final importer = ImportService(
      files: files,
      metadata: MetadataService(binDir: files.binDir),
      artwork: ArtworkService(db, files),
      tracks: tracks,
      artists: ArtistRepository(db),
      albums: AlbumRepository(db),
      genres: GenreRepository(db),
      locks: FileLockManager(),
      db: db,
    );
    service = MusicFolderService(
      settings: SettingsRepository(db),
      importer: importer,
      tracks: tracks,
      files: files,
    );
  });

  tearDown(() async {
    await db.close();
    temp.deleteSync(recursive: true);
  });

  test('rescan without a folder throws', () async {
    expect(service.rescan(), throwsA(isA<StateError>()));
  });

  test('rescan imports everything in the folder', () async {
    File(p.join(musicFolder.path, 'a.wav'))
        .writeAsBytesSync(_wavBytes());
    Directory(p.join(musicFolder.path, 'sub'))..createSync();
    File(p.join(musicFolder.path, 'sub', 'b.wav'))
        .writeAsBytesSync(_wavBytes(seconds: 2));
    File(p.join(musicFolder.path, 'notes.txt'))
        .writeAsStringSync('not audio');

    await service.setFolder(musicFolder.path);
    final result = await service.rescan();
    expect(result.scanned, 2);
    expect(result.added, 2);
    expect(result.errors, 0);
  });

  test('second rescan adds nothing (incremental skip)', () async {
    File(p.join(musicFolder.path, 'a.wav'))
        .writeAsBytesSync(_wavBytes());
    await service.setFolder(musicFolder.path);
    await service.rescan();

    final again = await service.rescan();
    expect(again.scanned, 1);
    expect(again.added, 0);
    expect(again.skippedUnchanged, 1);
  });

  test('new file dropped into the folder is picked up', () async {
    File(p.join(musicFolder.path, 'a.wav'))
        .writeAsBytesSync(_wavBytes());
    await service.setFolder(musicFolder.path);
    await service.rescan();

    File(p.join(musicFolder.path, 'b.wav'))
        .writeAsBytesSync(_wavBytes(seconds: 2));
    final result = await service.rescan();
    expect(result.scanned, 2);
    expect(result.added, 1);
    expect(result.skippedUnchanged, 1);
  });

  test('changed file (size differs) is re-imported as candidate', () async {
    File(p.join(musicFolder.path, 'a.wav'))
        .writeAsBytesSync(_wavBytes());
    await service.setFolder(musicFolder.path);
    await service.rescan();

    File(p.join(musicFolder.path, 'a.wav'))
        .writeAsBytesSync(_wavBytes(seconds: 3));
    final result = await service.rescan();
    // The changed file is a candidate; the content hash differs so the
    // importer treats it as a new track (or duplicate — either way it is
    // not skipped as "unchanged").
    expect(result.skippedUnchanged, 0);
    expect(result.added + result.duplicates + result.errors, 1);
  });

  test('missing folder raises a clear error', () async {
    await service.setFolder(p.join(temp.path, 'gone'));
    expect(service.rescan(), throwsA(isA<FileSystemException>()));
  });

  test('resolvePickedFolder maps SAF tree URIs to real paths', () {
    expect(
        MusicFolderService.resolvePickedFolder(
            'content://com.android.externalstorage.documents/tree/primary%3AMusic'),
        '/storage/emulated/0/Music');
    expect(
        MusicFolderService.resolvePickedFolder(
            'content://com.android.externalstorage.documents/tree/primary%3ADownload%2FMusic'),
        '/storage/emulated/0/Download/Music');
    expect(
        MusicFolderService.resolvePickedFolder(
            'content://com.android.externalstorage.documents/tree/1234-5678%3AMusic'),
        isNull);
    expect(
        MusicFolderService.resolvePickedFolder('/home/user/Music'),
        '/home/user/Music');
  });
}