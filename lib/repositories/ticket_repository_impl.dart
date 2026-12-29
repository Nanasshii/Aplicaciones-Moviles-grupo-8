
import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/ticket.dart';
import 'ticket_repository.dart';

class TicketRepositoryImpl implements TicketRepository {
  @override
  Future<List<Ticket>> obtenerTickets() async {
    final String contenido = await rootBundle.loadString(
      'assets/data/tickets.json',
    );

    final List<dynamic> datos = jsonDecode(contenido) as List<dynamic>;

    return datos
        .map(
          (elemento) => Ticket.fromJson(
            elemento as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}
