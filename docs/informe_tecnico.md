# Informe técnico de AeroScore

## 1. Propósito

Radiografía honesta del estado real de la aplicación y base para auditoría de calidad. No es material de marketing. Se actualiza en el mismo commit que cierra cada funcionalidad, junto con el changelog y la versión.

La bitácora de decisiones, el registro de deuda con precondiciones y las correcciones de método del lead viven en `docs/intentions.md`. Este informe no las duplica: las apunta.

## 2. Arquitectura

Organización feature first con Clean Architecture en cuatro capas por funcionalidad: dominio, datos, inyección y presentación. El orden de ataque dentro de cada funcionalidad es fijo y no negociable.

Dominio: tipos, enums, entidades y contratos de repositorio. Se valida con análisis estático y prueba de unidad de igualdad y validación. El modelado es mixto por decisión: administración usa Freezed, equipos y usuario son clases manuales con migración registrada. No se impone Freezed como mandato único mientras esa migración no se ejecute.

Datos: modelos con mapeo explícito y lectura segura de mapas, implementaciones de repositorio con manejo explícito de errores. Se valida con análisis estático. La prueba de repositorio con dobles está diferida por desviación registrada: el cliente de PocketBase no es inyectable.

Inyección: proveedores de datos, únicos por funcionalidad, con cliente global inyectado para que todas las consultas lleven token.

Presentación: estados, notificadores, vistas y widgets del catálogo de marca. Se valida con análisis estático y pase visual. Las pruebas de widget se exigen para pieza de catálogo nueva o tocada, con render a ancho estrecho; para vistas de feature siguen diferidas al frente de shared.

Cierre: commit atómico por naturaleza con mensaje que refleje el cambio real.

Árbol de lib:

`lib/src/core`: tema, rutas, inyección global, errores y utilidades.
`lib/src/shared`: catálogo de widgets Aero y componentes comunes.
`lib/src/features/admin`: panel de administración.
`lib/src/features/auth`: autenticación, sesión, aprobación y gestión de usuarios con sus roles y estados.
`lib/src/features/competitors`: gestión de competidores.
`lib/src/features/events`: gestión de eventos.
`lib/src/features/teams`: gestión de equipos.
`lib/src/features/scoring`: módulo de puntuación, en construcción.

## 3. Stack y decisiones

Estado: Riverpod 3.x con proveedores manuales tipados. La migración a anotaciones viaja en el frente de toolchain, no dentro de una feature a mitad de ciclo, para no mezclar manual y generado en la misma funcionalidad.

Enrutamiento: GoRouter con la ruta como fuente de verdad de la sección activa donde aplica.

Modelado: mixto y declarado. Freezed en administración; clases manuales en equipos y usuario, con la limitación de copia nulable registrada y test canario que avisará cuando Freezed la resuelva. Regla: nunca editar el generado, regenerar con build_runner.

Errores: either_dart con Left de Failure tipado. La clase base Failure implementa Exception para permitir propagar el fallo por throw sin violar el lint de solo lanzar errores.

Backend: PocketBase con cliente global que restaura la sesión desde SharedPreferences. Los repositorios reciben el cliente inyectado, no construyen el suyo.

UI: Material 3 con catálogo Aero propio. Regla operativa: si un widget del catálogo cubre la necesidad, se usa el catálogo; si no, se extiende el catálogo antes de improvisar en la vista. Toda decisión de widget se contrasta con el árbol y con la guía de uso, que ya inventaría solo lo que existe.

Tipografía: Sora para títulos y Manrope para cuerpo, con los quince roles de TextTheme declarados. Un rol ausente anula en silencio tamaño, peso y color vía copyWith.

Idioma: código en inglés, comentarios e interfaz en español.

## 4. Estado por módulo

Administración: CERRADA en 0.1.0 y adoptada en el frente de adopción. Panel con navegación tipada derivada del enum y sección sincronizada desde la ruta. En 0.3.0 ganó la sección de usuarios, así que el catálogo de secciones pasó de seis a siete. En el cierre de adopción unificó su identidad con la barra inferior y curó el reglamento con pares semánticos medidos. Cero errores y cero advertencias. Dieciséis informaciones de documentación pública en sus dos widgets de presentación.

Equipos: CERRADA en 0.2.0. Validación unificada, igualdad sobre campos de contenido, modelo tipado contra el esquema vivo, escape de filtros y borrado lógico coherente. Incrementos funcionales registrados como frentes propios: disponibilidad de asignaciones y coherencia de modalidad del roster. La planilla es fase obligatoria. Cero errores, cero advertencias y cero informaciones.

