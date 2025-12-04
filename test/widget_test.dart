import 'package:flutter_test/flutter_test.dart';

import 'package:end_of_shift/main.dart';

void main() {
  testWidgets('App loads and shows form fields', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const EndOfShiftApp());

    // Verify that our app title is present.
    expect(find.text('End of Shift Report'), findsOneWidget);
    
    // Verify that input fields are present.
    expect(find.text('Patient Name'), findsOneWidget);
    expect(find.text('Room Number'), findsOneWidget);
    
    // Verify the button is present.
    expect(find.text('Generate & Copy'), findsOneWidget);
  });
}
