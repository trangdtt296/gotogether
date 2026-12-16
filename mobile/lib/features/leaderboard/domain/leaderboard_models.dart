/// Dữ liệu APP-27 (docs/srs/APP-27.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'leaderboard_models.freezed.dart';
part 'leaderboard_models.g.dart';

@freezed
abstract class LeaderboardData with _$LeaderboardData {
  const factory LeaderboardData({
    required int cityId,
    required List<LeaderboardOption> cities,

    /// Mới nhất đứng đầu; rỗng khi thành phố chưa có mùa.
    required List<LeaderboardOption> seasons,

    /// BR-09: mùa đã kết thúc, đang chốt (MSG-27-02).
    required bool settling,

    /// Top 100 (BR-05).
    required List<LeaderboardEntry> entries,
    int? seasonId,

    /// STT 4: nhóm của người dùng ở thành phố này; null thì không có thanh ghim (BR-08).
    LeaderboardEntry? mine,
  }) = _LeaderboardData;

  factory LeaderboardData.fromJson(Map<String, dynamic> json) => _$LeaderboardDataFromJson(json);
}

@freezed
abstract class LeaderboardOption with _$LeaderboardOption {
  const factory LeaderboardOption({required int id, required String name}) = _LeaderboardOption;

  factory LeaderboardOption.fromJson(Map<String, dynamic> json) =>
      _$LeaderboardOptionFromJson(json);
}

@freezed
abstract class LeaderboardEntry with _$LeaderboardEntry {
  const factory LeaderboardEntry({
    required int groupId,
    required String name,
    required int points,

    /// null: nhóm chưa có điểm trong mùa.
    int? rank,
    String? avatarUrl,
  }) = _LeaderboardEntry;

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) => _$LeaderboardEntryFromJson(json);
}
