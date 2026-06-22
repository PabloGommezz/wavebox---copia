import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../theme.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';
import '../widgets/artwork_widget.dart';

class PlaylistDetailScreen extends StatelessWidget {
  final String playlistId;
  const PlaylistDetailScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final player = context.read<PlayerProvider>();
    final pl = library.playlists.firstWhere((p) => p.id == playlistId);
    final songs = library.getSongsForPlaylist(playlistId);

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppTheme.bg,
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(pl.name,
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  ArtworkWidget(
                    artworkPath: pl.coverArtworkPath,
                    size: double.infinity,
                    borderRadius: 0,
                    title: pl.name,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, AppTheme.bg],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              if (songs.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.shuffle_rounded, color: AppTheme.accent),
                  onPressed: () {
                    final shuffled = [...songs]..shuffle();
                    player.playSongs(shuffled);
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
          if (songs.isEmpty)
            const SliverFillRemaining(
              child: Center(
                child: Text(
                  'Playlist vacía.\nAñade canciones desde la biblioteca.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: ElevatedButton.icon(
                  onPressed: () {
                    player.playSongs(songs);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Reproducir todo'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30)),
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final song = songs[i];
                  final isPlaying = player.currentSong?.id == song.id;
                  return SongTile(
                    song: song,
                    isPlaying: isPlaying,
                    onTap: () => player.playSongs(songs, startIndex: i),
                    onDelete: () => context
                        .read<LibraryProvider>()
                        .removeSongFromPlaylist(playlistId, song.id),
                    onAddToQueue: () => player.addToQueue(song),
                  );
                },
                childCount: songs.length,
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ],
      ),
      bottomSheet: const Padding(
        padding: EdgeInsets.only(bottom: 8),
        child: MiniPlayer(),
      ),
    );
  }
}