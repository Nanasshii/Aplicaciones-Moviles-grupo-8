import 'package:flutter_test/flutter_test.dart';
import 'package:mesa_ayuda/main.dart';

void main() {
  testWidgets('La aplicación inicia correctamente', (tester) async {
    await tester.pumpWidget(const MesaAyudaApp());

    expect(find.text('Mesa de Ayuda'), findsOneWidget);
  });
}