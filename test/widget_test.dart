import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cinepocket/main.dart';

void main() {
  testWidgets('App smoke test — renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CinePocketApp()));
    await tester.pumpAndSettle();
    // Verifica que la pantalla de login carga
    expect(find.text('CineAdmin'), findsOneWidget);
  });
}
