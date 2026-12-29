class FaqItem {
  final String id;
  final String categoria;
  final String pregunta;
  final String respuesta;

  const FaqItem({
    required this.id,
    required this.categoria,
    required this.pregunta,
    required this.respuesta,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
      id: json['id'] as String,
      categoria: json['categoria'] as String,
      pregunta: json['pregunta'] as String,
      respuesta: json['respuesta'] as String,
    );
  }
}

class ResultadoTriaje {
  final String categoria;
  final String prioridad;
  final String respuestaSugerida;
  final String? faqId;
  final bool fueAjustado; // R3: indica si se corrigió una alucinación

  const ResultadoTriaje({
    required this.categoria,
    required this.prioridad,
    required this.respuestaSugerida,
    this.faqId,
    this.fueAjustado = false,
  });

  // Valores exactos usados en ticket_form_screen.dart y tickets.json
  static const List<String> categoriasValidas = [
    'Hardware',
    'Software',
    'Redes',
    'Soporte técnico',
  ];

  static const List<String> prioridadesValidas = [
    'Baja',
    'Media',
    'Alta',
  ];

  factory ResultadoTriaje.fromJson(
    Map<String, dynamic> json, {
    required List<FaqItem> faqsDisponibles,
  }) {
    final rawCategoria = json['categoria'];
    final rawPrioridad = json['prioridad'];
    final rawRespuesta = json['respuestaSugerida'];
    final rawFaqId = json['faqId'];

    if (rawCategoria is! String ||
        rawPrioridad is! String ||
        rawRespuesta is! String ||
        rawRespuesta.trim().isEmpty) {
      throw const FormatException(
        'La respuesta de la IA no tiene el formato esperado.',
      );
    }

    bool ajustado = false;

    final categoriaValidada = categoriasValidas.contains(rawCategoria)
        ? rawCategoria
        : () {
            ajustado = true;
            return 'Soporte técnico';
          }();

    final prioridadValidada = prioridadesValidas.contains(rawPrioridad)
        ? rawPrioridad
        : () {
            ajustado = true;
            return 'Media';
          }();

    String? faqIdValidado;
    if (rawFaqId is String && rawFaqId.trim().isNotEmpty) {
      final existeFaq = faqsDisponibles.any((f) => f.id == rawFaqId);
      if (existeFaq) {
        faqIdValidado = rawFaqId;
      } else {
        ajustado = true; // Se descarta un ID inventado por el modelo
      }
    }

    return ResultadoTriaje(
      categoria: categoriaValidada,
      prioridad: prioridadValidada,
      respuestaSugerida: rawRespuesta.trim(),
      faqId: faqIdValidado,
      fueAjustado: ajustado,
    );
  }
}

class IaException implements Exception {
  final String mensajeUsuario;
  const IaException(this.mensajeUsuario);

  @override
  String toString() => mensajeUsuario;
}
