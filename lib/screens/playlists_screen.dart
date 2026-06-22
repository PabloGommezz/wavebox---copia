import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../theme.dart';
import '../widgets/artwork_widget.dart';
import '../widgets/mini_player.dart';
import 'playlist_detail_screen.dart';

class PlaylistsScreen extends StatelessWidget {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Playlists'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppTheme.accent),
            onPressed: () => _createPlaylist(context, library),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: library.playlists.isEmpty
                ? _EmptyState(onCreate: () => _createPlaylist(context, library))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: library.playlists.length,
                    itemBuilder: (context, i) {
                      final pl = library.playlists[i];
                      return _PlaylistCard(
                        name: pl.name,
                        songCount: pl.songIds.length,
                        coverPath: pl.coverArtworkPath,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PlaylistDetailScreen(playlistId: pl.id),
                          ),
                        ),
                        onDelete: () => _confirmDelete(context, library, pl.id),
                        onRename: () =>
                            _renamePlaylist(context, library, pl.id, pl.name),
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

  Future<void> _createPlaylist(BuildContext context, LibraryProvider library) async {
    final name = await _nameDialog(context, title: 'Nueva playlist');
    if (name != null && name.isNotEmpty) await library.createPlaylist(name);
  }

  Future<void> _renamePlaylist(BuildContext context, LibraryProvider library,
      String id, String current) async {
    final name = await _nameDialog(context, title: 'Renombrar', initial: current);
    if (name != null && name.isNotEmpty) await library.renamePlaylist(id, name);
  }

  Future<void> _confirmDelete(
      BuildContext context, LibraryProvider library, String id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Eliminar playlist',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('Las canciones no se eliminarán de la biblioteca.',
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
    if (ok == true) await library.deletePlaylist(id);
  }

  Future<String?> _nameDialog(BuildContext context,
      {required String title, String initial = ''}) {
    final ctrl = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(color: AppTheme.textPrimary)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Nombre de la playlist',
            hintStyle: TextStyle(color: AppTheme.textMuted),
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppTheme.border)),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: AppTheme.accent)),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(context, ctrl.text.trim()),
            child: const Text('Guardar',
                style: TextStyle(color: AppTheme.accent)),
          ),
        ],
      ),
    );
  }
}

class _PlaylistCard extends StatelessWidget {
  final String name;
  final int songCount;
  final String? coverPath;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onRename;

  const _PlaylistCard({
    required this.name,
    required this.songCount,
    this.coverPath,
    required this.onTap,
    required this.onDelete,
    required this.onRename,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            ArtworkWidget(
                artworkPath: coverPath, size: 60, borderRadius: 10, title: name),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                  const SizedBox(height: 4),
                  Text('$songCount canción${songCount != 1 ? 'es' : ''}',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded,
                  color: AppTheme.textMuted, size: 20),
              color: AppTheme.surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              onSelected: (v) {
                if (v == 'rename') onRename();
                if (v == 'delete') onDelete();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: 'rename',
                  child: Row(children: [
                    Icon(Icons.edit_rounded, size: 16, color: AppTheme.textPrimary),
                    SizedBox(width: 8),
                    Text('Renombrar',
                        style: TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
                  ]),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    Icon(Icons.delete_outline_rounded,
                        size: 16, color: Colors.redAccent),
                    SizedBox(width: 8),
                    Text('Eliminar',
                        style: TextStyle(color: Colors.redAccent, fontSize: 13)),
                  ]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onCreate;
  const _EmptyState({required this.onCreate});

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
            child: const Icon(Icons.queue_music_rounded,
                color: Colors.white, size: 40),
          ),
          const SizedBox(height: 20),
          const Text('Sin playlists todavía',
              style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Crea tu primera playlist',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: onCreate,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Crear playlist'),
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