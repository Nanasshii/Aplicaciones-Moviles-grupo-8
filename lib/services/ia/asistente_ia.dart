import 'resultado_triaje.dart';

abstract interface class AsistenteIA {
  bool get esSimulado;

  Future<ResultadoTriaje> clasificarTicket({
    required String asunto,
    required String descripcion,
    required List<FaqItem> faqs,
  });
}
