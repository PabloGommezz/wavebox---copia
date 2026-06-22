import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../theme.dart';
import '../widgets/artwork_widget.dart';

class AddToPlaylistSheet extends StatelessWidget {
  final String songId;
  const AddToPlaylistSheet({super.key, required this.songId});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Añadir a playlist',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w700)),
                ),
                TextButton.icon(
                  onPressed: () async {
                    Navigator.pop(context);
                    final ctrl = TextEditingController();
                    final name = await showDialog<String>(
                      context: context,
                      builder: (_) => AlertDialog(
                        backgroundColor: AppTheme.card,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        title: const Text('Nueva playlist',
                            style: TextStyle(color: AppTheme.textPrimary)),
                        content: TextField(
                          controller: ctrl,
                          autofocus: true,
                          style: const TextStyle(color: AppTheme.textPrimary),
                          decoration: const InputDecoration(
                            hintText: 'Nombre',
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
                            onPressed: () =>
                                Navigator.pop(context, ctrl.text.trim()),
                            child: const Text('Crear',
                                style: TextStyle(color: AppTheme.accent)),
                          ),
                        ],
                      ),
                    );
                    if (name != null && name.isNotEmpty) {
                      final pl = await library.createPlaylist(name);
                      await library.addSongToPlaylist(pl.id, songId);
                    }
                  },
                  icon: const Icon(Icons.add_rounded, size: 18, color: AppTheme.accent),
                  label: const Text('Nueva', style: TextStyle(color: AppTheme.accent)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (library.playlists.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text('No tienes playlists todavía.',
                      style: TextStyle(color: AppTheme.textSecondary)),
                ),
              )
            else
              ...library.playlists.map((pl) {
                final alreadyIn = pl.songIds.contains(songId);
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ArtworkWidget(
                      artworkPath: pl.coverArtworkPath,
                      size: 44,
                      borderRadius: 8,
                      title: pl.name),
                  title: Text(pl.name,
                      style: const TextStyle(
                          color: AppTheme.textPrimary, fontSize: 14)),
                  subtitle: Text('${pl.songIds.length} canciones',
                      style: const TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12)),
                  trailing: alreadyIn
                      ? const Icon(Icons.check_circle_rounded,
                          color: AppTheme.accent, size: 20)
                      : const Icon(Icons.add_circle_outline_rounded,
                          color: AppTheme.textMuted, size: 20),
                  onTap: alreadyIn
                      ? null
                      : () async {
                          await library.addSongToPlaylist(pl.id, songId);
                          if (context.mounted) Navigator.pop(context);
                        },
                );
              }),
          ],
        ),
      ),
    );
  }
}