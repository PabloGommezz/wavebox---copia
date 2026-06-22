import 'package:hive/hive.dart';

part 'playlist.g.dart';

@HiveType(typeId: 1)
class Playlist extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<String> songIds;

  @HiveField(3)
  final int createdAt;

  @HiveField(4)
  String? coverArtworkPath;

  Playlist({
    required this.id,
    required this.name,
    required this.songIds,
    required this.createdAt,
    this.coverArtworkPath,
  });
}