import 'package:flutter_test/flutter_test.dart';
import 'package:kitsana_app/app.dart';

void main() {
  testWidgets('KitSana inicia en LoginScreen cuando no hay sesión', (tester) async {
    await tester.pumpWidget(const KitSanaApp());
    await tester.pumpAndSettle();
    expect(find.text('Iniciar sesión'), findsOneWidget);
    expect(find.text('Explorar guías sin cuenta'), findsOneWidget);
  });
}
