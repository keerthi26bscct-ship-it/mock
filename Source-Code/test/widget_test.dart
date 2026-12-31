import 'package:flutter_test/flutter_test.dart';
import 'package:stormsafe/app.dart';

void main() {
  testWidgets('StormSafe renders all five navigation destinations', (tester) async {
    await tester.pumpWidget(const StormSafeApp());

    expect(find.text('StormSafe'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Tracker'), findsOneWidget);
    expect(find.text('Guides'), findsOneWidget);
    expect(find.text('Kit'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
  });

  testWidgets('Navigating tabs and logging a manual reading works offline', (tester) async {
    await tester.pumpWidget(const StormSafeApp());

    await tester.tap(find.text('Tracker'));
    await tester.pumpAndSettle();

    expect(find.text('Lightning Tracker'), findsOneWidget);
    expect(find.text('Log Manual Reading'), findsOneWidget);

    await tester.tap(find.text('Log Manual Reading'));
    await tester.pumpAndSettle();

    expect(find.text('Recent Readings (1)'), findsOneWidget);
  });
}
