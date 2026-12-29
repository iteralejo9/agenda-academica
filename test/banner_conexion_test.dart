import 'dart:async';

import 'package:agenda_academica/services/conectividad_service.dart';
import 'package:agenda_academica/widgets/banner_conexion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _RedFalsa implements ConectividadService {
  final control = StreamController<bool>.broadcast();
  int suscripciones = 0;

  @override
  Stream<bool> get enLinea {
    suscripciones++;
    return control.stream;
  }

  @override
  Future<bool> hayConexion() async => true;
}

void main() {
  testWidgets('avisa al perder la red y se oculta al recuperarla',
      (tester) async {
    final red = _RedFalsa();
    Widget app() => MaterialApp(
        home: Scaffold(body: BannerConexion(conectividad: red)));

    await tester.pumpWidget(app());
    expect(find.byIcon(Icons.cloud_off), findsNothing);

    red.control.add(false);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);

    // Redibujar no abre otra suscripción ni oculta el aviso.
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(red.suscripciones, 1);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);

    red.control.add(true);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.cloud_off), findsNothing);
  });
}
