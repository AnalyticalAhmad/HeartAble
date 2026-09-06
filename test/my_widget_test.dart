import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heartable/app.dart';
import 'package:heartable/views/onboarding/intro_slides_screen.dart';

void main() {
  testWidgets('tap lets get started', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HeartAbleApp()));
    await tester.pump(const Duration(milliseconds: 100));

    final button = find.text("Let's get started");
    expect(button, findsOneWidget);

    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(IntroSlidesScreen), findsOneWidget);
  });
}