Usuarios y aprobación: CERRADA en 0.3.0. Sección propia con filtros en cliente, búsqueda, refrescar y estado vacío del catálogo. Transiciones de cuenta con confirmación para las destructivas, y lote sobre el filtro que le da sentido. Cero errores y cero advertencias.

Autenticación: flujo de aprobación cerrado de extremo a extremo y entidad documentada. Tarjeta de rol adoptada con selector en hoja del catálogo. Deuda funcional abierta: la clase de aprobación pendiente no está marcada como final, la ventana de solapamiento en restauración de sesión requiere prueba, y el cierre de sesión abandona la llamada remota sin error recuperable. Deuda de raíz: el estado de cuenta es cadena suelta y pide enumerado con conversión. Cero errores y cero advertencias.

Competidores: saneada en análisis estático y adoptada en el frente de adopción de secciones. Cabecera con ruta vieja y adopción del escape de filtro pendientes. Cero errores y cero advertencias.

Eventos: adoptada en los frentes de adopción de formularios y secciones. Los once errores de presentación que declaraba el retrato de 0.3.0 desaparecieron: el formulario y la lista migraron al catálogo y se curaron cinco errores heredados en el frente de formularios y los restantes en la adopción posterior. Queda una advertencia de marcador por hacer en la entidad de estadísticas. Cabecera con ruta vieja y escape de filtro pendientes. Sin prueba de repositorio.

Puntuación: en construcción, no código muerto. Tiene tres modelos, repositorio, notificador, vista y dos widgets en su carpeta de presentación, con cincuenta y dos errores concentrados en lecturas implícitas de dinámico y una advertencia de marcador por hacer. Sus rutas ya no se alcanzan por inicio de sesión. Se reaudita y reescribe en su frente, con el esquema real delante.

Visitante y resultados: no existe. El espectador acaba en la pantalla de cuenta pendiente aunque esté aprobado, lo cual es falso.

Sincronización: no iniciada.

Catálogo compartido: veinte piezas reales en veintiséis archivos, inventariadas en la guía viva. Cero errores. Deuda interna: dos de Material en el diálogo de alerta, aserción latente del selector y bandera del fondo con nombre que miente. Viaja al frente de catálogo.

## 5. Métricas medidas al cierre 0.3.0

Esta sección es un retrato histórico del cierre 0.3.0, no el estado actual. Sus cifras son las medidas en ese hito y se conservan como registro. El estado actual vive en el README, y cada hito futuro añade su propia sección en lugar de mutar esta.

Pruebas: setenta y nueve, verdes.

Errores de análisis: sesenta y seis. Primera bajada de la línea base, que estaba en sesenta y siete.

Distribución de errores: puntuación cincuenta y dos, eventos once, catálogo compartido tres. Los once de eventos son cinco en la vista de lista y seis en el formulario.

Advertencias: cuatro, todas de estilo de comentario por hacer.

Informaciones: ochocientas ochenta del analizador. El editor muestra ochocientas ochenta y cinco porque sintetiza cinco entradas desde comentarios por hacer, que no son diagnósticos del analizador. La autoridad de este informe es el analizador, no el contador del editor.

Módulos en cero avisos: solo equipos. Administración dejó de serlo al recibir los dos widgets del panel con dieciséis informaciones, y la sección de usuarios con su tarjeta tampoco, porque la tarjeta vive ahora en autenticación, que suma veinte.

## 6. Deuda técnica, por bloqueo de lanzamiento

Primero lo que impide publicar:

Manifiesto principal de Android sin permiso de red. Corrección de la deuda previa: depuración y perfil sí lo declaran, así que el bloqueo es de lanzamiento, no de dispositivo físico. Depuración ya permite texto claro para el backend en red local.

URL de producción del entorno como marcador.

Rutas de puntuación hacia pantalla sin construir.

Destino del espectador inexistente.

Guard de rutas por prefijo, no por permisos dinámicos. La colección Roles existe sin datos sembrados ni consumidor.

Sincronización sin conexión, con precondición de colección de cola.

Después lo que degrada calidad sin impedir publicar:

Tokens semánticos de marca. Los de estado ya se cerraron: las variantes del badge usan tinte suave con texto saturado por modo y su contraste está verificado por prueba numérica. Queda el fucsia de la variante primaria, marginal con blanco para texto pequeño.

Enumerado de estado de cuenta.

AppEnvironment como segunda fuente de verdad de entorno.

Notifiers de interfaz dentro de data di.

Prueba del repositorio de administración contra PocketBase, con precondición de cliente inyectable.

