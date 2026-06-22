import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';
import '../services/audio_handler.dart';

class PlayerProvider extends ChangeNotifier {
  final WaveboxAudioHandler _handler;

  List<Song> _queue = [];
  int _currentIndex = 0;
  bool _isPlaying = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  LoopMode _loopMode = LoopMode.off;
  bool _shuffleMode = false;

  PlayerProvider(this._handler) {
    _handler.playingStream.listen((playing) {
      _isPlaying = playing;
      notifyListeners();
    });
    _handler.positionStream.listen((pos) {
      _position = pos;
      notifyListeners();
    });
    _handler.durationStream.listen((dur) {
      if (dur != null) {
        _duration = dur;
        notifyListeners();
      }
    });
    _handler.currentIndexStream.listen((idx) {
      if (idx != null && idx != _currentIndex) {
        _currentIndex = idx;
        notifyListeners();
      }
    });
  }

  List<Song> get queue => _queue;
  int get currentIndex => _currentIndex;
  Song? get currentSong =>
      _queue.isNotEmpty && _currentIndex < _queue.length
          ? _queue[_currentIndex]
          : null;
  bool get isPlaying => _isPlaying;
  Duration get position => _position;
  Duration get duration => _duration;
  LoopMode get loopMode => _loopMode;
  bool get shuffleMode => _shuffleMode;

  double get progress {
    if (_duration.inMilliseconds == 0) return 0;
    return _position.inMilliseconds / _duration.inMilliseconds;
  }

  bool get hasQueue => _queue.isNotEmpty;

  Future<void> playSongs(List<Song> songs, {int startIndex = 0}) async {
    _queue = songs;
    _currentIndex = startIndex;
    final items = songs.map(_songToMediaItem).toList();
    await _handler.loadQueue(items, startIndex);
    await _handler.play();
    notifyListeners();
  }

  Future<void> playSong(Song song) async {
    final idx = _queue.indexWhere((s) => s.id == song.id);
    if (idx >= 0) {
      await skipTo(idx);
      return;
    }
    await playSongs([song]);
  }

  Future<void> togglePlayPause() async {
    if (_isPlaying) {
      await _handler.pause();
    } else {
      await _handler.play();
    }
  }

  Future<void> skipToNext() => _handler.skipToNext();
  Future<void> skipToPrevious() => _handler.skipToPrevious();
  Future<void> skipTo(int index) => _handler.skipToQueueItem(index);
  Future<void> seek(Duration position) => _handler.seek(position);

  Future<void> seekByProgress(double progress) {
    final target =
        Duration(milliseconds: (_duration.inMilliseconds * progress).round());
    return seek(target);
  }

  Future<void> toggleRepeat() async {
    final next = {
      LoopMode.off: LoopMode.all,
      LoopMode.all: LoopMode.one,
      LoopMode.one: LoopMode.off,
    }[_loopMode]!;
    _loopMode = next;
    await _handler.setRepeatMode({
      LoopMode.off: AudioServiceRepeatMode.none,
      LoopMode.all: AudioServiceRepeatMode.all,
      LoopMode.one: AudioServiceRepeatMode.one,
    }[next]!);
    notifyListeners();
  }

  Future<void> toggleShuffle() async {
  _shuffleMode = !_shuffleMode;
  notifyListeners();

  if (_shuffleMode) {
    // Guardamos la canción actual
    final current = currentSong;
    if (current == null) return;

    // Mezclamos la cola excluyendo la canción actual
    final rest = _queue.where((s) => s.id != current.id).toList()..shuffle();
    _queue = [current, ...rest];
    _currentIndex = 0;

    // Recargamos la fuente manteniendo la canción actual al principio
    final items = _queue.map(_songToMediaItem).toList();
    await _handler.loadQueue(items, 0);
  }
}

  Future<void> addToQueue(Song song) async {
  _queue.add(song);
  final source = AudioSource.uri(
    Uri.file(song.filePath),
    tag: _songToMediaItem(song),
  );
  await (_handler.player.audioSource as ConcatenatingAudioSource).add(source);
  notifyListeners();
}

  MediaItem _songToMediaItem(Song song) => MediaItem(
        id: Uri.file(song.filePath).toString(),
        title: song.title,
        artist: song.artist,
        album: song.album,
        duration: Duration(milliseconds: song.durationMs),
        artUri: song.artworkPath != null ? Uri.file(song.artworkPath!) : null,
      );
}