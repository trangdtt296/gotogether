// Khung dựng chung cho test AT của các màn nhóm.
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gotogether/features/groups/data/groups_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/screen_test_app.dart';

export '../../support/screen_test_app.dart';

class MockGroupsApi extends Mock implements GroupsApi;

Future<ScreenTestApp> openGroupApp(
  WidgetTester tester, {
  required MockGroupsApi api,
  required String location,
  required Map<String, Widget> screens,
  List<Override> overrides = const [],
}) => openScreenApp(
  tester,
  location: location,
  screens: screens,
  overrides: [groupsApiProvider.overrideWithValue(api), ...overrides],
);
