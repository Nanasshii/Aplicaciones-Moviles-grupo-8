
import '../models/ticket.dart';

abstract interface class TicketRepository {
  Future<List<Ticket>> obtenerTickets();
}
