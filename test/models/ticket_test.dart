
import 'package:flutter_test/flutter_test.dart';
import 'package:mesa_ayuda/models/ticket.dart';

void main() {
  group('Pruebas del modelo Ticket', () {
    final datos = {
      'id': 'T001',
      'asunto': 'Problema con el computador',
      'descripcion': 'El computador no enciende.',
      'categoria': 'Hardware',
      'prioridad': 'Alta',
      'solicitante': 'Juan Pérez',
      'fechaCreacion': '2026-12-20',
      'estado': 'Abierto',
    };

    test('Debe construir un Ticket correctamente desde JSON', () {
      final ticket = Ticket.fromJson(datos);

      expect(ticket.id, 'T001');
      expect(ticket.asunto, 'Problema con el computador');
      expect(ticket.categoria, 'Hardware');
      expect(ticket.estado, 'Abierto');
    });

    test('Debe convertir un Ticket a JSON correctamente', () {
      final ticket = Ticket.fromJson(datos);

      expect(ticket.toJson(), datos);
    });

    test('Debe conservar los datos al convertir de JSON a Ticket y nuevamente a JSON', () {
      final ticket = Ticket.fromJson(datos);
      final resultado = ticket.toJson();

      expect(resultado['id'], datos['id']);
      expect(resultado['asunto'], datos['asunto']);
      expect(resultado['descripcion'], datos['descripcion']);
      expect(resultado['prioridad'], datos['prioridad']);
    });
  });
}
