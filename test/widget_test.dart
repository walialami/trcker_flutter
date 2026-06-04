import 'package:flutter_test/flutter_test.dart';
import 'package:tracker_flutter/main.dart';

void main() {
  testWidgets('App should load', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TrackerApp());

    // Basic check to see if the app starts.
    // Since we are not logged in, it should show the Login screen.
    expect(find.text('Login'), findsWidgets);
  });
}
