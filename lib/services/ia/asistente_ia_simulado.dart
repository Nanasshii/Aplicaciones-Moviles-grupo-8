import 'asistente_ia.dart';
import 'resultado_triaje.dart';

class AsistenteIASimulado implements AsistenteIA {
  @override
  bool get esSimulado => true;

  @override
  Future<ResultadoTriaje> clasificarTicket({
    required String asunto,
    required String descripcion,
    required List<FaqItem> faqs,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final texto = '$asunto $descripcion'.toLowerCase();

    String categoria = 'Soporte técnico';
    String prioridad = 'Baja';

    if (texto.contains('wifi') ||
        texto.contains('red') ||
        texto.contains('internet') ||
        texto.contains('correo')) {
      categoria = 'Redes';
      prioridad = texto.contains('correo') ? 'Media' : 'Alta';
    } else if (texto.contains('aula virtual') ||
        texto.contains('sesión') ||
        texto.contains('software') ||
        texto.contains('programa') ||
        texto.contains('instalar')) {
      categoria = 'Software';
      prioridad = texto.contains('error') || texto.contains('aula')
          ? 'Alta'
          : 'Media';
    } else if (texto.contains('impresora') ||
        texto.contains('computadora') ||
        texto.contains('pc') ||
        texto.contains('equipo') ||
        texto.contains('enciende')) {
      categoria = 'Hardware';
      prioridad = texto.contains('no enciende') ? 'Alta' : 'Media';
    }

    FaqItem? faqCoincidente;
    for (final faq in faqs) {
      if (faq.categoria == categoria) {
        final palabrasClave = faq.pregunta
            .toLowerCase()
            .replaceAll(RegExp(r'[¿?,.]'), '')
            .split(' ')
            .where((p) => p.length > 4);
        if (palabrasClave.any(texto.contains)) {
          faqCoincidente = faq;
          break;
        }
      }
    }

    return ResultadoTriaje(
      categoria: categoria,
      prioridad: prioridad,
      faqId: faqCoincidente?.id,
      respuestaSugerida: faqCoincidente?.respuesta ??
          'Tu solicitud fue clasificada como $categoria ($prioridad). Un técnico de Mesa de ayuda revisará tu caso.',
    );
  }
}
