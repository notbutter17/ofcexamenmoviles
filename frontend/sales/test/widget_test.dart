// Test básico de humo: la app arranca sin errores.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sales/main.dart';

void main() {
  testWidgets('La app arranca y muestra el título', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Sistema de Ventas'), findsWidgets);
  });
}
