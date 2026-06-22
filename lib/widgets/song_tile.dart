import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../models/song.dart';
import '../theme.dart';
import 'artwork_widget.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;
  final bool isPlaying;
  final bool showArtwork;
  final VoidCallback? onDelete;
  final VoidCallback? onAddToPlaylist;
  final VoidCallback? onAddToQueue;
  final VoidCallback? onEdit;

  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.isPlaying = false,
    this.showArtwork = true,
    this.onDelete,
    this.onAddToPlaylist,
    this.onAddToQueue,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final tile = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      splashColor: AppTheme.accent.withOpacity(0.08),
      highlightColor: AppTheme.accent.withOpacity(0.04),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            if (showArtwork) ...[
              ArtworkWidget(
                artworkPath: song.artworkPath,
                size: 50,
                borderRadius: 10,
                title: song.title,
                artist: song.artist,
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: TextStyle(
                      color: isPlaying ? AppTheme.accentBright : AppTheme.textPrimary,
                      fontWeight: isPlaying ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                      letterSpacing: -0.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    song.artist,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (isPlaying) const _AnimatedBars(),
            if (!isPlaying)
              Text(song.durationFormatted,
                  style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            const SizedBox(width: 4),
            _MoreMenu(
              song: song,
              onDelete: onDelete,
              onAddToPlaylist: onAddToPlaylist,
              onAddToQueue: onAddToQueue,
              onEdit: onEdit,
            ),
          ],
        ),
      ),
    );

    if (onDelete == null) return tile;

    return Slidable(
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.4,
        children: [
          if (onAddToQueue != null)
            SlidableAction(
              onPressed: (_) => onAddToQueue!(),
              backgroundColor: AppTheme.accentAlt.withOpacity(0.85),
              foregroundColor: Colors.white,
              icon: Icons.queue_music_rounded,
              label: 'Cola',
              borderRadius: BorderRadius.circular(12),
            ),
          if (onDelete != null)
            SlidableAction(
              onPressed: (_) => onDelete!(),
              backgroundColor: AppTheme.error.withOpacity(0.85),
              foregroundColor: Colors.white,
              icon: Icons.delete_rounded,
              label: 'Eliminar',
              borderRadius: BorderRadius.circular(12),
            ),
        ],
      ),
      child: tile,
    );
  }
}

class _MoreMenu extends StatelessWidget {
  final Song song;
  final VoidCallback? onDelete;
  final VoidCallback? onAddToPlaylist;
  final VoidCallback? onAddToQueue;
  final VoidCallback? onEdit;

  const _MoreMenu({
    required this.song,
    this.onDelete,
    this.onAddToPlaylist,
    this.onAddToQueue,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert_rounded, size: 18, color: AppTheme.textMuted),
      onSelected: (value) {
        if (value == 'delete') onDelete?.call();
        if (value == 'playlist') onAddToPlaylist?.call();
        if (value == 'queue') onAddToQueue?.call();
        if (value == 'edit') onEdit?.call();
      },
      itemBuilder: (_) => [
        if (onAddToQueue != null)
          const PopupMenuItem(value: 'queue',
              child: _MenuItem(icon: Icons.queue_music_rounded, label: 'Añadir a la cola')),
        if (onAddToPlaylist != null)
          const PopupMenuItem(value: 'playlist',
              child: _MenuItem(icon: Icons.playlist_add_rounded, label: 'Añadir a playlist')),
        if (onEdit != null)
          const PopupMenuItem(value: 'edit',
              child: _MenuItem(icon: Icons.edit_rounded, label: 'Editar info')),
        if (onDelete != null) ...[
          const PopupMenuDivider(),
          const PopupMenuItem(value: 'delete',
              child: _MenuItem(icon: Icons.delete_outline_rounded, label: 'Eliminar', color: AppTheme.error)),
        ],
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MenuItem({required this.icon, required this.label, this.color = AppTheme.textPrimary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _AnimatedBars extends StatefulWidget {
  const _AnimatedBars();
  @override
  State<_AnimatedBars> createState() => _AnimatedBarsState();
}

class _AnimatedBarsState extends State<_AnimatedBars> with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) => AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 280 + i * 120),
    )..repeat(reverse: true));
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(3, (i) => AnimatedBuilder(
          animation: _controllers[i],
          builder: (_, __) => Container(
            width: 3,
            height: 5 + _controllers[i].value * 11,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        )),
        const SizedBox(width: 8),
      ],
    );
  }
}