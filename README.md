# AeroScore

Radiografía técnica del proyecto. No es documento comercial ni de marketing. Es referencia interna del equipo y base para auditorías de calidad. Se actualiza al cierre de cada funcionalidad.

La bitácora de decisiones y el registro de deuda viven en `docs/intentions.md`. El informe por hito en `docs/informe_tecnico.md` y el historial de cambios en `docs/changelog.md`.

## Qué es

Aplicación móvil multiplataforma para la gestión integral de competiciones de acrobacias deportivas. Cubre el ciclo de un evento: registro de usuarios con aprobación administrativa, rechazo y desactivación de cuentas, creación administrativa de cuentas con contraseña temporal y rotación obligatoria en el primer acceso, creación y administración de eventos, gestión de equipos, alta y edición de competidores, asignación de jueces por especialidad, reglamento y consulta de estadísticas y actividad reciente. La captura de puntuación y la consulta de resultados para visitantes están en construcción.

Operar con conectividad intermitente y sentirse nativa en cada plataforma son objetivos del producto, no capacidades actuales: la sincronización sin conexión no está iniciada.

## Estado por módulo

* Administración: cerrada en 0.1.0 y adoptada en el frente de adopción. Panel con siete secciones, métricas y actividad reciente. Cero errores y cero advertencias del analizador. Dieciséis informaciones de documentación pública en sus dos widgets de presentación.
* Integridad de rosters de equipos: cerrada sin salto de version por F-EQ-INTEGRIDAD. Autoridad en teams.competitorIds con proyecciones sincronizadas tras cada escritura, selector derivado de autoridad que solo ofrece activos y liberados, hoja de solo altas, umbral minimo de dos con una sola fuente, y reglas puras de duplicados de roster y de entrenador. R-EQ-3 de cuota y homogeneidad queda congelada hasta que exista la formacion o inscripcion.
* Usuarios y aprobación: cerrada en 0.3.0 y ampliada sin salto de versión por F-USERS. Sección renombrada y propia con filtros plegados por defecto, búsqueda y refrescar. Aprobar, rechazar, desactivar y reactivar, con lote sobre el filtro que le da sentido. Creación administrativa con contraseña temporal autogenerada que se muestra una sola vez, cuenta activa con rotación obligatoria impuesta por puerta de enrutador, y parcheo en sitio de las escrituras confirmadas sin recargar la lista. Cero errores y cero advertencias.
* Autenticación: flujo de aprobación cerrado de extremo a extremo, tarjeta de rol adoptada con selector en hoja. Deuda de raíz: el estado de cuenta es cadena suelta y pide enumerado con conversión desde almacenamiento.
* Competidores: saneada en análisis estático y adoptada en el frente de adopción de secciones. Sin prueba de repositorio y con el escape de filtro pendiente de adoptar. Cero errores y cero advertencias.
* Eventos: adoptada en los frentes de adopción de formularios y secciones. Los once errores de presentación que declaraba el retrato de 0.3.0 desaparecieron: el formulario y la lista migraron al catálogo. Queda una advertencia de marcador por hacer en la entidad de estadísticas. Sin prueba de repositorio y con el escape de filtro pendiente.
* Puntuación: en construcción. Tiene tres modelos, repositorio, notificador, vista y dos widgets en su carpeta de presentación, con cincuenta y dos errores concentrados en lecturas implícitas de dinámico y una advertencia de marcador por hacer. Sus rutas ya no se alcanzan por inicio de sesión: los cuatro roles de juez aterrizan en un marcador.
* Visitante y resultados: no existe. El rol espectador no tiene destino propio y hoy acaba en la pantalla de cuenta pendiente, que le miente. Una cuenta de espectador nacida con bandera de rotación pasa primero por la pantalla de cambio obligatorio.
* Sincronización sin conexión: no iniciada. Precondición de backend: una colección de cola o de estado que hoy no está en ninguna migración.

## Métricas medidas

* Pruebas automatizadas: ciento setenta y siete, verdes.
* Errores de análisis estático: cincuenta y dos, todos en puntuación, más tres avisos que son marcadores de obra declarados.
* Advertencias: tres, todas marcadores por hacer con estilo Flutter, declarados aparte como deuda. Viven en core (pocketbase_client), eventos (event_stats_entity) y puntuación (scoring_repository_impl).
* Informaciones del analizador: quinientas tres.
* Módulos en cero errores y cero advertencias: administración, equipos, usuarios, autenticación, competidores y catálogo compartido. Los tres módulos con advertencia son core, eventos y puntuación.

