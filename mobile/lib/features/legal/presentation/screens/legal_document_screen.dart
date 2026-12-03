/// Đọc Điều khoản / Chính sách ngay trong app (APP-49 A5, AC-05; APP-03 AC-08; QĐ-73).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/legal/data/legal_api.dart';
import 'package:gotogether/features/legal/domain/legal_document.dart';
import 'package:material_ui/material_ui.dart';

/// Mở văn bản trên navigator gốc để dùng được cả từ bottom sheet (bảng đồng ý APP-03). Đóng lại thì
/// về đúng chỗ cũ, giữ nguyên nội dung đã nhập và trạng thái ô tích.
Future<void> openLegalDocument(BuildContext context, LegalDocumentType type) {
  return Navigator.of(
    context,
    rootNavigator: true,
  ).push(MaterialPageRoute<void>(builder: (_) => LegalDocumentScreen(type: type)));
}

class LegalDocumentScreen extends ConsumerWidget {
  const LegalDocumentScreen({super.key, required this.type});

  final LegalDocumentType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.gt;
    final doc = ref.watch(currentLegalDocumentProvider(type));
    return Scaffold(
      backgroundColor: c.surfacePage,
      appBar: GtAppBar(title: type.title, showBack: true),
      body: SafeArea(
        child: switch (doc) {
          AsyncData(:final value) => _Content(doc: value),
          AsyncError(:final error) => _Error(
            error: error,
            onRetry: () => ref.invalidate(currentLegalDocumentProvider(type)),
          ),
          _ => const Padding(
            padding: EdgeInsets.all(GtSpace.s5),
            child: GtSkeletonList(count: 6, semanticLabel: 'Đang tải văn bản'),
          ),
        },
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.doc});

  final LegalDocument doc;

  @override
  Widget build(BuildContext context) {
    final c = context.gt;
    final d = doc.effectiveAt.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(GtSpace.s5, GtSpace.s3, GtSpace.s5, GtSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Phiên bản ${doc.versionNo} · hiệu lực từ ${two(d.day)}/${two(d.month)}/${d.year}',
            style: GtTextStyles.caption.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: GtSpace.s4),
          SelectableText(doc.content, style: GtTextStyles.bodyMd.copyWith(color: c.textPrimary)),
        ],
      ),
    );
  }
}

/// Lỗi tải: mất mạng (MSG-47-01) hoặc máy chủ lỗi (MSG-47-08), có nút "Thử lại".
class _Error extends StatelessWidget {
  const _Error({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final network = error is AppFailure && (error as AppFailure).kind == FailureKind.network;
    final msg = msgCatalog[network ? MsgCode.MSG_47_01 : MsgCode.MSG_47_08]!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GtSpace.s5),
        child: GtEmptyState(
          title: msg.title,
          description: msg.body,
          primaryAction: GtButton(label: 'Thử lại', onPressed: onRetry),
        ),
      ),
    );
  }
}
