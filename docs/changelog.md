# Changelog de AeroScore

Formato basado en Keep a Changelog y SemVer. Previo a 1.0 se usa
0.MINOR.PATCH, con minor por cierre de funcionalidad.

## Unreleased

Sección de trazabilidad por frente desde el cierre de 0.3.0 hasta el
cierre del frente documental. Cada entrada declara su hash para que un
retroceso sepa qué cambió sin leer código. La normalización de tildes
del histórico en ASCII viaja al frente de catálogo con F1.2b, para no
mezclar naturalezas en este gesto.

### Catálogo compartido

* F1.1 piezas por crear con su piloto, incluida la hoja modal con primer
  consumidor vivo. Sin hash individual trazado, cierre previo a la regla
  de documentación continua; su traza está en la bitácora por bloque.
* F1.2a paleta documentada en español con tildes y en cero documentación
  pública faltante. Sin hash individual trazado, misma nota.
* F1.3 API muerta del botón y del avatar y los doce tokens sin consumidor,
  con sus citas reconciliadas. Sin hash individual trazado, misma nota.
* G1 a G5 y RoleBadge, frente de creación del catálogo (244a03d).
* F-CENSO guarda del censo y exclusión de la capa de tema (163856e).
* F-CAT retira las fábricas muertas del diálogo, cura la aserción del
  selector y tensa los pisos del censo a cero, seis y seis (44ec04b).

### Adopción de superficies de gestión

* F-AD1 hojas y selectores adoptan el catálogo (8127663).
* F-AD1b las cuatro hojas de selección se unifican a gradiente y 0.95
  (4ffeccd).
* F-AD1c el roster de competidores del equipo adopta el catálogo (70fae11).
* F-AD2 formularios de evento y equipo adoptan el catálogo (bd3cec4).
* F-AD3d autenticación y aprobación adoptan el catálogo (32583d3).
* F-AD3a la sección de equipos adopta el catálogo y el aviso de guardado
  queda en una sola fuente (9fba7b7).
* F-AD3b y F-AD3c competidores y eventos adoptan el catálogo (774202c).
* F-AD4 la tarjeta de rol adopta el catálogo y su selector pasa a hoja
  (c923073).
* F-AD5 cierra el frente de adopción con identidad del menú y reglamento
  unificados (678b895).

### Micros de catálogo y contrato

* Micro acento del aviso contra su superficie inversa (59aadeb).
* Micro retiro del lineal redundante en el formulario de competidores
  (e033e3e).
* Micro contrato de llenado del fondo y desbordes del panel (c1d08d4).
* Micro covarianza del firstWhere de jueces adicionales (e80b607).
* F-CAT-R renombra la bandera del fondo a reducedGlow, que describe su
  efecto real, con la prueba del fondo como tercer consumidor (b900c22).

### Documental

* F-DOC-1 reescribe el plan de frentes con el orden vigente (f38c862).
* F-DOC-2 reescribe la guía del catálogo contra el árbol (f277352).
* F-DOC-3 reconcilia README e informe con la medición fresca (8e98297).
* F-DOC-4 rellena la traza de frentes con hash por entrada (ca834f8).
* F-DOC-5 registra los frentes nuevos, marca los cierres pendientes y fija
  la decisión de que el usuario creado por el administrador nace activo
  (48ac509).

### Dominio y datos

* F3.3 enumera el estado de cuenta y retira los literales sueltos de
  entidad, modelo, enrutador, repositorios, notificadores, sección,
  tarjeta y vista pendiente, más sus tres pruebas. La conversión al
  backend vive en storageValue y la lectura en fromStorage con caso
  desconocido. El registro escribe storageValue y no el objeto enumerado
  (ec24908).

### Integridad de rosters de equipos (F-EQ-INTEGRIDAD)

* Reglas puras de integridad, 5e41048: rosterDuplicates, coachDuplicates,
  teamCompositionError, rosterOrphans y rosterInactiveMembers como funciones
  puras con ocho pruebas, mas el registro de la limpieza de datos que cerro
  con cero duplicados y cero derivas. Validado con matriz de auditoria de dos
  lados y limpieza confirmada por script con verificacion posterior.
