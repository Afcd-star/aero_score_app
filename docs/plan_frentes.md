# Plan de frentes restantes, con criterios de aceptación

Estado medido al reescribir este plan.
* HEAD al redactar: ec24908, cierre del enumerado de estado de cuenta.
* Analizador del CLI con alcance del config: 52 errores, 3 avisos, 501
  informaciones. Pruebas verdes: 135.
* Censo de deuda: 0 hex, 6 de Material no primitivo y 6 crudos de widget.
* Reparto medido de los 6 crudos: puntuación 5 y enrutador 1.
* Reparto medido de los 6 de Material: puntuación 5 y enrutador 1.

Los 52 errores viven todos en puntuación, hipótesis coherente con el
reparto histórico y verificable por área en F-DOC-3 antes de afirmarse
como hecho en README e informe.

Este plan sustituye al anterior, cuya base quedó vencida por quince
commits de catálogo, adopción y micros. El HEAD y las cifras que este
plan reemplaza viven en el historial de git, que es su fuente de
procedencia, no este documento.

## Principios de orden

1. La dirección de dependencia manda: catálogo final antes que las
   funcionalidades que lo adoptan, para que cada pantalla adopte una sola
   vez.
2. Puntuación se construye al final de su eje, porque consume identidad de
   juez, roster, categoría y evento.
3. La vista de visitante consume la salida de puntuación y va después.
4. La fase inicial es construir puntuación y visitante de verdad, no solo
   sanear gestión.
5. El reordenamiento de producción va al final, cuando exista juez que
   consuma el permiso y visitante que vea el resultado protegido.
6. Las reglas de negocio de equipos van antes que la capa de datos de
   eventos, porque eventos codificaría esas reglas dos veces si se adelanta.
7. La documentación del repo se reescribe después de cerrar adopción y
   antes de los frentes funcionales, con este plan y la guía personal del
   autor como insumos.

## Reglas transversales

* Ningún frente se commitea sin su puerta. Los de superficie exigen gate de
  ojo previo al commit contra la lista de puntos de riesgo que el lead
  declara. Los de forma se verifican por número. Los documentales no exigen
  ojo.
* Cada frente declara su precondición de lectura. Si el lead no ha leído el
  archivo, pide el archivo antes de anclar sustituciones. Prohibido anclar
  contra la guía vieja de catálogo.
* Documentación continua: cada cierre de frente añade su entrada al
  changelog con qué cambió, sus números y su hash. El corte de versión, el
  informe consolidado y la etiqueta anotada se hacen una sola vez en F7.1.
* Al cerrar un frente se marca su título con (Frente completado) y su hash,
  en este plan y en la guía personal del autor.
* Los identificadores de frente son estables. El orden vive en la tabla, no
  en el número del identificador, porque renumerar rompe la traza de los
  commits publicados.
* Idioma conforme a la norma de la casa: identificadores en inglés, prosa,
  comentarios y mensajes en español con tildes. Sin formas verbales de
  mejora forzada de rendimiento.
* Commits limitados por rutas, con ubicación en el plan, qué se hace con
  números, por qué, qué no se toca y qué valida la puerta.
* Recarga: cambio de rutas, proveedores, clases selladas o enumeraciones
  exige reinicio en caliente antes de juzgar. Cambio de manifiesto,
  recursos o nativo exige parada completa. Ninguna prueba viva se reporta
  sin declarar el modo de recarga.

## Tabla maestra de orden

