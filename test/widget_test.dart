import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/config/app_info.dart';

import 'package:movie_app/main.dart';

void main() {
  testWidgets('TH3 app renders title and loading state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text(AppInfo.appBarTitle), findsOneWidget);
    expect(find.text('Đang tải dữ liệu...'), findsOneWidget);
  });
}
