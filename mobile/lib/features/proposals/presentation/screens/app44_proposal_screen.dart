/// APP-44 Chi tiết đề xuất – docs/srs/APP-44.md
library;

import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gotogether/app/env/app_env.dart';
import 'package:gotogether/app/router/routes.dart';
import 'package:gotogether/core/analytics/analytics_tracker.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/error/error_banner.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/proposals/data/proposals_api.dart';
import 'package:gotogether/features/proposals/domain/proposal_models.dart';
import 'package:gotogether/features/proposals/presentation/controllers/app44_proposal_controller.dart';
import 'package:gotogether/features/proposals/presentation/widgets/proposal_status_badge.dart';
import 'package:gotogether/features/system_status/presentation/controllers/system_overlay_controller.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

const double _mapHeight = 160;

class App44ProposalScreen extends ConsumerStatefulWidget {
  const App44ProposalScreen({required this.proposalId, super.key});

  final int proposalId;

  @override
  ConsumerState<App44ProposalScreen> createState() => _App44ProposalScreenState();
}

class _App44ProposalScreenState extends ConsumerState<App44ProposalScreen> {
  bool _withdrawing = false;

  App44ProposalProvider get _provider => app44ProposalProvider(widget.proposalId);

  // AC-03
  void _back() => context.canPop() ? context.pop() : context.go(Routes.app31Proposals);

  Future<void> _reload() => ref.refresh(_provider.future).then((_) {});

  // E3: MSG-44-03 "Về danh sách"
  Future<void> _showGone() async {
    final msg = msgInfo(MsgCode.MSG_44_03);
    await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      confirmLabel: msg.buttons,
      icon: GtIconName.warning,
      tone: GtTone.warning,
    );
    if (mounted) _back();
  }

  // AC-01
  Future<void> _edit() async {
    final sent = await context.push<bool>(Routes.app29Edit(widget.proposalId));
    if (!mounted) return;
    // APP-31 luồng chính 3: gửi lại xong thì về danh sách
    if (sent ?? false) {
      _back();
    } else {
      ref.invalidate(_provider);
    }
  }

  // AC-04: MSG-31-02 "Hủy" / "Rút"
  Future<void> _withdraw() async {
    final msg = msgInfo(MsgCode.MSG_31_02);
    final ok = await showGtDialog(
      context,
      title: msg.title,
      body: msg.body,
      cancelLabel: msg.buttonLabels.first,
      confirmLabel: msg.buttonLabels.last,
      icon: GtIconName.trash,
      tone: GtTone.danger,
    );
    if (!(ok ?? false) || !mounted) return;
    setState(() => _withdrawing = true);
    try {
      await guardApi(() => ref.read(proposalsApiProvider).withdraw(widget.proposalId));
      if (!mounted) return;
      ref.read(systemOverlayControllerProvider.notifier).dismissBanner();
      _back();
    } on AppFailure catch (f) {
      if (!mounted) return;
      setState(() => _withdrawing = false);
      // Trạng thái vừa đổi (404): tải lại để thấy trạng thái mới, đã xóa thì ra MSG-44-03
      if (f.statusCode == 404) {
        ref.invalidate(_provider);
      } else {
        final banner = f.kind == FailureKind.network
            ? ErrorBanner.network
            : ErrorBanner.forUnhandled(f);
        if (banner != null) {
          ref.read(systemOverlayControllerProvider.notifier).showBanner(banner, onRetry: _withdraw);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // E1, E2: banner chung của APP-47, nội dung để rỗng; 404 là E3
    ref
      ..listenErrorBanner(
        _provider.select((s) {
          final error = s.error;
          if (!s.hasError || error == null) return null;
          if (error is AppFailure && error.statusCode == 404) return null;
          return ErrorBanner.fromError(error);
        }),
        onRetry: _reload,
      )
      ..listen(_provider, (previous, next) {
        final error = next.error;
        if (!next.isLoading && error is AppFailure && error.statusCode == 404) {
          unawaited(_showGone());
          return;
        }
        final data = next.value;
        // Mục 11: proposal_detail_view
        if (previous?.value == null && data != null) {
          ref.read(analyticsTrackerProvider).track('proposal_detail_view', {
            'status': data.status.name,
          });
        }
      });
    final state = ref.watch(_provider);
    final data = state.hasError ? null : state.value;
    final c = context.gt;
    final action = data == null ? null : _action(data);

    return Scaffold(
      backgroundColor: c.surfaceApp,
      appBar: GtAppBar(title: 'Chi tiết đề xuất', showBack: true, onBack: _back),
      body: RefreshIndicator(
        onRefresh: () async {
          try {
            await _reload();
          } on Object {
            // banner đã báo lỗi
          }
        },
        color: c.action,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s3, GtSpace.s5, GtSpace.s8),
          children: [
            if (data != null) _Body(data: data) else if (state.isLoading) const GtSkeletonList(),
          ],
        ),
      ),
      bottomNavigationBar: action == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s2, GtSpace.s5, GtSpace.s3),
                child: action,
              ),
            ),
    );
  }

  /// STT 6, 7 (BR-03): mỗi trạng thái tối đa một nút.
  Widget? _action(ProposalDetail data) {
    final missionId = data.missionId;
    return switch (data.status) {
      ProposalStatus.needsInfo => GtButton(
        label: 'Sửa và gửi lại',
        onPressed: () => unawaited(_edit()),
      ),
      ProposalStatus.submitted => GtButton.secondary(
        label: 'Rút đề xuất',
        isLoading: _withdrawing,
        onPressed: _withdrawing ? null : () => unawaited(_withdraw()),
      ),
      // AC-02
      ProposalStatus.scheduled when missionId != null => GtButton(
        label: 'Xem nhiệm vụ',
        onPressed: () => unawaited(context.push(Routes.app09Mission(missionId))),
      ),
      _ => null,
    };
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.data});

  final ProposalDetail data;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final note = data.reviewerNote;
    final (latitude, longitude) = (data.latitude, data.longitude);
    final rows = [
      ('Tên nhiệm vụ', data.title),
      ('Mô tả', data.description),
      ('Thành phố', data.cityName),
      ('Địa điểm', data.free ? 'Tự do trong thành phố' : data.address ?? ''),
      ('Hiện tên trên nhiệm vụ', data.showName ? 'Có' : 'Không'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // STT 1
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: GtSpace.s3,
          runSpacing: GtSpace.s2,
          children: [
            ProposalStatusBadge(status: data.status, weekNo: data.weekNo),
            Text(
              _sentAt(data.submittedAt.toLocal()),
              style: GtTextStyles.bodySm.copyWith(color: c.textSecondary),
            ),
          ],
        ),
        // STT 5, BR-02
        if (note != null && note.isNotEmpty) ...[
          const SizedBox(height: GtSpace.s3),
          _Note(rejected: data.status == ProposalStatus.rejected, note: note),
        ],
        const SizedBox(height: GtSpace.s3),
        // STT 2
        GtCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, (label, value)) in rows.indexed) ...[
                if (index > 0) const GtListDivider(),
                MergeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: GtSpace.s2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: GtTextStyles.caption.copyWith(color: c.textSecondary)),
                        const SizedBox(height: GtSpace.s1),
                        Text(value, style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        // STT 3
        if (!data.free && latitude != null && longitude != null) ...[
          const SizedBox(height: GtSpace.s3),
          _StaticMap(point: LatLng(latitude, longitude)),
        ],
      ],
    );
  }

  static String _sentAt(DateTime at) {
    String two(int n) => n.toString().padLeft(2, '0');
    final year = at.year == DateTime.now().year ? '' : '/${at.year}';
    return 'Gửi lúc ${two(at.hour)}:${two(at.minute)}, ${two(at.day)}/${two(at.month)}$year';
  }
}

