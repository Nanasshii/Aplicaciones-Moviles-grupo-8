
import '../models/ticket.dart';

sealed class TicketState {}

class TicketCargando extends TicketState {}

class TicketDatos extends TicketState {
  final List<Ticket> tickets;

  TicketDatos(this.tickets);
}

class TicketVacio extends TicketState {}

class TicketError extends TicketState {
  final String mensaje;

  TicketError(this.mensaje);
}
