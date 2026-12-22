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

/// APP-28: điểm và hạng của một nhóm trong một mùa (docs/srs/APP-28.md).
@freezed
abstract class GroupRankData with _$GroupRankData {
  const factory GroupRankData({
    required int groupId,
    required String name,
    required int memberCount,
    required String cityName,
    required int points,
    required int stampCount,

    /// A1: nhóm của người xem.
    required bool mine,

    /// BR-02: đủ các tuần của mùa.
    required List<GroupRankWeek> weeks,
    required ScoringRule scoring,
    String? avatarUrl,
    int? seasonId,
    String? seasonName,

    /// null: chưa có điểm.
    int? rank,
    int? currentWeekNo,
  }) = _GroupRankData;

  factory GroupRankData.fromJson(Map<String, dynamic> json) => _$GroupRankDataFromJson(json);
}

@freezed
abstract class GroupRankWeek with _$GroupRankWeek {
  const factory GroupRankWeek({
    required int weekNo,

    /// null: tuần chưa tới.
    int? points,
  }) = _GroupRankWeek;

  factory GroupRankWeek.fromJson(Map<String, dynamic> json) => _$GroupRankWeekFromJson(json);
}

@freezed
abstract class ScoringRule with _$ScoringRule {
  const factory ScoringRule({required int easy, required int medium, required int hard}) =
      _ScoringRule;

  factory ScoringRule.fromJson(Map<String, dynamic> json) => _$ScoringRuleFromJson(json);
}
