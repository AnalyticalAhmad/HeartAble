import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:heartable/app.dart';
import 'package:heartable/views/onboarding/intro_slides_screen.dart';

void main() {
  testWidgets('tap lets get started', (WidgetTester tester) async {
    await tester.pumpWidget(const HeartAbleApp());
    await tester.pump(const Duration(milliseconds: 100));
    
    final button = find.text("Let's get started");
    expect(button, findsOneWidget);
    
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    
    debugPrint("WIDGETS:");
    for (var w in tester.allWidgets) {
      if (w is Text) debugPrint("TEXT: ${w.data}");
    }

    expect(find.byType(IntroSlidesScreen), findsOneWidget);
  });
}
