import 'package:dio/dio.dart';
import 'package:gotogether/core/network/api_client.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:retrofit/retrofit.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'proposals_api.g.dart';

/// API Đề xuất (contracts/openapi, tag "App – Đề xuất").
@RestApi()
abstract class ProposalsApi {
  factory ProposalsApi(Dio dio, {String? baseUrl}) = _ProposalsApi;

  @GET('/app/proposals')
  Future<MyProposals> getMine();

  @GET('/app/proposals/{proposalId}')
  Future<ProposalDetail> getDetail(@Path('proposalId') int proposalId);

  @DELETE('/app/proposals/{proposalId}')
  Future<void> withdraw(@Path('proposalId') int proposalId);

  @GET('/app/proposals/form')
  Future<ProposalForm> getForm({@Query('proposalId') int? proposalId});

  @POST('/app/proposals')
  Future<ProposalCreated> submit(@Body() SaveProposalRequest body);

  @PUT('/app/proposals/{proposalId}')
  Future<void> resubmit(@Path('proposalId') int proposalId, @Body() SaveProposalRequest body);
}

@Riverpod(keepAlive: true)
ProposalsApi proposalsApi(Ref ref) => ProposalsApi(ref.watch(dioProvider));
