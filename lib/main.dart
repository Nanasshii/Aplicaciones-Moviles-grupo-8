import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/ticket_cubit.dart';
import 'repositories/ticket_repository_impl.dart';
import 'screens/ticket_list_screen.dart';

void main() {
  runApp(const MesaAyudaApp());
}

class MesaAyudaApp extends StatelessWidget {
  const MesaAyudaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicketCubit(
        TicketRepositoryImpl(),
      )..cargarTickets(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Mesa de Ayuda Universitaria',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
          ),
          useMaterial3: true,
        ),
        home: const TicketListScreen(),
      ),
    );
  }
}