* Disponibilidad por autoridad y hoja de solo altas, a4ce3e7:
  availableIdsByAuthority cruza candidatos activos contra todos los rosters
  menos el editado, el provider propaga el fallo de carga como error visible
  con reintento, y la hoja excluye a los miembros actuales y emite solo
  anadidos que el formulario une a sus chips. Validado con nueve pruebas
  nuevas y ojo completo de alta, baja y reposicion de un miembro.
* Sincronia de proyecciones, 4fdabf5: el repositorio valida duplicados de
  roster y entrenador sobre todos los rosters antes de escribir, y tras el
  guardado autoritativo sincroniza teamId y teamName con diff puro y fallo
  parcial aislado que no convierte el guardado en fracaso. Validado con siete
  pruebas de repositorio con mocktail y suite global en ciento setenta y siete.
### Gestión de usuarios y credencial administrativa (F-USERS)

* Renombre y catálogo de secciones, e3152cf: la gestión de roles pasa a
  usuarios y el enum de secciones a catálogo, porque el sufijo section
  significa vista en este código. Validado con grafo de consumidores y
  conteos sin aumento.
* Filtros colapsables, acb61fa: las dos barras de filtro viven en un
  colapsable con resumen de activos en la cabecera; búsqueda y lote quedan
  fuera. Validado con ojo en claro y conteos sin aumento.
* Bandera de rotación en dominio y modelo, 1131837: passwordChangeRequired
  entra en entidad y modelo con copia explícita en toEntity, que es por
  donde lee el repositorio. Validado con pruebas de mapeo.
* Puerta y pantalla de rotación, 46e33ae: el enrutador obliga a cambiar la
  contraseña temporal antes del módulo y la pantalla la rota con
  reautenticación, porque cambiarla invalida el token vigente. Validado con
  sondas de regla y ojo en claro y oscuro.
* Creación administrativa, 44a6bc9: UserForm crea cuentas activas con
  temporal autogenerada de una sola vez y diálogo que no se cierra tocando
  fuera; índices únicos mapeados a español. Validado con puerta de nueve
  rutas y ojo completo.
* Parcheo en sitio, 12be535: las escrituras confirmadas se parchean en el
  estado cargado sin recargar la lista; solo se parchea lo que el
  repositorio aceptó. Validado con prueba de lote con fallo y ojo sin
  esqueletos.
## 0.3.0 - Gestion de usuarios y aprobacion cerradas

Anadido

Seccion propia de usuarios en el panel, con encabezado, contador,
busqueda, filtro de estado, filtro de rol, refrescar y estado vacio.
Transiciones de cuenta: aprobar, desactivar, reactivar y rechazar, con
confirmacion para las destructivas.
Lote de aprobacion y rechazo sobre el filtro de pendientes, y de
reactivacion sobre el de inactivos, con conteo en el rotulo, salto de
quien ya esta en destino, continuacion ante fallo y resumen honesto.
Funcion pura de lote con su tipo de resultado, y cuatro pruebas.
Doble a mano del contrato de usuarios para pruebas.
Catalogo: estado vacio y barra de filtros controlada, con seis pruebas.
Dos pruebas de render a ancho estrecho para etiqueta y boton.
Texto claro en el manifiesto de depuracion de Android, para alcanzar el
backend en red local desde un telefono fisico.

Cambiado

El boton primario toma el degradado de marca por defecto, sin tocar
ningun sitio de llamada.
Configuracion reducida a preferencias, la gestion de usuarios sale de
ahi y gana entrada propia en el menu lateral.
La tarjeta pregunta al dominio por el estado en vez de duplicar
literales, y sus acciones se apilan con aprobar arriba.
El dialogo de alerta toma roles del esquema ambiental, con lo que su
titulo y sus botones se leen en claro y en oscuro.
Etiqueta de campo y rotulo de boton pasan a texto flexible con salto de
linea, nunca truncado.
El titulo del dialogo salta de linea en vez de cortarse, porque el
conteo de cuentas es dato de seguridad.
La seccion de equipos reinicia el desplazamiento al cambiar entre lista
y formulario.

Corregido

El flujo de aprobacion: verificar estado ya no manda credenciales
vacias, y el aviso se deriva del resultado tipado, no de la pantalla.
La accion de aprobar existia en contrato, datos y notificador pero no
tenia consumidor en la interfaz.
Los fallos de escritura de rol y de estado ya no son silenciosos.
El texto de busqueda de usuarios se escapa antes de interpolarse en el
filtro.
Los tres jurados ya no aterrizan en la pantalla de puntuacion a medio
construir al iniciar sesion.
El alcance del lote: con filtro todos podia desactivar a miembros
activos, ahora solo aparece en el filtro que le da sentido.
Dos desbordes de render en el catalogo, invisibles para el analizador.