| Orden | Frente | Naturaleza | Puerta | Precondición de lectura | Base esperada al cerrar | Estado |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | F-DOC | documental | número y grep | textos vivos del repo | documentos iguales al árbol | (Frente completado) ca834f8 |
| 2 | F-CAT | catálogo interno | grep, prueba y ojo propagado | diálogo, selector, fondo y progreso | material 6 | (Frente completado) 44ec04b |
| 3 | F-CAT-R | catálogo interno | grep y prueba | los tres consumidores del fondo | cero referencias al nombre viejo | (Frente completado) b900c22 |
| 4 | F3.3 | dominio | prueba numérica | entidad y modelo de usuario, enrutador, filtro, tarjeta | cero literales de estado | (Frente completado) ec24908 |
| 5 | F-USERS | presentación de autenticación | grep, prueba, sonda y ojo | sección de usuarios, su proveedor, entrada de menú, regla de creación y regla de actualización del servidor | crear usuario activo con temporal y rotación obligatoria, filtros colapsables, puerta y pantalla de cambio, parcheo en sitio, sección y proveedor renombrados | (Frente completado) 12be535 |
| 6 | F-EQ-INTEGRIDAD | dominio y datos | grep, prueba y ojo | reglas puras de roster, disponibilidad por autoridad, hoja de solo altas, sincronia de proyecciones | integridad de pertenencia con autoridad unica en competitorIds y umbral minimo de una sola fuente | (Frente completado) 4fdabf5 |
| 7 | F-EVT-DATOS | datos, bloqueante | prueba de repositorio | repositorio de eventos, proveedores de datos, cliente | eventos crean y leen | pendiente |
| 8 | F-AUDIT | backend y datos | prueba de repositorio y ojo | proveedor de actividad, entidad, migraciones | auditoría real, inferencia retirada | pendiente, depende de backend |
| 9 | F-ROLES-SEED | backend y datos | prueba de lectura y ojo del guard | esquema de Roles, sembrado, consumidor del permiso | roles con permisos reales | pendiente, depende de backend |
| 10 | F-SEC | seguridad de datos | prueba con casos escritos | repositorios y escapador de filtros | cero interpolación sin escapar | pendiente |
| 11 | F-RES | residual | grep y prueba | grafo de consumidores de cada pieza muerta | crudo 5, material 5 | pendiente |
| 12 | F2.1 | dominio y presentación | grep y ojo | vistas con validadores, decisión de códigos o cadenas | mensajes desde catálogo | pendiente |
| 13 | F2.2 | superficie | prueba de widget y ojo | aero_select y aero_textarea | validación al primer desenfoque | pendiente |
| 14 | F4.1 | herramienta | gate global y pub outdated | versiones objetivo verificadas | cero aviso de cadena | pendiente |
| 15 | F5.1 | construcción | prueba y esquema vivo | esquema de PocketBase y modelos de puntuación | errores 0, crudo 0, material 0 | pendiente |
| 16 | F5.2 | construcción | ojo con datos reales | salida de puntuación construida | visitante con destino propio | pendiente |
| 17 | F5.3 | backend, datos y presentación | ojo y prueba de subida | migraciones de Teams reconciliadas | planilla real | pendiente |
| 18 | F0.2 | superficie y nativo | parada completa y ojo | main y paleta | corte de capa invisible | pendiente |
| 19 | F6.1 | nativo y seguridad | dispositivo y release | manifiestos y F-ROLES-SEED cerrado | release con red y guard dinámico | pendiente |
| 20 | F6.2 | backend y dominio | ciclo offline completo | colección de cola en migración | ciclo reconcilia | pendiente |
| 21 | F7.1 | documental y versión | número | estado final del árbol | versión, changelog, informe y etiqueta atados | pendiente |

## Subgestos de F-DOC, en orden

* F-DOC-1, este gesto: reescritura de este plan con orden vigente, frentes
  cerrados con hash, absorciones declaradas y bloqueos registrados.
* F-DOC-2: guía del catálogo contra el árbol, con inventario fresco medido
  por listado de archivos, contrato de que solo inventaría lo vivo en
  shared, y corrección de la lista de rechazados que hoy incluye piezas que
  sí existen.
* F-DOC-3: README e informe con medición fresca por área, estados de módulo
  reales y lista de deuda reconciliada contra la bitácora.
* F-DOC-4: changelog con entradas agrupadas por fase desde 0.3.0 hasta el
  cierre de adopción, cada una con su hash, para que un retroceso tenga
  traza sin leer código.

## Frentes cerrados

* F1.1 piezas por crear con su piloto, incluida la hoja con primer
  consumidor vivo (Frente completado)
* F1.2a paleta documentada en español con tildes (Frente completado)
* F1.3 API muerta del botón y del avatar y tokens sin consumidor (Frente
  completado)
* G1 a G5 y RoleBadge, frente de creación del catálogo (Frente completado)
  244a03d
* F-CENSO guarda del censo y exclusión de la capa de tema (Frente
  completado) 163856e
* F-AD1 hojas y selectores al catálogo (Frente completado) 8127663
* F-AD1b gradiente y altura unificados en las cuatro hojas (Frente
  completado) 4ffeccd
* F-AD1c roster de competidores del equipo (Frente completado) 70fae11
* F-AD2 formularios de evento y equipo (Frente completado) bd3cec4
* F-AD3d autenticación y aprobación (Frente completado) 32583d3
* Micro acento del aviso contra su superficie inversa (Frente completado)
  59aadeb