Heurística de dos segundos de la actividad, con precondición de colección de auditoría.

Monograma fijo en el menú lateral en lugar de avatar de usuario.

Selector de tema con persistencia e interruptor.

Aviso de build_runner contra el analyzer, clavado por la cadena de riverpod_lint. No se resuelve con actualización suelta.

Cabeceras con ruta vieja en archivos de competidores y eventos.

Registro de rol desconocido solo de depuración.

Prueba de widget del guard de alcance del lote, diferida con ruta y casos escritos.

Anchura del diálogo de confirmación, registrada como pulido y no como bloqueo, porque el conteo ya se lee completo.

Escape de filtros pendiente en competidores y eventos.

Tres marcadores por hacer en core, eventos y puntuación.

Deuda interna del catálogo: dos de Material en el diálogo de alerta, aserción latente del selector y bandera del fondo con nombre que miente. Viaja al frente de catálogo.

Reglas de negocio de equipos sin aplicar: membresía única y tamaño por categoría. Viaja al frente de reglas.

Capa de datos de eventos con desajuste de clave que impide crear. Viaja al frente de datos de eventos.

Colección Roles creada pero vacía, sin permisos sembrados. Viaja al frente de sembrado de roles.

## 7. Checklist de cierre de funcionalidad

Dominio, datos, inyección y presentación en el orden fijo.

Proveedores tipados, sin mezcla de manual y generado en la feature.

Vistas usando el catálogo, sin widgets crudos duplicados.

Documentación pública en español completa.

Líneas dentro de ochenta columnas y salto final.

Directivas ordenadas alfabéticamente.

Pruebas de unidad de dominio y de lógica de presentación. La prueba de repositorio está diferida por desviación registrada.

Pieza de catálogo nueva o tocada: prueba de render a ancho estrecho, porque el analizador no detecta desbordes.

Pase visual en modo claro y oscuro como gate PREVIO al commit cuando la feature toca superficie: se ejecuta con la app recargada contra la lista de puntos de riesgo que el lead declara en la entrega, y todo defecto destapado se arregla antes de commitear, no después. No se commitea superficie sin haberla visto en vivo.

Commit atómico por naturaleza con mensaje descriptivo.

Cierre documental: un commit que sube versión, escribe changelog, actualiza este informe e intentions, y etiqueta. Antes de abrir la siguiente feature.

## 8. Ritual de puerta de calidad

Generador solo cuando el cambio toca fuentes anotadas, clases con partes generadas o el manifiesto. En el resto, análisis más pruebas.

Análisis filtrado al perímetro tocado, sin severity ocho nuevo. Los avisos previos de otros frentes no bloquean, se anotan como deuda de su frente. La línea base del perímetro se mide antes de afirmar que está vacío.

Pruebas en verde.

Guardia de estado antes de cada commit: solo las rutas esperadas.

Mensaje en archivo temporal UTF8 sin BOM, commit limitado por rutas, borrado del temporal, estado final vacío. Los archivos nuevos se preparan antes porque esa forma solo acepta rutas conocidas.

Cada bloque de terminal declara su propia codificación, ruta y mensaje.

Toda prueba viva se reporta declarando el modo de recarga usado.

## 9. Versionado

Esquema SemVer previo a 1.0: 0.MINOR.PATCH. Minor por cierre de feature, patch por corrección. 1.0.0 exige esquema de PocketBase congelado y las features auditadas con pruebas.

Hito actual: 0.3.0, gestión de usuarios y flujo de aprobación cerrados.

Hitos previos: 0.1.0 administración, 0.2.0 equipos. El trabajo parcial de auth, competidores y eventos de sesiones anteriores se pliega en el changelog como histórico sin etiquetas retroactivas.

Mecanismo: en el commit de cierre documental se sube la línea version del manifiesto, se añade entrada en el changelog, se actualiza este informe e intentions, y se crea etiqueta anotada. Un solo gesto ata docs y versión.

Sufijo de prelanzamiento para estados no auditados que necesiten build: 0.X.0-rc.N.

## 10. Registro de método

Las correcciones de método del lead no se listan aquí. Viven en `docs/intentions.md`, con su causa raíz y su contramedida, porque son bitácora interna de proceso y no estado del producto. El patrón recurrente registrado es actuar sobre suposición en vez de sobre evidencia leída, y las contramedidas adoptadas son leer el contrato o el grafo antes de escribir, medir la línea base antes de afirmar que un perímetro está limpio, entregar toda edición con ancla única, y probar cada contramedida en sus dos casos antes de declararla estándar.