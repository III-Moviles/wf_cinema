
import 'package:flutter_test/flutter_test.dart';
import 'package:wf_cinema/main.dart';

void main() {
  testWidgets('La aplicación WF Cinema inicia', (WidgetTester tester) async {
    await tester.pumpWidget(const WFCinema());

    expect(find.text('WF CINEMA'), findsOneWidget);
  });
}
