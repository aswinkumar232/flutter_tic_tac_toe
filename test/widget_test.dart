import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_app/main.dart';

void main() {
  testWidgets('Tic-Tac-Toe app loads', (WidgetTester tester) async {
    // Build our app
    await tester.pumpWidget(const TicTacToeApp());

    // Check that the grid is present (9 tiles)
    expect(find.byType(GestureDetector), findsNWidgets(9));

    // Check that the current player text is present
    expect(find.text('Current Player: X'), findsOneWidget);
  });
}

