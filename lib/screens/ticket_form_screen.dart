
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/ticket_cubit.dart';
import '../models/ticket.dart';

import 'package:mesa_ayuda/services/ia/asistente_ia_gemini.dart';
import 'package:mesa_ayuda/services/ia/asistente_ia_simulado.dart';
import 'package:mesa_ayuda/services/ia/resultado_triaje.dart';

class TicketFormScreen extends StatefulWidget {
  const TicketFormScreen({super.key});

  @override
  State<TicketFormScreen> createState() => _TicketFormScreenState();
}

class _TicketFormScreenState extends State<TicketFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _asuntoController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _solicitanteController = TextEditingController();

  String _categoria = 'Hardware';
  String _prioridad = 'Media';

  @override
  void dispose() {
    _asuntoController.dispose();
    _descripcionController.dispose();
    _solicitanteController.dispose();
    super.dispose();
  }

  void _registrarTicket() {
    if (!_formKey.currentState!.validate()) return;

    final ticket = Ticket(
      id: 'T${DateTime.now().millisecondsSinceEpoch}',
      asunto: _asuntoController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      categoria: _categoria,
      prioridad: _prioridad,
      solicitante: _solicitanteController.text.trim(),
      fechaCreacion: DateTime.now().toIso8601String().substring(0, 10),
      estado: 'Abierto',
    );

    context.read<TicketCubit>().agregarTicket(ticket);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Solicitud registrada correctamente.'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva solicitud'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _asuntoController,
                decoration: const InputDecoration(
                  labelText: 'Asunto',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingrese el asunto.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().length < 10) {
                    return 'Ingrese al menos 10 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _solicitanteController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del solicitante',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Ingrese su nombre.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  'Hardware',
                  'Software',
                  'Redes',
                  'Soporte técnico',
                ].map((valor) {
                  return DropdownMenuItem(
                    value: valor,
                    child: Text(valor),
                  );
                }).toList(),
                onChanged: (valor) {
                  if (valor != null) {
                    setState(() => _categoria = valor);
                  }
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _prioridad,
                decoration: const InputDecoration(
                  labelText: 'Prioridad',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  'Baja',
                  'Media',
                  'Alta',
                ].map((valor) {
                  return DropdownMenuItem(
                    value: valor,
                    child: Text(valor),
                  );
                }).toList(),
                onChanged: (valor) {
                  if (valor != null) {
                    setState(() => _prioridad = valor);
                  }
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _registrarTicket,
                  icon: const Icon(Icons.save),
                  label: const Text('Registrar solicitud'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