* Micro retiro del lineal redundante (Frente completado) e033e3e
* Micro contrato de llenado del fondo (Frente completado) c1d08d4
* F-AD3a sección de equipos y aviso único (Frente completado) 9fba7b7
* F-AD3b y F-AD3c secciones de competidores y eventos (Frente completado)
  774202c
* Micro covarianza del firstWhere de jueces (Frente completado) e80b607
* F-AD4 tarjeta de rol con selector en hoja (Frente completado) c923073
* F-AD5 panel, identidad del menú y reglamento unificados (Frente
  completado) 678b895
* F3.1 y F3.2 cerrados en lo medido, con residuo reasignado a F-SEC y F-RES
* F-DOC-1 plan de frentes reescrito con orden vigente (Frente completado)
  f38c862
* F-DOC-2 guía del catálogo contra el árbol (Frente completado) f277352
* F-DOC-3 README e informe reconciliados (Frente completado) 8e98297
* F-DOC-4 changelog con hash por entrada (Frente completado) ca834f8
* F-CAT fábricas muertas fuera, aserción del selector curada y pisos del
  censo tensados a cero, seis y seis (Frente completado) 44ec04b
* F-DOC-5 registro de frentes nuevos y decisión de usuario activo
  (Frente completado) 48ac509
* F-CAT-R renombre de la bandera del fondo a reducedGlow, con su prueba
  como tercer consumidor (Frente completado) b900c22
* F3.3 enumerado de estado de cuenta con storageValue en la frontera de
  datos, quince rutas (Frente completado) ec24908

## Criterios de los frentes nuevos

### F-CAT-R renombre de la bandera del fondo
* El nombre isDashboard miente: ya no distingue panel de acceso, porque el
  acceso usa imagen. Su efecto real es reducir la fuerza del lavado y
  suprimir el tercero.
* Precondición de lectura: los tres consumidores, el tablero del panel, la
  vista del marcador de módulo y la vista de rol desconocido.
* Puerta: cero referencias al nombre viejo en todo el árbol, análisis y
  pruebas sin movimiento, y ojo de no regresión en los tres consumidores.

### F-USERS presentación de usuarios

Orden real de ejecución: a renombre, b colapsable, d1 bandera, d2 puerta y
pantalla, c creación, e parcheo en sitio. La puerta y su pantalla preceden
al botón de crear porque el productor de la bandera no puede existir antes
que quien la consume: sin puerta, una cuenta nueva conservaría la
contraseña temporal conocida por el administrador sin rotarla nunca.
Queda registrada como deuda con diseño la advertencia de vínculos al
cambiar rol, F-ROLE-VINC, que tendrá fila propia en la tabla cuando
puntuaciones, equipos y eventos vinculen usuarios de verdad; hoy vive en
la bitácora de cierre con su diseño consultivo.
* Botón de crear usuario en la sección, con el usuario naciendo activo por
  decisión del autor.
* Filtros de estado y de rol dentro de un colapsable del catálogo, con la
  barra de búsqueda conservada.
* Renombre de la sección, del proveedor y de la entrada de menú, que hoy
  dicen gestión de roles y gestionan usuarios, roles y estados.
* Precondición de seguridad: leer la regla de creación de la colección en
  el servidor. Si el usuario nace activo y la creación no está restringida
  a administrador, cualquiera podría saltarse la cola de aprobación.
* Decisión pendiente del autor: si el administrador fija la contraseña
  inicial o el usuario la define después. No se asume.

## Absorciones y reasignaciones, con razón

* F0.1 y F1.5 quedan absorbidos por F-DOC, porque reconciliar cifras y
  reescribir la guía son el mismo gesto documental sobre los mismos textos.
* F1.4 queda absorbido por F-CAT, misma naturaleza de descableado interno
  de catálogo y tema.
* F1.2b queda absorbido por F-CAT, porque las tildes pendientes viven en
  los mismos archivos de catálogo que ese frente toca.
* El residuo de F3.1 y F3.2 va a F-SEC y F-RES: escape de filtros a
  seguridad, cabeceras con ruta vieja y registros de depuración a residual.
* F3.3 se reduce al enumerado de estado de cuenta, porque el chip de rol y
  el pase unificado de la tarjeta ya se cerraron en F-AD4.
* La seguridad de filtros de backend, antes listada fuera de fase, se
  nombra F-SEC y entra en la tabla.

