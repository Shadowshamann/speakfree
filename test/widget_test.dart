import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:speakfree/viewmodels/speakfree_viewmodel.dart';
import 'package:speakfree/views/pin_screen.dart';

void main() {
  Widget createPinScreenUnderTest() {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const PinScreen(),
        ),
        GoRoute(
          path: '/caregiver',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('Caregiver Dashboard')),
          ),
        ),
      ],
    );

    return ChangeNotifierProvider(
      create: (_) => SpeakFreeViewModel(),
      child: MaterialApp.router(
        routerConfig: router,
      ),
    );
  }

  group('PinScreen Widget Tests', () {
    testWidgets('displays error message when an incorrect PIN is submitted',
            (WidgetTester tester) async {
          // Arrange
          await tester.pumpWidget(createPinScreenUnderTest());
          expect(find.text('Enter 4-Digit Caregiver PIN'), findsOneWidget);

          // Act
          await tester.enterText(find.byType(TextField), '9999');
          await tester.tap(find.text('Unlock Caregiver Mode'));
          await tester.pump();

          // Assert
          expect(find.text('Incorrect PIN. Hint: try 1234'), findsOneWidget);
        });

    testWidgets('navigates to Caregiver route when correct PIN (1234) is submitted',
            (WidgetTester tester) async {
          // Arrange
          await tester.pumpWidget(createPinScreenUnderTest());

          // Act
          await tester.enterText(find.byType(TextField), '1234');
          await tester.tap(find.text('Unlock Caregiver Mode'));
          await tester.pumpAndSettle();

          // Assert
          expect(find.text('Caregiver Dashboard'), findsOneWidget);
        });
  });
}