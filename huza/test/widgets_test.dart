import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:huza/status_views.dart';
import 'package:huza/widgets/initials_avatar.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('InitialsAvatar', () {
    testWidgets('renders a single letter for a single-word name', (tester) async {
      await tester.pumpWidget(_wrap(const InitialsAvatar(name: 'Amina')));
      expect(find.text('A'), findsOneWidget);
    });

    testWidgets('renders two letters for a two-word name', (tester) async {
      await tester.pumpWidget(_wrap(const InitialsAvatar(name: 'Amina Hassan')));
      expect(find.text('AH'), findsOneWidget);
    });

    testWidgets('handles blank name gracefully', (tester) async {
      await tester.pumpWidget(_wrap(const InitialsAvatar(name: '')));
      expect(find.text('?'), findsOneWidget);
    });
  });

  group('EmptyView', () {
    testWidgets('shows title and subtitle', (tester) async {
      await tester.pumpWidget(_wrap(
        const EmptyView(title: 'Nothing here', subtitle: 'Come back soon'),
      ));
      expect(find.text('Nothing here'), findsOneWidget);
      expect(find.text('Come back soon'), findsOneWidget);
    });

    testWidgets('renders action when provided', (tester) async {
      await tester.pumpWidget(_wrap(
        EmptyView(
          title: 'Nothing here',
          action: ElevatedButton(onPressed: () {}, child: const Text('Go')),
        ),
      ));
      expect(find.text('Go'), findsOneWidget);
    });
  });

  group('ErrorView', () {
    testWidgets('shows the message', (tester) async {
      await tester.pumpWidget(_wrap(const ErrorView(message: 'Something broke')));
      expect(find.text('Something broke'), findsOneWidget);
    });

    testWidgets('shows retry button and fires callback', (tester) async {
      var pressed = false;
      await tester.pumpWidget(_wrap(
        ErrorView(message: 'Boom', onRetry: () => pressed = true),
      ));
      await tester.tap(find.text('Try again'));
      expect(pressed, isTrue);
    });
  });
}
