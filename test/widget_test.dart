import 'package:flutter_test/flutter_test.dart';
import 'package:steak_corner/app.dart';

void main() {
  testWidgets('App opens on the splash screen, then shows the home screen', (tester) async {
    await tester.pumpWidget(const SteakCornerApp());
    expect(find.text('Real steak. Everyday price.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Order Now'), findsOneWidget);
  });
}