## Bloqueos y deudas registradas que condicionan publicación

* Creación de eventos imposible: el cuerpo envía principalJudge con valor y
  el validador exige principalJudgeId vacío. Destino F-EVT-DATOS.
* Aserción de Material en el selector al reconstruir la lista filtrada:
  valor recordado por la pieza más ítem excluido por el consumidor. Destino
  F-CAT con lectura previa de aero_select.
* Devolución de éxito del formulario de evento declarada y nunca invocada.
  Destino F-RES.
* Reglas de negocio de equipos sin aplicar y sin medir con datos reales:
  membresía única y tamaño por categoría. Destino F-REG con medidor previo.
* Colección de auditorías inexistente: la actividad reciente vive de una
  inferencia de marcas de tiempo. Destino F-AUDIT.
* Colección Roles creada pero vacía, sin permisos sembrados ni consumidor.
  Destino F-ROLES-SEED, precondición del guard de F6.1.
* Punto ciego de la puerta: sin prueba del cableado de datos, un choque de
  tipos pasó con 133 pruebas verdes. Su cura, cliente inyectable más prueba
  de repositorio, vive en F-EVT-DATOS.
* Creación de usuario activo sin verificar la regla del servidor: si la
  creación no exige administrador, nacer activo es una puerta trasera a la
  cola de aprobación. Destino F-USERS, como precondición de seguridad.
* Hoja hecha a mano en el modo múltiple del selector, con casillas y
  botones crudos que duplican lo que la hoja del catálogo absorbe, y un
  valor válido pero filtrado que se pinta como Desconocido. Destino: punto
  de decisión del autor, migrarla es cambio grande y no se parchea.

## Notas de riesgo del plan

* F-DOC-2 y F-DOC-3 exigen medición fresca antes de escribir cualquier
  número: inventario por listado de archivos y reparto de errores por área.
  Ningún número se hereda de este plan ni de la guía vieja.
* F-REG, F-EVT-DATOS, F-AUDIT, F-ROLES-SEED, F5.3, F6.1 y F6.2 dependen del
  lado PocketBase, que no vive en este repo. No se cierran solo desde
  Flutter.
* F5.2 es el consumidor que justifica crear tabla y paginación, que hoy no
  existen y se declinaron por falta de superficie.
* F7.1 no acumula el changelog de todos los frentes: cada cierre ya escribió
  su entrada. F7.1 corta versión, consolida informe y etiqueta.

## Estado medido al cierre de F-AD5

Base medida con analizador del CLI, alcance del config, tras el cierre del
frente de adopción: 52 errores, 3 avisos, 503 informaciones y 133 pruebas
verdes. HEAD al redactar este anexo: 678b895.

Censo de deuda al cierre: 0 hex fuera de la paleta, 8 de Material no
primitivo y 6 crudos de widget. Reparto medido por área en F-AD5: crudo en
puntuación 5 y enrutador 1; Material en puntuación 5, diálogo de alerta del
catálogo 2 y enrutador 1.

Frentes de adopción cerrados. F-AD1, F-AD1b, F-AD1c, F-AD2, F-AD3a,
F-AD3b, F-AD3c, F-AD3d, F-AD4 y F-AD5. El catálogo compartido vive en
shared sin deuda de pantalla. La deuda restante es de catálogo interno,
dominio, datos, seguridad y herramienta, y se aborda en los frentes que
siguen.

Decisiones del autor ya fijadas para F-AD5. Acento del menú unificado con
la barra inferior, opción A. Reglamento con pares semánticos medidos en
vez de degradados sin medir, opción A. Ambas decisiones se presentaron con
número antes de tocar.

Deuda medida del primario, pendiente de clasificación. El texto blanco del
botón primario sobre el extremo fucsia del degradado da 3.14 y sobre el
violeta 5.93. El umbral aplicable depende del peso real de la etiqueta, que
no se ha leído, así que la deuda está medida pero no clasificada y no se
afirma ilegitibilidad sin ese dato.

Documentos vencidos, con corrección en F-DOC-2, F-DOC-3 y F7.1. La guía
del catálogo inventaría piezas que no existen y omite piezas que sí; el
README declara 79 pruebas, 66 errores y 880 informaciones frente a las
reales; el informe conserva su sección histórica de 0.3.0 por diseño pero
sus estados de módulo están vencidos. La autoridad es el árbol, no el
documento.