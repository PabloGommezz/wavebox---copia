import 'package:flutter/foundation.dart';
import '../models/song.dart';
import '../models/playlist.dart';
import '../services/library_service.dart';

class LibraryProvider extends ChangeNotifier {
  List<Song> _songs = [];
  List<Playlist> _playlists = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Song> get songs => _searchQuery.isEmpty
      ? _songs
      : _songs
          .where((s) =>
              s.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              s.artist.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              s.album.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();

  List<Playlist> get playlists => _playlists;
  bool get isLoading => _isLoading;
  bool get isEmpty => _songs.isEmpty;

  void load() {
    _songs = LibraryService.getAllSongs();
    _playlists = LibraryService.getAllPlaylists();
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<int> importSongs() async {
    _isLoading = true;
    notifyListeners();
    try {
      final imported = await LibraryService.importSongs();
      _songs = LibraryService.getAllSongs();
      notifyListeners();
      return imported.length;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteSong(String id) async {
    await LibraryService.deleteSong(id);
    _songs = LibraryService.getAllSongs();
    notifyListeners();
  }

  Future<void> updateSongMetadata(
    String id, {
    required String title,
    required String artist,
    required String album,
  }) async {
    await LibraryService.updateSongMetadata(id,
        title: title, artist: artist, album: album);
    _songs = LibraryService.getAllSongs();
    notifyListeners();
  }

  Future<Playlist> createPlaylist(String name) async {
    final pl = await LibraryService.createPlaylist(name);
    _playlists = LibraryService.getAllPlaylists();
    notifyListeners();
    return pl;
  }

  Future<void> deletePlaylist(String id) async {
    await LibraryService.deletePlaylist(id);
    _playlists = LibraryService.getAllPlaylists();
    notifyListeners();
  }

  Future<void> renamePlaylist(String id, String newName) async {
    await LibraryService.renamePlaylist(id, newName);
    _playlists = LibraryService.getAllPlaylists();
    notifyListeners();
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    await LibraryService.addSongToPlaylist(playlistId, songId);
    _playlists = LibraryService.getAllPlaylists();
    notifyListeners();
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    await LibraryService.removeSongFromPlaylist(playlistId, songId);
    _playlists = LibraryService.getAllPlaylists();
    notifyListeners();
  }

  List<Song> getSongsForPlaylist(String playlistId) {
    return LibraryService.getSongsForPlaylist(playlistId);
  }

  Map<String, List<Song>> get songsByArtist {
    final map = <String, List<Song>>{};
    for (final s in _songs) {
      map.putIfAbsent(s.artist, () => []).add(s);
    }
    return map;
  }

  Map<String, List<Song>> get songsByAlbum {
    final map = <String, List<Song>>{};
    for (final s in _songs) {
      map.putIfAbsent(s.album, () => []).add(s);
    }
    return map;
  }
}