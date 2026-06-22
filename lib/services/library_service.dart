import 'dart:io';
import 'dart:typed_data';
import 'package:audiotags/audiotags.dart';
import 'package:file_picker/file_picker.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../models/song.dart';
import '../models/playlist.dart';

class LibraryService {
  static const _songsBox = 'songs';
  static const _playlistsBox = 'playlists';
  static const _uuid = Uuid();

  static Box<Song> get _songs => Hive.box<Song>(_songsBox);
  static Box<Playlist> get _playlists => Hive.box<Playlist>(_playlistsBox);

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SongAdapter());
    Hive.registerAdapter(PlaylistAdapter());
    await Hive.openBox<Song>(_songsBox);
    await Hive.openBox<Playlist>(_playlistsBox);
  }

  static List<Song> getAllSongs() {
    final songs = _songs.values.toList();
    songs.sort((a, b) => a.title.compareTo(b.title));
    return songs;
  }

  static Song? getSong(String id) => _songs.get(id);

  static Future<List<Song>> importSongs() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: true,
    );
    if (result == null) return [];

    final appDir = await getApplicationDocumentsDirectory();
    final musicDir = Directory(p.join(appDir.path, 'music'));
    final artDir = Directory(p.join(appDir.path, 'artwork'));
    await musicDir.create(recursive: true);
    await artDir.create(recursive: true);

    final imported = <Song>[];

    for (final file in result.files) {
      if (file.path == null) continue;

      final existing = _songs.values.where(
        (s) => p.basename(s.filePath) == p.basename(file.path!),
      );
      if (existing.isNotEmpty) continue;

      final destPath = p.join(musicDir.path, p.basename(file.path!));
      await File(file.path!).copy(destPath);

      final meta = await _readMetadata(destPath);
      final id = _uuid.v4();

      String? artworkPath;
      if (meta.artwork != null) {
        artworkPath = p.join(artDir.path, '$id.jpg');
        await File(artworkPath).writeAsBytes(meta.artwork!);
      }

      final song = Song(
        id: id,
        title: meta.title ?? _titleFromFilename(file.name),
        artist: meta.artist ?? 'Artista desconocido',
        album: meta.album ?? 'Álbum desconocido',
        filePath: destPath,
        durationMs: meta.durationMs,
        artworkPath: artworkPath,
        addedAt: DateTime.now().millisecondsSinceEpoch,
      );

      await _songs.put(id, song);
      imported.add(song);
    }

    return imported;
  }

  static Future<void> updateSongMetadata(
    String id, {
    required String title,
    required String artist,
    required String album,
  }) async {
    final song = _songs.get(id);
    if (song == null) return;
    final updated = Song(
      id: song.id,
      title: title.isEmpty ? song.title : title,
      artist: artist.isEmpty ? song.artist : artist,
      album: album.isEmpty ? song.album : album,
      filePath: song.filePath,
      durationMs: song.durationMs,
      artworkPath: song.artworkPath,
      addedAt: song.addedAt,
    );
    await _songs.put(id, updated);
  }

  static Future<void> deleteSong(String id) async {
    final song = _songs.get(id);
    if (song == null) return;

    for (final pl in _playlists.values) {
      if (pl.songIds.contains(id)) {
        pl.songIds.remove(id);
        await pl.save();
      }
    }

    try {
      await File(song.filePath).delete();
      if (song.artworkPath != null) await File(song.artworkPath!).delete();
    } catch (_) {}

    await _songs.delete(id);
  }

  static List<Playlist> getAllPlaylists() {
    final pls = _playlists.values.toList();
    pls.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return pls;
  }

  static Future<Playlist> createPlaylist(String name) async {
    final id = _uuid.v4();
    final pl = Playlist(
      id: id,
      name: name,
      songIds: [],
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _playlists.put(id, pl);
    return pl;
  }

  static Future<void> deletePlaylist(String id) async {
    await _playlists.delete(id);
  }

  static Future<void> renamePlaylist(String id, String newName) async {
    final pl = _playlists.get(id);
    if (pl == null) return;
    pl.name = newName;
    await pl.save();
  }

  static Future<void> addSongToPlaylist(String playlistId, String songId) async {
    final pl = _playlists.get(playlistId);
    if (pl == null) return;
    if (!pl.songIds.contains(songId)) {
      pl.songIds.add(songId);
      _updatePlaylistCover(pl);
      await pl.save();
    }
  }

  static Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final pl = _playlists.get(playlistId);
    if (pl == null) return;
    pl.songIds.remove(songId);
    _updatePlaylistCover(pl);
    await pl.save();
  }

  static void _updatePlaylistCover(Playlist pl) {
    if (pl.songIds.isEmpty) {
      pl.coverArtworkPath = null;
      return;
    }
    final firstSong = _songs.get(pl.songIds.first);
    pl.coverArtworkPath = firstSong?.artworkPath;
  }

  static List<Song> getSongsForPlaylist(String playlistId) {
    final pl = _playlists.get(playlistId);
    if (pl == null) return [];
    return pl.songIds.map((id) => _songs.get(id)).whereType<Song>().toList();
  }

  static Future<_MetaResult> _readMetadata(String path) async {
    try {
      final tag = await AudioTags.read(path);
      Uint8List? artBytes;
      if (tag?.pictures != null && tag!.pictures.isNotEmpty) {
        artBytes = tag.pictures.first.bytes;
      }
      return _MetaResult(
        title: tag?.title,
        artist: tag?.trackArtist,
        album: tag?.album,
        durationMs: tag?.duration != null ? (tag!.duration! * 1000).toInt() : 0,
        artwork: artBytes,
      );
    } catch (_) {
      return _MetaResult(durationMs: 0);
    }
  }

  static String _titleFromFilename(String filename) {
    final base = p.basenameWithoutExtension(filename);
    return base.replaceAll(RegExp(r'[-_]'), ' ').trim();
  }
}

class _MetaResult {
  final String? title;
  final String? artist;
  final String? album;
  final int durationMs;
  final Uint8List? artwork;

  _MetaResult({
    this.title,
    this.artist,
    this.album,
    required this.durationMs,
    this.artwork,
  });
}