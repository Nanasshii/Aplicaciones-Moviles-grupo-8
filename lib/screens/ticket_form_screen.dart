import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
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

  final List<String> _categorias = const [
    'Hardware',
    'Software',
    'Redes',
    'Soporte técnico',
  ];

  final List<String> _prioridades = const [
    'Baja',
    'Media',
    'Alta',
  ];

  String _categoria = 'Hardware';
  String _prioridad = 'Media';

  bool _cargandoSugerencia = false;
  ResultadoTriaje? _triajeSugerido;

  @override
  void dispose() {
    _asuntoController.dispose();
    _descripcionController.dispose();
    _solicitanteController.dispose();
    super.dispose();
  }

  Future<List<FaqItem>> _cargarFaqs() async {
    final rawJson = await rootBundle.loadString('assets/data/faqs.json');
    final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;

    return decoded.map((item) {
      final map = item as Map<String, dynamic>;
      return FaqItem(
        id: (map['id'] ?? '').toString(),
        categoria: (map['categoria'] ?? '').toString(),
        pregunta: (map['pregunta'] ?? '').toString(),
        respuesta: (map['respuesta'] ?? '').toString(),
      );
    }).toList();
  }

  Future<void> _sugerirConIA() async {
    final asunto = _asuntoController.text.trim();
    final descripcion = _descripcionController.text.trim();

    if (asunto.isEmpty && descripcion.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingrese un asunto o descripción para consultar con IA.'),
        ),
      );
      return;
    }

    setState(() {
      _cargandoSugerencia = true;
    });

    try {
      final faqs = await _cargarFaqs();

      const apiKey = String.fromEnvironment('GEMINI_API_KEY');
      final asistente = apiKey.isNotEmpty
          ? AsistenteIAGemini(apiKey: apiKey)
          : AsistenteIASimulado();

      final ResultadoTriaje resultado = await asistente.clasificarTicket(
        asunto: asunto,
        descripcion: descripcion,
        faqs: faqs,
      );

      if (!mounted) return;

      setState(() {
        if (_categorias.contains(resultado.categoria)) {
          _categoria = resultado.categoria;
        }
        if (_prioridades.contains(resultado.prioridad)) {
          _prioridad = resultado.prioridad;
        }
        _triajeSugerido = resultado;
      });
    } on IaException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.mensajeUsuario)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo obtener la sugerencia: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _cargandoSugerencia = false;
        });
      }
    }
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
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: _cargandoSugerencia ? null : _sugerirConIA,
                  icon: _cargandoSugerencia
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(
                    _cargandoSugerencia ? 'Analizando...' : 'Sugerir con IA',
                  ),
                ),
              ),
              if (_triajeSugerido != null) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Respuesta sugerida',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(_triajeSugerido!.respuestaSugerida),
                        if (_triajeSugerido!.faqId != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'FAQ relacionada: ${_triajeSugerido!.faqId}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                        const SizedBox(height: 10),
                        const Text(
                          'Aviso R6: Sugerencia generada automáticamente por IA a partir de las FAQs; revísela y confírmela antes de registrar la solicitud.',
                          style: TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
                value: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  border: OutlineInputBorder(),
                ),
                items: _categorias.map((valor) {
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
                value: _prioridad,
                decoration: const InputDecoration(
                  labelText: 'Prioridad',
                  border: OutlineInputBorder(),
                ),
                items: _prioridades.map((valor) {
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
