import 'package:hive/hive.dart';

part 'song.g.dart';

@HiveType(typeId: 0)
class Song extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String artist;

  @HiveField(3)
  final String album;

  @HiveField(4)
  final String filePath;

  @HiveField(5)
  final int durationMs;

  @HiveField(6)
  final String? artworkPath;

  @HiveField(7)
  final int addedAt;

  Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.filePath,
    required this.durationMs,
    this.artworkPath,
    required this.addedAt,
  });

  String get durationFormatted {
    final totalSecs = durationMs ~/ 1000;
    final m = totalSecs ~/ 60;
    final s = totalSecs % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Song copyWith({String? artworkPath}) => Song(
        id: id,
        title: title,
        artist: artist,
        album: album,
        filePath: filePath,
        durationMs: durationMs,
        artworkPath: artworkPath ?? this.artworkPath,
        addedAt: addedAt,
      );
}