Eliminado

Getter muerto de expiracion de sesion de la entidad de usuario, mal
alojado porque deducia la expiracion del registro y no de la sesion.
Maquinaria muerta del envoltorio de campo: clave global de tipo crudo,
deteccion interna de errores, escuchador, clase de notificacion sin
disparador y parametro de foco sin consumidores.
Ternario redundante del icono del dialogo, con las dos ramas identicas.

## 0.2.0 - Equipos cerrada

Anadido

Utilitario de escape de filtros de PocketBase en core, con siete
pruebas, adoptado por equipos y pendiente en competidores y eventos.
Suite de pruebas de equipos: veintidos casos de entidad y de los
notifiers de lista y formulario, con doble del contrato hecho a mano.
Anotacion de inmutabilidad en la entidad, con meta declarado como
dependencia directa del manifiesto.
Registro de casos borde de disponibilidad, correccion de vocabulario
a puntuacion y orden de frentes por direccion de dependencia.

Cambiado

Validacion de negocio unificada en la entidad, que exige la relacion
del entrenador y al menos un competidor.
Igualdad sobre campos de contenido, excluyendo la proyeccion del
entrenador y las marcas de tiempo.
Modelo tipado contra el esquema vivo, con marca de actualizacion y
sin enviar campos que no son columnas.
Repositorio sin comprobacion de rol en cliente, con clausulas de
excepcion tipadas y valores de filtro escapados.
Borrado logico coherente: la lista filtra inactivos en carga y
recarga, asi que un equipo borrado no reaparece.
Notifier de formulario sin error fantasma entre reintentos.
Confirmacion del selector de entrenador deshabilitada sin seleccion.
Forma completa de la feature: documentacion publica, ochenta columnas
y formateador canonico.

Corregido

Inyeccion de filtro por interpolacion sin escapar en las consultas.
Etiqueta de identificacion del selector de competidores, en ingles.
Cabecera del contrato, que apuntaba a administracion.
Trazas de depuracion con emojis en el selector de entrenador.

Eliminado

Selector de planilla, que recogia un archivo sin campo donde
persistirlo. La funcionalidad vuelve como fase obligatoria.
Comprobacion redundante de rol en el cliente, que el server ya
garantiza por reglas de coleccion.
Chequeos de negocio duplicados en el formulario.

## 0.1.0 - Administracion cerrada

Anadido

Suite de pruebas de administracion: veintiun casos en cinco archivos
de dominio, datos y casos de uso, con doble hecho a mano.
Catalogo tipografico completo con los quince roles de TextTheme.
Configuracion de lanzamiento del editor con URL de backend por
plataforma.
Documento de intenciones con deudas de toolchain, cabeceras, layout y
pase visual.

Cambiado

Repositorio de administracion podado a dos metodos y rehecho con el
patron de inferencia del repositorio de competidores.
Proveedor de administracion con cliente global inyectado que restaura
la sesion, y AsyncValue que conserva el Failure tipado.
Vista del panel con seccion derivada de la ruta, navegacion tipada
desde el enum, cierre de sesion esperado y usuario protegido.
Reglamento con datos tipados en lugar de mapas dinamicos.
Tarjeta de roles, configuracion y gestion de roles legibles en modo
claro y oscuro mediante el esquema de tema.

Corregido

Tres bloqueos reales de compilacion en los formularios de evento y
equipo.
Carga infinita de la gestion de roles por falta de disparo inicial,
con espera de trescientos milisegundos en el buscador.
Rol desconocido ofrecido como asignable.
Asercion de ListTile y desborde de un pixel del panel.
Subtitulo del reglamento invisible que desplazaba el titulo.
Salto final en sesenta y ocho archivos del arbol.

Eliminado

Provider y header muertos del panel, probados por grep de consumidores
vacio.
Hojas de competidor y equipos, provider de coaches y gestion de roles
reubicados a sus features, cerrando cinco dependencias invertidas.

## Historico sin etiqueta

Saneamiento parcial de autenticacion, competidores y eventos en
sesiones anteriores, plegado aqui sin etiquetas retroactivas porque no
se planearon para etiquetar.