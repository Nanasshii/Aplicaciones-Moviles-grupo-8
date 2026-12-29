
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/ticket_cubit.dart';
import '../cubit/ticket_state.dart';
import '../models/ticket.dart';
import 'ticket_detail_screen.dart';
import 'ticket_form_screen.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({super.key});

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> {
  String filtroActual = 'Todos';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mesa de Ayuda'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (valor) {
                context.read<TicketCubit>().buscarTickets(valor);
              },
              decoration: const InputDecoration(
                labelText: 'Buscar solicitud',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonFormField<String>(
              initialValue: filtroActual,
              decoration: const InputDecoration(
                labelText: 'Filtrar por estado',
                border: OutlineInputBorder(),
              ),
              items: const [
                'Todos',
                'Abierto',
                'En proceso',
                'Cerrado',
              ].map((estado) {
                return DropdownMenuItem(
                  value: estado,
                  child: Text(estado),
                );
              }).toList(),
              onChanged: (estado) {
                if (estado != null) {
                  setState(() => filtroActual = estado);
                  context.read<TicketCubit>().filtrarPorEstado(estado);
                }
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: BlocBuilder<TicketCubit, TicketState>(
              builder: (context, state) {
                if (state is TicketCargando) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state is TicketVacio) {
                  return const Center(
                    child: Text('No hay solicitudes disponibles.'),
                  );
                }

                if (state is TicketError) {
                  return Center(child: Text(state.mensaje));
                }

                if (state is TicketDatos) {
                  return ListView.builder(
                    itemCount: state.tickets.length,
                    itemBuilder: (context, index) {
                      final ticket = state.tickets[index];
                      return _construirTicket(context, ticket);
                    },
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const TicketFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nueva solicitud'),
      ),
    );
  }

  Widget _construirTicket(BuildContext context, Ticket ticket) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.support_agent),
        ),
        title: Text(ticket.asunto),
        subtitle: Text('${ticket.id} • ${ticket.estado}'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => TicketDetailScreen(ticket: ticket),
            ),
          );
        },
      ),
    );
  }
}
