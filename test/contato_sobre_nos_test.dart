import 'package:app_todosporum/contatos_page.dart';
import 'package:app_todosporum/sobre_nos_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('página de contatos renderiza sem exceções', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ContatosPage()));
    await tester.pumpAndSettle();

    expect(find.text('Fale com a equipe Todos Por Um!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('página Sobre Nós renderiza a imagem local', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SobreNosPage()));
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
