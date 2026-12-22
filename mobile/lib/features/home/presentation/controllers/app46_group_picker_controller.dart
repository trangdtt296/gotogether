import 'package:gotogether/core/network/api_guard.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:gotogether/features/groups/domain/group_models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app46_group_picker_controller.g.dart';

/// APP-46: danh sách nhóm lấy từ máy chủ mỗi lần mở bảng (mục 10, QĐ-15).
@riverpod
Future<MyGroups> groupPickerList(Ref ref) => guardApi(ref.watch(groupsApiProvider).getMyGroups);