/// Ghi chú (Cần bổ sung) hoặc lý do (Từ chối) của admin.
class _Note extends StatelessWidget {
  const _Note({required this.rejected, required this.note});

  final bool rejected;
  final String note;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final tone = gtToneColors(c, rejected ? GtTone.neutral : GtTone.danger);
    return Container(
      padding: const EdgeInsets.all(GtSpace.s4),
      decoration: BoxDecoration(color: tone.tint, borderRadius: BorderRadius.circular(GtRadius.md)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rejected ? 'Lý do từ chối' : 'Ghi chú của admin',
            style: GtTextStyles.labelMd.copyWith(color: tone.text),
          ),
          const SizedBox(height: GtSpace.s1),
          Text(note, style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary)),
        ],
      ),
    );
  }
}

/// Bản đồ chỉ để xem; ô giữ chỗ là nền chìm khi ảnh chưa tải xong.
class _StaticMap extends ConsumerWidget {
  const _StaticMap({required this.point});

  final LatLng point;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(GtRadius.md),
        child: SizedBox(
          height: _mapHeight,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: point,
                  initialZoom: 16,
                  backgroundColor: c.surfaceSunken,
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                ),
                children: [
                  TileLayer(
                    urlTemplate: ref.watch(appEnvProvider).mapTileUrl,
                    userAgentPackageName: 'vn.gotogether.gotogether',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: point,
                        width: 40,
                        height: 40,
                        alignment: Alignment.topCenter,
                        child: GtIcon(GtIconName.pin, size: 40, color: c.action),
                      ),
                    ],
                  ),
                ],
              ),
              Positioned(
                right: GtSpace.s2,
                bottom: GtSpace.s1,
                child: Text(
                  '© OpenStreetMap',
                  style: GtTextStyles.caption.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
