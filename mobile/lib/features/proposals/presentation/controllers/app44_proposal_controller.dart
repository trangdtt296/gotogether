import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/proposals/data/proposals_api.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app44_proposal_controller.g.dart';

/// APP-44: mỗi lần mở lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<ProposalDetail> app44Proposal(Ref ref, int proposalId) =>
    guardApi(() => ref.watch(proposalsApiProvider).getDetail(proposalId));
