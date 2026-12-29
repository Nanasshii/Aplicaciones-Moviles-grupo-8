
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/ticket.dart';
import '../repositories/ticket_repository.dart';
import 'ticket_state.dart';

class TicketCubit extends Cubit<TicketState> {
  final TicketRepository repositorio;

  List<Ticket> _tickets = [];

  TicketCubit(this.repositorio) : super(TicketCargando());

  Future<void> cargarTickets() async {
    emit(TicketCargando());

    try {
      _tickets = await repositorio.obtenerTickets();

      if (_tickets.isEmpty) {
        emit(TicketVacio());
      } else {
        emit(TicketDatos(List.unmodifiable(_tickets)));
      }
    } catch (e) {
      emit(TicketError('No se pudieron cargar las solicitudes.'));
    }
  }

  void buscarTickets(String consulta) {
    final resultado = _tickets.where((ticket) {
      return ticket.asunto.toLowerCase().contains(
            consulta.toLowerCase(),
          ) ||
          ticket.id.toLowerCase().contains(consulta.toLowerCase());
    }).toList();

    _emitirResultado(resultado);
  }

  void filtrarPorEstado(String estado) {
    if (estado == 'Todos') {
      _emitirResultado(_tickets);
      return;
    }

    final resultado = _tickets
        .where((ticket) => ticket.estado == estado)
        .toList();

    _emitirResultado(resultado);
  }

  void agregarTicket(Ticket ticket) {
    _tickets = [ticket, ..._tickets];
    _emitirResultado(_tickets);
  }

  void _emitirResultado(List<Ticket> tickets) {
    if (tickets.isEmpty) {
      emit(TicketVacio());
    } else {
      emit(TicketDatos(List.unmodifiable(tickets)));
    }
  }
}
