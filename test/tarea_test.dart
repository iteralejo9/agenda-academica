import 'package:agenda_academica/models/tarea.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Tarea.validarTitulo', () {
    test('rechaza un título vacío', () {
      expect(Tarea.validarTitulo(''), isNotNull);
      expect(Tarea.validarTitulo(null), isNotNull);
    });

    test('rechaza un título de solo espacios', () {
      expect(Tarea.validarTitulo('    '), isNotNull);
    });

    test('rechaza un título de más de 120 caracteres', () {
      expect(Tarea.validarTitulo('a' * 121), isNotNull);
    });

    test('acepta un título normal', () {
      expect(Tarea.validarTitulo('Taller de cálculo'), isNull);
    });
  });

  group('Tarea.toMap / estado', () {
    test('serializa los campos esperados', () {
      final fecha = DateTime(2026, 12, 21);
      final mapa = Tarea(
        id: 'abc',
        ownerId: 'uid-a',
        titulo: '  Informe  ',
        estado: EstadoTarea.pendiente,
        fechaLimite: fecha,
      ).toMap();

      expect(mapa['ownerId'], 'uid-a');
      expect(mapa['titulo'], 'Informe');
      expect(mapa['estado'], 'pendiente');
      expect(mapa['fechaLimite'], Timestamp.fromDate(fecha));
      expect(mapa.containsKey('id'), isFalse); // el id es el del documento
    });

    test('interpreta el estado guardado', () {
      expect(Tarea.estadoDesdeTexto('completa'), EstadoTarea.completa);
      expect(Tarea.estadoDesdeTexto('pendiente'), EstadoTarea.pendiente);
      expect(Tarea.estadoDesdeTexto(null), EstadoTarea.pendiente);
    });
  });
}
