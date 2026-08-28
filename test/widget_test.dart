import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thebox/main.dart';

void main() {
  testWidgets('App builds and shows the chat screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BoxChatApp());

    // Verify the chat screen loaded with its title.
    expect(find.text('Out of the Box'), findsOneWidget);

    // Verify the input field is present.
    expect(find.byType(TextField), findsOneWidget);
  });
}