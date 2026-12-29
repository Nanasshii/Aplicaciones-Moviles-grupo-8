
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mesa_ayuda/cubit/ticket_cubit.dart';
import 'package:mesa_ayuda/models/ticket.dart';
import 'package:mesa_ayuda/repositories/ticket_repository.dart';
import 'package:mesa_ayuda/screens/ticket_list_screen.dart';

class RepositorioWidgetPrueba implements TicketRepository {
  @override
  Future<List<Ticket>> obtenerTickets() async {
    return [
      Ticket(
        id: 'T001',
        asunto: 'Problema con el computador',
        descripcion: 'El computador no enciende.',
        categoria: 'Hardware',
        prioridad: 'Alta',
        solicitante: 'Juan Pérez',
        fechaCreacion: '2026-12-20',
        estado: 'Abierto',
      ),
    ];
  }
}

void main() {
  testWidgets('Debe mostrar las solicitudes cargadas', (tester) async {
    final cubit = TicketCubit(RepositorioWidgetPrueba());

    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          home: const TicketListScreen(),
        ),
      ),
    );

    await cubit.cargarTickets();
    await tester.pumpAndSettle();

    expect(find.text('Mesa de Ayuda'), findsOneWidget);
    expect(find.text('Problema con el computador'), findsOneWidget);
    expect(find.text('T001 • Abierto'), findsOneWidget);
    expect(find.text('Nueva solicitud'), findsOneWidget);

    await cubit.close();
  });
}
