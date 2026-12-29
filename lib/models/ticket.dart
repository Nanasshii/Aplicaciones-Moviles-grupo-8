
class Ticket {
  final String id;
  final String asunto;
  final String descripcion;
  final String categoria;
  final String prioridad;
  final String solicitante;
  final String fechaCreacion;
  final String estado;

  const Ticket({
    required this.id,
    required this.asunto,
    required this.descripcion,
    required this.categoria,
    required this.prioridad,
    required this.solicitante,
    required this.fechaCreacion,
    required this.estado,
  });

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'] as String,
      asunto: json['asunto'] as String,
      descripcion: json['descripcion'] as String,
      categoria: json['categoria'] as String,
      prioridad: json['prioridad'] as String,
      solicitante: json['solicitante'] as String,
      fechaCreacion: json['fechaCreacion'] as String,
      estado: json['estado'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'asunto': asunto,
      'descripcion': descripcion,
      'categoria': categoria,
      'prioridad': prioridad,
      'solicitante': solicitante,
      'fechaCreacion': fechaCreacion,
      'estado': estado,
    };
  }
}
