/// Dữ liệu APP-29 (docs/srs/APP-29.md).
library;

import 'package:freezed_annotation/freezed_annotation.dart';

part 'proposal_models.freezed.dart';
part 'proposal_models.g.dart';

enum ProposalDifficulty {
  @JsonValue('EASY')
  easy,
  @JsonValue('MEDIUM')
  medium,
  @JsonValue('HARD')
  hard,
}

@freezed
abstract class ProposalForm with _$ProposalForm {
  const factory ProposalForm({
    required int weeklyLimit,

    /// E4
    required bool limitReached,

    /// A1: đề xuất đang sửa.
    ProposalDraft? draft,
  }) = _ProposalForm;

  factory ProposalForm.fromJson(Map<String, dynamic> json) => _$ProposalFormFromJson(json);
}

@freezed
abstract class ProposalDraft with _$ProposalDraft {
  const factory ProposalDraft({
    required int id,
    required String title,
    required String description,
    required int cityId,
    required bool free,
    required bool showName,
    double? latitude,
    double? longitude,
    String? address,
    ProposalDifficulty? difficulty,
    String? reviewerNote,
  }) = _ProposalDraft;

  factory ProposalDraft.fromJson(Map<String, dynamic> json) => _$ProposalDraftFromJson(json);
}

@freezed
abstract class SaveProposalRequest with _$SaveProposalRequest {
  const factory SaveProposalRequest({
    required String title,
    required String description,
    required int cityId,
    required bool free,
    required bool showName,
    double? latitude,
    double? longitude,
    String? address,
    ProposalDifficulty? difficulty,
  }) = _SaveProposalRequest;

  factory SaveProposalRequest.fromJson(Map<String, dynamic> json) =>
      _$SaveProposalRequestFromJson(json);
}

@freezed
abstract class ProposalCreated with _$ProposalCreated {
  const factory ProposalCreated({required int id}) = _ProposalCreated;

  factory ProposalCreated.fromJson(Map<String, dynamic> json) => _$ProposalCreatedFromJson(json);
}
