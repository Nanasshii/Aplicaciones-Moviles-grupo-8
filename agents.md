# Reglas del proyecto – Mesa de Ayuda Universitaria

## Información general

- Proyecto: Mesa de Ayuda Universitaria.
- Grupo: 8.
- Actividad: 10 – MVP del módulo con asistentes de IA.
- Framework: Flutter 3.50.4 o superior.
- Lenguaje: Dart.
- Plataforma de ejecución: Web.
- Gestión de estado: Cubit mediante flutter_bloc.

## Arquitectura

El proyecto debe mantener una separación de responsabilidades:

- models: modelos de datos.
- repositories: lectura y administración de datos.
- cubit: gestión de estados y lógica de presentación.
- screens: interfaces de usuario.
- assets/data: archivos JSON con datos simulados.
- test: pruebas unitarias y de widgets.

## Reglas de programación

1. Utilizar identificadores, clases y variables en español.
2. Mantener una estructura sencilla y comprensible.
3. Evitar código duplicado.
4. Utilizar null safety.
5. Implementar los estados de carga mediante clases sealed.
6. El repositorio debe implementar una interfaz.
7. Los datos iniciales deben obtenerse de un archivo JSON local.
8. No implementar bases de datos ni servicios externos.
9. Los nuevos tickets se almacenarán únicamente en memoria.
10. Utilizar Cubit para administrar las solicitudes.

## Calidad del código

- Todo el código debe compilar correctamente.
- Ejecutar flutter analyze después de cada implementación importante.
- Corregir todos los errores y advertencias.
- Implementar pruebas unitarias y de widgets.
- Evitar dependencias innecesarias.

## Uso de inteligencia artificial

- Generar código únicamente de acuerdo con los requisitos del MVP.
- Explicar las modificaciones realizadas.
- Identificar posibles errores del código generado.
- No inventar resultados de pruebas ni métricas.
- Mantener un registro de las instrucciones, resultados y correcciones.