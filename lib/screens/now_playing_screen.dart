import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import '../providers/player_provider.dart';
import '../providers/library_provider.dart';
import '../theme.dart';
import '../widgets/artwork_widget.dart';
import '../models/song.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});
  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PlayerProvider>(
      builder: (context, player, _) {
        final song = player.currentSong;
        if (song == null) {
          return const Scaffold(
            backgroundColor: AppTheme.bg,
            body: Center(child: Text('Sin reproducción activa',
                style: TextStyle(color: AppTheme.textSecondary))),
          );
        }

        return Scaffold(
          backgroundColor: AppTheme.bg,
          body: Stack(
            children: [
              _DynamicBackground(song: song, controller: _bgController),
              SafeArea(
                child: Column(
                  children: [
                    _TopBar(song: song),
                    const Spacer(flex: 2),
                    _ArtworkHero(song: song, isPlaying: player.isPlaying),
                    const Spacer(flex: 2),
                    _SongInfoEditable(song: song),
                    const SizedBox(height: 28),
                    _ProgressSection(player: player),
                    const SizedBox(height: 20),
                    _ControlsRow(player: player),
                    const SizedBox(height: 36),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DynamicBackground extends StatelessWidget {
  final Song song;
  final AnimationController controller;

  const _DynamicBackground({required this.song, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          if (song.artworkPath != null)
            Positioned.fill(
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: Image.file(File(song.artworkPath!), fit: BoxFit.cover),
              ),
            )
          else
            Positioned.fill(
              child: AnimatedBuilder(
                animation: controller,
                builder: (_, __) => CustomPaint(
                  painter: _BgPainter(seed: song.title, progress: controller.value),
                ),
              ),
            ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.bg.withOpacity(0.55),
                    AppTheme.bg.withOpacity(0.75),
                    AppTheme.bg.withOpacity(0.97),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  final String seed;
  final double progress;
  _BgPainter({required this.seed, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rng = Random(seed.isEmpty ? 42 : seed.codeUnits.reduce((a, b) => a + b));
    final palettes = [
      [const Color(0xFF2D0066), const Color(0xFF001A4D), const Color(0xFF7B6EF6)],
      [const Color(0xFF003333), const Color(0xFF001A2B), const Color(0xFF00C9E8)],
      [const Color(0xFF330022), const Color(0xFF1A0033), const Color(0xFFE879F9)],
      [const Color(0xFF001A33), const Color(0xFF000D1A), const Color(0xFF3B82F6)],
      [const Color(0xFF331A00), const Color(0xFF1A0D00), const Color(0xFFFF6B35)],
    ];
    final palette = palettes[rng.nextInt(palettes.length)];

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()
        ..shader = LinearGradient(colors: [palette[0], palette[1]],
            begin: Alignment.topLeft, end: Alignment.bottomRight)
            .createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    for (int i = 0; i < 4; i++) {
      final paint = Paint()
        ..color = palette[2].withOpacity(0.07 + i * 0.03)
        ..style = PaintingStyle.fill;
      final path = Path();
      final yBase = size.height * (0.2 + i * 0.2);
      final wh = size.height * 0.15;
      for (double x = 0; x <= size.width; x += 3) {
        final y = yBase +
            sin((x / size.width * 2 * pi) + progress * 2 * pi * (i + 1) * 0.25) * wh;
        if (x == 0) path.moveTo(x, y); else path.lineTo(x, y);
      }
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.progress != progress;
}

class _TopBar extends StatelessWidget {
  final Song song;
  const _TopBar({required this.song});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          _GlassBtn(icon: Icons.keyboard_arrow_down_rounded, onTap: () => Navigator.pop(context)),
          const Expanded(
            child: Text('Reproduciendo',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12,
                  fontWeight: FontWeight.w500, letterSpacing: 1.5)),
          ),
          _GlassBtn(
            icon: Icons.queue_music_rounded,
            onTap: () => showModalBottomSheet(
              context: context,
              backgroundColor: AppTheme.surface,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              builder: (_) => _QueueSheet(player: context.read<PlayerProvider>()),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Icon(icon, color: AppTheme.textPrimary, size: 22),
          ),
        ),
      ),
    );
  }
}

class _ArtworkHero extends StatelessWidget {
  final Song song;
  final bool isPlaying;
  const _ArtworkHero({required this.song, required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size.width * 0.78;
    return AnimatedScale(
      scale: isPlaying ? 1.0 : 0.88,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accent.withOpacity(0.3),
              blurRadius: 60, spreadRadius: 5, offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ArtworkWidget(
          artworkPath: song.artworkPath,
          size: size,
          borderRadius: 24,
          title: song.title,
          artist: song.artist,
          animate: isPlaying,
        ),
      ),
    );
  }
}

class _SongInfoEditable extends StatelessWidget {
  final Song song;
  const _SongInfoEditable({required this.song});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(song.title,
                  style: const TextStyle(color: AppTheme.textPrimary, fontSize: 24,
                      fontWeight: FontWeight.w700, letterSpacing: -0.8, height: 1.1),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Text(song.artist,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
                if (song.album.isNotEmpty && song.album != 'Álbum desconocido')
                  Text(song.album,
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => showModalBottomSheet(
              context: context,
              backgroundColor: AppTheme.surface,
              isScrollControlled: true,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              builder: (_) => EditMetadataSheet(song: song),
            ),
            child: Container(
              width: 38, height: 38,
              decoration: BoxDecoration(
                color: AppTheme.card.withOpacity(0.6),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.border),
              ),
              child: const Icon(Icons.edit_rounded, color: AppTheme.textSecondary, size: 17),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressSection extends StatelessWidget {
  final PlayerProvider player;
  const _ProgressSection({required this.player});

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              activeTrackColor: AppTheme.accent,
              inactiveTrackColor: AppTheme.border,
              thumbColor: Colors.white,
              overlayColor: AppTheme.accent.withOpacity(0.15),
            ),
            child: Slider(
              value: player.progress.clamp(0.0, 1.0),
              onChanged: player.seekByProgress,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_fmt(player.position),
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                Text(_fmt(player.duration),
                    style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlsRow extends StatelessWidget {
  final PlayerProvider player;
  const _ControlsRow({required this.player});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CtrlBtn(icon: Icons.shuffle_rounded, size: 22, onTap: player.toggleShuffle, active: player.shuffleMode),
          _CtrlBtn(icon: Icons.skip_previous_rounded, size: 34, onTap: player.skipToPrevious, color: AppTheme.textPrimary),
          _BigPlayBtn(player: player),
          _CtrlBtn(icon: Icons.skip_next_rounded, size: 34, onTap: player.skipToNext, color: AppTheme.textPrimary),
          _RepeatBtn(player: player),
        ],
      ),
    );
  }
}

class _BigPlayBtn extends StatelessWidget {
  final PlayerProvider player;
  const _BigPlayBtn({required this.player});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: player.togglePlayPause,
      child: Container(
        width: 72, height: 72,
        decoration: BoxDecoration(
          gradient: AppTheme.accentGradient,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppTheme.accent.withOpacity(0.45), blurRadius: 30, spreadRadius: 2)],
        ),
        child: Icon(
          player.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          color: Colors.white, size: 38,
        ),
      ),
    );
  }
}

class _CtrlBtn extends StatelessWidget {
  final IconData icon;
  final double size;
  final VoidCallback onTap;
  final Color color;
  final bool active;

  const _CtrlBtn({
    required this.icon, required this.size, required this.onTap,
    this.color = AppTheme.textSecondary, this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: size, color: active ? AppTheme.accentBright : color),
      ),
    );
  }
}

class _RepeatBtn extends StatelessWidget {
  final PlayerProvider player;
  const _RepeatBtn({required this.player});

  @override
  Widget build(BuildContext context) {
    final mode = player.loopMode;
    return GestureDetector(
      onTap: player.toggleRepeat,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(
          mode == LoopMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded,
          size: 22,
          color: mode == LoopMode.off ? AppTheme.textSecondary : AppTheme.accentBright,
        ),
      ),
    );
  }
}

// ── Edit Metadata ─────────────────────────────────────────────────────────────

class EditMetadataSheet extends StatefulWidget {
  final Song song;
  const EditMetadataSheet({super.key, required this.song});
  @override
  State<EditMetadataSheet> createState() => _EditMetadataSheetState();
}

class _EditMetadataSheetState extends State<EditMetadataSheet> {
  late TextEditingController _titleCtrl;
  late TextEditingController _artistCtrl;
  late TextEditingController _albumCtrl;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.song.title);
    _artistCtrl = TextEditingController(text: widget.song.artist);
    _albumCtrl = TextEditingController(text: widget.song.album);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _artistCtrl.dispose();
    _albumCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4,
                decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            const Text('Editar información',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            _Field(label: 'Título', controller: _titleCtrl),
            const SizedBox(height: 14),
            _Field(label: 'Artista', controller: _artistCtrl),
            const SizedBox(height: 14),
            _Field(label: 'Álbum', controller: _albumCtrl),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: const BorderSide(color: AppTheme.border)),
                    ),
                    child: const Text('Cancelar', style: TextStyle(color: AppTheme.textSecondary)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Guardar', style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    await context.read<LibraryProvider>().updateSongMetadata(
      widget.song.id,
      title: _titleCtrl.text.trim(),
      artist: _artistCtrl.text.trim(),
      album: _albumCtrl.text.trim(),
    );
    if (mounted) Navigator.pop(context);
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  const _Field({required this.label, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppTheme.textSecondary,
            fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        TextField(controller: controller,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
            decoration: const InputDecoration()),
      ],
    );
  }
}

// ── Queue Sheet ───────────────────────────────────────────────────────────────

class _QueueSheet extends StatelessWidget {
  final PlayerProvider player;
  const _QueueSheet({required this.player});

  @override
  Widget build(BuildContext context) {
    final queue = player.queue;
    final current = player.currentIndex;

    return Column(
      children: [
        const SizedBox(height: 12),
        Container(width: 40, height: 4,
            decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Text('Cola de reproducción',
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: queue.length,
            itemBuilder: (context, i) {
              final song = queue[i];
              final isCurrent = i == current;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                leading: Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: isCurrent ? Border.all(color: AppTheme.accent, width: 2) : null,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: ArtworkWidget(artworkPath: song.artworkPath, size: 44, title: song.title),
                  ),
                ),
                title: Text(song.title,
                    style: TextStyle(
                        color: isCurrent ? AppTheme.accentBright : AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500)),
                subtitle: Text(song.artist,
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                trailing: isCurrent
                    ? const Icon(Icons.equalizer_rounded, color: AppTheme.accent, size: 18)
                    : null,
                onTap: () {
                  player.skipTo(i);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}