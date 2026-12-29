import 'asistente_ia.dart';
import 'asistente_ia_gemini.dart';
import 'asistente_ia_simulado.dart';

const String _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

AsistenteIA crearAsistenteIA() {
  if (_geminiApiKey.trim().isEmpty) {
    return AsistenteIASimulado();
  }
  return AsistenteIAGemini(apiKey: _geminiApiKey);
}