Las pruebas cubren entidades de dominio, notificadores, lógica de lote, escape de filtros, piezas de catálogo con render a ancho estrecho, contraste numérico de pares semánticos y censo de deuda. Los repositorios siguen sin prueba porque el cliente de PocketBase no es inyectable: es desviación registrada, no olvido.

## Stack

* Lenguaje y SDK: Dart 3 con null safety activo.
* Framework de interfaz: Flutter con Material 3.
* Gestión de estado: Riverpod 3.x con proveedores manuales tipados. Las anotaciones y la generación viajan en el frente de herramienta, no como norma inmediata.
* Enrutamiento: GoRouter con rutas declarativas y redirección por rol.
* Backend y datos: PocketBase como fuente de verdad, con capa de repositorios propia y cliente global inyectado.
* Persistencia local: SharedPreferences para sesión, token y marca de tiempo de inicio.
* Modelado: Freezed 3 en administración. Las entidades de equipos y de usuario son clases manuales, con migración registrada.
* Serialización: json_serializable con claves explícitas.
* Resultados tipados: either_dart para separar éxito de fallo sin excepciones silenciosas.
* Gráficos: fl_chart para visualizaciones ligeras.
* Calidad estática: very_good_analysis como conjunto de reglas.
* Pruebas: flutter_test con dobles hechos a mano. mocktail sigue declarado pero sin uso; la decisión escrita es doble a mano.
* Generación: build_runner como orquestador de código generado.

## Arquitectura

Clean architecture con organización vertical por funcionalidad. Cada módulo vive aislado con dominio, datos, inyección y presentación. La regla de oro es la dirección de dependencia: presentación depende de dominio y datos, datos depende de dominio, dominio no depende de nadie. Cualquier violación se corrige en el momento. El catálogo compartido vive en `shared` y lo consumen los módulos.

## Ritual de puerta

```text
flutter pub get
dart run build_runner build --delete-conflicting-outputs
dart analyze
flutter test
flutter run
```

El generador solo es necesario cuando el cambio toca fuentes con anotaciones, clases con partes generadas o el manifiesto. En cambios de documentación, de presentación sin anotaciones o de lógica pura, la puerta es análisis más pruebas.

Toda prueba viva se reporta declarando el modo de recarga usado. Cambio de rutas, proveedores, clases selladas o enumeraciones exige reinicio en caliente; cambio de manifiesto, recursos o nativo exige parada completa.

## Lo que impide publicar

- El manifiesto principal de Android no declara permiso de red, así que la compilación de lanzamiento no tiene red. Depuración y perfil sí lo declaran, y depuración ya permite texto claro para red local.
- La URL de producción del entorno es un marcador.
- Las rutas de puntuación apuntan a una pantalla sin construir. Antes de publicar, o se construye y se prueba, o se retiran o se protegen.
- El espectador no tiene destino propio. Sin vista de resultados, su destino honesto es un marcador de módulo, no la pantalla de espera.
- El guard de rutas es por prefijo, no por permisos dinámicos de la colección Roles, que existe sin datos sembrados ni consumidor.
- La sincronización sin conexión no existe.

## Lo que degrada calidad sin impedir publicar

- Tokens semánticos de marca. Los de estado ya se cerraron con tinte suave y prueba de contraste calculado. Queda el fucsia de la variante primaria del badge, marginal con blanco para texto pequeño.
- Enumerado de estado de cuenta, para retirar los literales sueltos de entidad, modelo, enrutador, filtro y tarjeta.
- AppEnvironment como segunda fuente de verdad de entorno frente al define de compilación.
- Notifiers de estado de interfaz alojados en data di, lo que hace que datos importe presentación.
- Log de auditoría inexistente en el backend. La actividad reciente usa una heurística de marcas de tiempo.
- Registro de rol desconocido solo de depuración.
- Aviso de build_runner que compara el SDK con el analyzer, clavado por la cadena de riverpod_lint. No se resuelve con actualización suelta.
- Prueba de widget del guard de alcance del lote, diferida con ruta y casos escritos.
- Repositorios sin prueba por cliente no inyectable.
- Escape de filtros pendiente en competidores y eventos.
- Cabeceras con ruta vieja en archivos de competidores y eventos.
- Tres marcadores por hacer en core, eventos y puntuación.
- Deuda interna del catálogo: dos de Material en el diálogo de alerta, aserción latente del selector y bandera del fondo con nombre que miente.
Reglas de negocio de equipos sin aplicar: membresía única y tamaño por categoría.
- Capa de datos de eventos con desajuste de clave que impide crear.
- Colección Roles creada pero vacía, sin permisos sembrados.