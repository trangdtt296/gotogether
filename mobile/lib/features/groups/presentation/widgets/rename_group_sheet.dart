import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gotogether/core/error/app_failure.dart';
import 'package:gotogether/core/messages/msg.dart';
import 'package:gotogether/core/messages/msg_catalog.g.dart';
import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/design_system/design_system.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:gotogether/features/groups/presentation/controllers/app12_create_group_controller.dart';
import 'package:material_ui/material_ui.dart';

/// APP-16 A2: bảng đổi tên nhóm. Trả `true` khi đã lưu.
Future<bool> showRenameGroupSheet(
  BuildContext context, {
  required int groupId,
  required String name,
}) async {
  final saved = await showGtBottomSheet<bool>(
    context,
    title: 'Đổi tên nhóm',
    builder: (context) => _RenameForm(groupId: groupId, name: name),
  );
  return saved ?? false;
}

class _RenameForm extends ConsumerStatefulWidget {
  const _RenameForm({required this.groupId, required this.name});

  final int groupId;
  final String name;

  @override
  ConsumerState<_RenameForm> createState() => _RenameFormState();
}

class _RenameFormState extends ConsumerState<_RenameForm> {
  late final _name = TextEditingController(text: widget.name);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  // V-02: kiểm tra như APP-12
  Future<void> _save() async {
    final name = _name.text.trim();
    final length = name.runes.length;
    final code = name.isEmpty
        ? MsgCode.MSG_12_01
        : (length < groupNameMinLength || length > groupNameMaxLength ? MsgCode.MSG_12_02 : null);
    if (code != null) {
      setState(() => _error = msgBody(code));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await guardApi(
        () =>
            ref.read(groupsApiProvider).renameGroup(widget.groupId, RenameGroupRequest(name: name)),
      );
      if (mounted) Navigator.of(context).pop(true);
    } on AppFailure catch (f) {
      if (!mounted) return;
      // E1: lỗi dưới ô (từ cấm…); E3: mất mạng
      setState(() {
        _saving = false;
        _error = f.kind == FailureKind.network ? msgBody(MsgCode.MSG_47_01) : f.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        GtSpace.s4,
        0,
        GtSpace.s4,
        GtSpace.s4 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GtTextField(
            label: 'Tên nhóm',
            controller: _name,
            errorText: _error,
            maxLength: groupNameMaxLength,
            showCounter: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: GtSpace.s4),
          GtButton(label: 'Lưu', isLoading: _saving, onPressed: _save),
        ],
      ),
    );
  }
}
