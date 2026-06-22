import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../theme.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';
import 'add_to_playlist_sheet.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _searchCtrl = TextEditingController();
  bool _searchVisible = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: _searchVisible
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                onChanged: library.setSearch,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Buscar canciones…',
                  hintStyle: TextStyle(color: AppTheme.textMuted),
                  border: InputBorder.none,
                ),
              )
            : const Text('Biblioteca'),
        actions: [
          IconButton(
            icon: Icon(
                _searchVisible ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () {
              setState(() => _searchVisible = !_searchVisible);
              if (!_searchVisible) {
                library.setSearch('');
                _searchCtrl.clear();
              }
            },
          ),
          if (library.isLoading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppTheme.accent),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.add_rounded, color: AppTheme.accent),
              tooltip: 'Importar canciones',
              onPressed: () => _importSongs(context, library),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: library.isEmpty
                ? _EmptyState(onImport: () => _importSongs(context, library))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: library.songs.length,
                    itemBuilder: (context, i) {
                      final song = library.songs[i];
                      final isPlaying = player.currentSong?.id == song.id;
                      return SongTile(
                        song: song,
                        isPlaying: isPlaying,
                        onTap: () =>
                            player.playSongs(library.songs, startIndex: i),
                        onDelete: () =>
                            _confirmDelete(context, library, song.id),
                        onAddToPlaylist: () =>
                            _showAddToPlaylist(context, song.id),
                        onAddToQueue: () {
                          player.addToQueue(song);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Añadido a la cola'),
                              duration: Duration(seconds: 1),
                              backgroundColor: AppTheme.card,
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
          const MiniPlayer(),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Future<void> _importSongs(
      BuildContext context, LibraryProvider library) async {
    final count = await library.importSongs();
    if (!mounted) return;
    if (count > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '$count canción${count != 1 ? 'es' : ''} importada${count != 1 ? 's' : ''}'),
          backgroundColor: AppTheme.card,
        ),
      );
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, LibraryProvider library, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Eliminar canción',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
            'Se eliminará de la biblioteca y de todas las playlists.',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (ok == true) await library.deleteSong(id);
  }

  void _showAddToPlaylist(BuildContext context, String songId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => AddToPlaylistSheet(songId: songId),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onImport;
  const _EmptyState({required this.onImport});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.library_music_rounded,
                color: Colors.white, size: 40),
          ),
          const SizedBox(height: 20),
          const Text('Tu biblioteca está vacía',
              style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Importa canciones MP3 de tu dispositivo',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: onImport,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Importar música'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30)),
            ),
          ),
        ],
      ),
    );
  }
}
