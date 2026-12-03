# Guía de uso del catálogo de widgets

Estado de este documento: inventario verificado contra el árbol en el subgesto dos de documentación. La versión anterior inventariaba catorce piezas y anunciaba como faltantes cuatro que ya existen. Esta versión la sustituye.

Línea de contrato: este documento solo inventaría lo vivo en `lib/src/shared/presentation/widgets/aero`. Las piezas que salieron por pertenencia se buscan en su feature. Las vistas transversales que viven en `lib/src/shared/presentation/views`, como la pantalla de arranque, no son piezas de catálogo reutilizables y se documentan en su propio frente.

Regla de firma: este documento dice qué pieza usar y para qué. La firma exacta se lee en el archivo de la pieza antes de usarla. No se duplican constructores aquí porque se desactualizan y esta guía ya falló una vez por describir lo que no existía.

Regla de decisión: si una pieza del catálogo cubre la necesidad, se usa la pieza. Si no la cubre, se extiende el catálogo antes de improvisar en la vista. Y toda decisión se contrasta con el árbol, no con este documento.

## Inventario real, veintiséis archivos

* aero_alert_dialog: confirmación de acción destructiva o error que exige decisión. Fondo, borde y textos del esquema ambiental, así que se lee en claro y en oscuro. Su título salta de línea, no se trunca, porque puede llevar un conteo de seguridad.
* aero_avatar: representación visual de persona o equipo, con iniciales de reserva.
* aero_background: fondo decorativo de la casa, con variante de panel.
* aero_badge: etiqueta pequeña de estado o rol, con variantes semánticas y tres tamaños. Sus variantes de estado usan tinte suave con texto saturado por modo, verificado por prueba de contraste calculado. La variante primaria conserva el fucsia de marca, cuyo contraste con blanco queda marginal y es deuda de marca abierta. El color de rol se enruta por parámetro custom, porque el rol es identidad con nueve colores propios, no semántica de estado.
* aero_button: acción. Cinco variantes y tres tamaños, con modo solo icono y estado de carga. El primario toma el degradado de marca por defecto; el parámetro de degradado explícito puede sobrescribirlo.
* aero_card: contenedor de superficie agrupada.
* aero_collapsible: expandir o colapsar una sección, controlada y sin superficie propia, con animación de tamaño. Su piloto fue el filtro de fecha de eventos.
* aero_date_field: campo de fecha con selector, sin estado porque el valor lo posee el consumidor, con altura mínima de control y par semántico de tokens de relleno de entrada.
* aero_date_range_field: disparador y resumen de rango a la vez, con presentación de día y mes abreviado en español y valor de rango completo con horas.
* aero_empty_state: ausencia de datos o búsqueda sin resultado, con icono, título, mensaje opcional y acción opcional.
* aero_filter_bar: filtro de selección única con desplazamiento horizontal y título opcional. Es controlada: el índice activo lo decide el consumidor, nunca el propio widget.
* aero_form: envoltorio de formulario con autovalidación. Este archivo aloja dos piezas, el envoltorio y el par etiqueta y campo. El par muestra error externo opcional; el error interno del campo lo muestra el propio campo, no el envoltorio.
* aero_form_scaffold: andamiaje de formulario de pantalla completa, con retorno anclado arriba y cuerpo que crece y se desplaza por dentro.
* aero_input: entrada de texto de una línea.
* aero_menu: menú emergente con anclaje y accesibilidad delegados en el botón de menú de Material, y apariencia de la casa. Su elemento de fila es aero_menu_item.
* aero_module_placeholder: marcador de módulo para destinos no construidos, con título, mensaje y acción opcional.
* aero_progress: indicador de progreso para operaciones asincrónicas, con la forma que declara su contrato.
* aero_scroll_to_top: control de retorno al principio, recibe el controlador que posee el consumidor, aparece pasado un umbral, se oculta al volver arriba y bloquea el puntero mientras está oculto.
* aero_section_card: contenedor de sección, con hijo, relleno y radio. Pieza genérica de superficie, sin semántica de ningún módulo.
* aero_segmented_control: conmutador segmentado controlado, con segmentos de ancho igual, altura de control, borde exterior y divisores entre inactivos. La variante es obligatoria porque el tratamiento neutral exige un contenedor de rol alto.
* aero_select: selección de una opción en lista.
* aero_sheet: hoja modal con cabecera opcional de degradado, subtítulo, alto máximo, cierre y acciones. Absorbe el patrón de encabezado y botón de cierre que antes se duplicaba en hojas hechas a mano.
* aero_skeleton: marcador de carga con forma de contenido.
* aero_textarea: entrada de texto multilínea.
* aero_time_field: campo de hora con selector, sin estado porque el valor lo posee el consumidor, con altura mínima de control.
* aero_toast: aviso temporal con semántica de éxito, error, atención e información. Su superficie es inversa y su acento se resuelve contra el modo real, no con un token fijo de claro.

## Piezas reubicadas por pertenencia

Estas piezas no son catálogo compartido. Viven en su feature y se documentan allí.

* auth: role_assignment_card y role_badge.
* admin: admin_quick_action y admin_stats_card.
* scoring: scoring_card y scoring_form_sheet.
* teams: coach_selector_sheet, competitor_selector_sheet, team_competitors_sheet, team_form y team_list_view.
* events: event_form, event_list_view, event_status_badge, judge_selection_sheet y team_selection_sheet.
* competitors: competitor_form y competitor_list_view.

## Vistas transversales

* splash_view vive en `lib/src/shared/presentation/views`. No es pieza de catálogo reutilizable y se documenta en su propio frente.

## Adopción de superficies de gestión

Las superficies de gestión adoptaron el catálogo en el cierre de adopción. Lo que queda no es improvisar en vistas, sino curar deuda interna de piezas compartidas y de funcionalidad aparcada.

## Diferidos hasta que su superficie exista

* tabla y paginación, para resultados de visitante.
* deslizador, para captura de puntuación.
* interruptor de preferencias, para ajustes binarios de efecto inmediato. El que existía se retiró porque no tenía consumidores y nunca se renderizó.

No se crean antes de que exista la pantalla que los consume, porque crear catálogo sin consumidor es código muerto con otro nombre.

## Rechazados para esta app

Barra de menús, migas de pan, menú contextual, tarjeta al pasar el ratón, popover, información al pasar el ratón, redimensionable, proporción forzada, carrusel, área de scroll con estilo, comando con atajo, acordeón, grupo de radios, entrada de código de verificación, calendario y separador.

Razón: son de escritorio o de nicho sin superficie actual en esta app, o duplican lo que Material ya resuelve con el esquema de tema. Crearlos sería sobreingeniería y añadiría mantenimiento sin valor. Si una superficie futura los necesita, se crean entonces con su consumidor delante.

## Sistema de dos niveles de la casa

Marca con arte raster en la entrada de acceso. Trabajo con casco oscuro y lavados radiales en ambos modos. Prohibido arte a sangre en pantallas de datos. El fondo decorado sigue el brillo en panel y demás pantallas que siguen al tema, y el acceso conserva casco oscuro fijo como identidad de marca.

## Normas de uso

Toda pieza nueva o tocada viaja con prueba de render a ancho estrecho, porque el analizador no detecta desbordes. El texto de etiqueta y de acción es flexible y salta de línea, nunca se trunca, porque truncar el rótulo de una acción deja al usuario sin saber qué pulsa. Superficies y textos salen del esquema de tema, no de constantes cableadas, para que la pieza sea legible en claro y en oscuro. Y ninguna pieza guarda estado que el consumidor deba conocer: si el consumidor tiene un notificador, el índice o el valor activo vive ahí.