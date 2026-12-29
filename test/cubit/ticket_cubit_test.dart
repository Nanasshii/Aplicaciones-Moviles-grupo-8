
import 'package:flutter_test/flutter_test.dart';
import 'package:mesa_ayuda/cubit/ticket_cubit.dart';
import 'package:mesa_ayuda/cubit/ticket_state.dart';
import 'package:mesa_ayuda/models/ticket.dart';
import 'package:mesa_ayuda/repositories/ticket_repository.dart';

class RepositorioPrueba implements TicketRepository {
  final List<Ticket> tickets;
  final bool provocarError;

  RepositorioPrueba({
    this.tickets = const [],
    this.provocarError = false,
  });

  @override
  Future<List<Ticket>> obtenerTickets() async {
    if (provocarError) {
      throw Exception('Error simulado');
    }

    return tickets;
  }
}

void main() {
  final ticketPrueba = Ticket(
    id: 'T001',
    asunto: 'Problema con el computador',
    descripcion: 'El computador no enciende.',
    categoria: 'Hardware',
    prioridad: 'Alta',
    solicitante: 'Juan Pérez',
    fechaCreacion: '2026-12-20',
    estado: 'Abierto',
  );

  group('Pruebas del TicketCubit', () {
    test('Debe cargar correctamente las solicitudes', () async {
      final cubit = TicketCubit(
        RepositorioPrueba(tickets: [ticketPrueba]),
      );

      await cubit.cargarTickets();

      expect(cubit.state, isA<TicketDatos>());
      expect((cubit.state as TicketDatos).tickets.length, 1);

      await cubit.close();
    });

    test('Debe emitir estado vacío si no existen solicitudes', () async {
      final cubit = TicketCubit(RepositorioPrueba());

      await cubit.cargarTickets();

      expect(cubit.state, isA<TicketVacio>());

      await cubit.close();
    });

    test('Debe emitir estado de error si falla el repositorio', () async {
      final cubit = TicketCubit(
        RepositorioPrueba(provocarError: true),
      );

      await cubit.cargarTickets();

      expect(cubit.state, isA<TicketError>());

      await cubit.close();
    });
  });
}
