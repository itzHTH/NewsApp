import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news/features/onboarding/widgets/onboarding_button.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('OnboardingButton', () {
    testWidgets('isLastPage true → shows "Get Started"', (tester) async {
      await tester.pumpApp(
        OnboardingButton(
          isLastPage: true,
          onTap: () {},
          pageController: PageController(),
        ),
      );

      expect(find.text('Get Started'), findsOneWidget);
    });

    testWidgets('isLastPage false → shows "Next"', (tester) async {
      await tester.pumpApp(
        OnboardingButton(
          isLastPage: false,
          onTap: () {},
          pageController: PageController(),
        ),
      );

      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('tapping the button calls onTap', (tester) async {
      var tapped = false;

      await tester.pumpApp(
        OnboardingButton(
          isLastPage: false,
          onTap: () => tapped = true,
          pageController: PageController(),
        ),
      );
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(tapped, isTrue);
    });
  });
}
