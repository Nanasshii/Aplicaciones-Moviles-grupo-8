import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mesa_ayuda/services/ia/asistente_ia_gemini.dart';
import 'package:mesa_ayuda/services/ia/asistente_ia_simulado.dart';
import 'package:mesa_ayuda/services/ia/resultado_triaje.dart';

void main() {
  const faqs = [
    FaqItem(
      id: 'FAQ01',
      categoria: 'Redes',
      pregunta: '¿Cómo me conecto a la red WiFi de la universidad?',
      respuesta: 'Selecciona la red institucional e inicia sesión con tu correo.',
    ),
  ];

  test('1. Simulado clasifica ticket de WiFi usando categorías reales', () async {
    final asistente = AsistenteIASimulado();
    final resultado = await asistente.clasificarTicket(
      asunto: 'Problemas de WiFi',
      descripcion: 'No puedo conectarme a la red WiFi de la universidad',
      faqs: faqs,
    );

    expect(resultado.categoria, 'Redes');
    expect(resultado.prioridad, 'Alta');
    expect(resultado.faqId, 'FAQ01');
    expect(resultado.fueAjustado, isFalse);
  });

  test('2. Gemini descarta categoría, prioridad y faqId alucinados', () async {
    final mockClient = MockClient((_) async {
      final body = {
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'text': jsonEncode({
                    'categoria': 'Inventada',
                    'prioridad': 'Urgentisima',
                    'faqId': 'FAQ999',
                    'respuestaSugerida': 'Un técnico revisará tu caso.',
                  })
                }
              ]
            }
          }
        ]
      };
      return http.Response(jsonEncode(body), 200);
    });

    final asistente = AsistenteIAGemini(apiKey: 'fake', client: mockClient);
    final resultado = await asistente.clasificarTicket(
      asunto: 'Falla',
      descripcion: 'Descripción de prueba suficientemente larga',
      faqs: faqs,
    );

    expect(resultado.categoria, 'Soporte técnico');
    expect(resultado.prioridad, 'Media');
    expect(resultado.faqId, isNull);
    expect(resultado.fueAjustado, isTrue);
  });

  test('3. JSON inválido lanza IaException sin cerrar la app', () async {
    final mockClient = MockClient((_) async {
      final body = {
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': '{no es json valido'}
              ]
            }
          }
        ]
      };
      return http.Response(jsonEncode(body), 200);
    });

    final asistente = AsistenteIAGemini(apiKey: 'fake', client: mockClient);

    expect(
      () => asistente.clasificarTicket(
        asunto: 'Error',
        descripcion: 'Prueba de JSON mal formado',
        faqs: faqs,
      ),
      throwsA(isA<IaException>()),
    );
  });

  test('4. HTTP 429 produce mensaje legible de cuota', () async {
    final mockClient =
        MockClient((_) async => http.Response('Too Many Requests', 429));
    final asistente = AsistenteIAGemini(apiKey: 'fake', client: mockClient);

    expect(
      () => asistente.clasificarTicket(
        asunto: 'Error',
        descripcion: 'Prueba de límite de solicitudes',
        faqs: faqs,
      ),
      throwsA(
        predicate<IaException>(
          (e) => e.mensajeUsuario.contains('429'),
        ),
      ),
    );
  });
}
