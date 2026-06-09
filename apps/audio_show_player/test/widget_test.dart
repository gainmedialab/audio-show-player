import 'package:audio_show_player/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App builds', (WidgetTester tester) async {
    await tester.pumpWidget(const AudioShowApp());
    expect(find.text('Untitled Show'), findsOneWidget);
  });
}
