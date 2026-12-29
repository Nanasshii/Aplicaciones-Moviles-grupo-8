import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'asistente_ia.dart';
import 'resultado_triaje.dart';

class AsistenteIAGemini implements AsistenteIA {
  final String apiKey;
  final String modelo;
  final http.Client client;
  final Duration timeout;

  AsistenteIAGemini({
    required this.apiKey,
    this.modelo = 'gemini-2.0-flash',
    http.Client? client,
    this.timeout = const Duration(seconds: 12),
  }) : client = client ?? http.Client();

  @override
  bool get esSimulado => false;

  @override
  Future<ResultadoTriaje> clasificarTicket({
    required String asunto,
    required String descripcion,
    required List<FaqItem> faqs,
  }) async {
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelo:generateContent?key=$apiKey',
    );

    final faqsTexto = faqs
        .map((f) => '[${f.id}] (${f.categoria}) P: ${f.pregunta} -> R: ${f.respuesta}')
        .join('\n');

    final promptSistema = '''
Eres un asistente de triaje para la Mesa de Ayuda Universitaria.
Clasifica el ticket usando SOLO las categorías y prioridades del esquema JSON.
Si alguna pregunta frecuente (FAQ) resuelve el caso, devuelve su id exacto en faqId y redacta respuestaSugerida (máximo 2 oraciones) basada únicamente en esa FAQ.
Si ninguna FAQ aplica, deja faqId como cadena vacía "" e indica que un técnico revisará el caso. No inventes enlaces ni teléfonos.

FAQs disponibles:
$faqsTexto
''';

    final body = jsonEncode({
      'systemInstruction': {
        'parts': [
          {'text': promptSistema}
        ]
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': 'Asunto: $asunto\nDescripción: $descripcion'}
          ]
        }
      ],
      'generationConfig': {
        'temperature': 0.2,
        'responseMimeType': 'application/json',
        'responseSchema': {
          'type': 'OBJECT',
          'properties': {
            'categoria': {
              'type': 'STRING',
              'enum': ResultadoTriaje.categoriasValidas,
            },
            'prioridad': {
              'type': 'STRING',
              'enum': ResultadoTriaje.prioridadesValidas,
            },
            'faqId': {
              'type': 'STRING',
            },
            'respuestaSugerida': {
              'type': 'STRING',
            },
          },
          'required': ['categoria', 'prioridad', 'respuestaSugerida'],
        },
      },
    });

    try {
      final response = await client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(timeout);

      if (response.statusCode == 429) {
        throw const IaException(
          'Se alcanzó el límite temporal de solicitudes (HTTP 429). Intenta en unos segundos.',
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw IaException(
          'Error al consultar el servicio de IA (código ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final candidates = decoded['candidates'] as List<dynamic>?;
      if (candidates == null || candidates.isEmpty) {
        throw const IaException('El asistente no devolvió sugerencias.');
      }

      final textoJson = candidates[0]['content']['parts'][0]['text'] as String;
      final mapa = jsonDecode(textoJson) as Map<String, dynamic>;

      return ResultadoTriaje.fromJson(mapa, faqsDisponibles: faqs);
    } on TimeoutException {
      throw const IaException(
        'La solicitud tardó demasiado. Puedes registrar el ticket manualmente.',
      );
    } on SocketException {
      throw const IaException(
        'Sin conexión a internet. Verifica tu red e intenta de nuevo.',
      );
    } on FormatException {
      throw const IaException(
        'La respuesta de la IA llegó en un formato inválido.',
      );
    } on IaException {
      rethrow;
    } catch (_) {
      throw const IaException(
        'Ocurrió un error inesperado al clasificar el ticket.',
      );
    }
  }
}
