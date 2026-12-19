import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/proposals/data/proposals_api.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app31_proposals_controller.g.dart';

/// APP-31: mỗi lần mở lấy lại từ máy chủ (QĐ-15).
@riverpod
Future<MyProposals> app31Proposals(Ref ref) => guardApi(ref.watch(proposalsApiProvider).getMine);
