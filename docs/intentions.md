# Intenciones de arquitectura pendientes

Este documento registra carpetas y capacidades planeadas que
aún no tienen contrato de backend ni de dominio. No se crea
código en `lib` para ninguna de ellas hasta que exista el
esquema que la respalda. El objetivo es evitar carpetas vacías
que inviten a volcar implementación sin diseño.

## Sincronización

Precondición de backend: una colección de cola o de estado de
sincronización que hoy no existe en ninguna migración.
Precondición de dominio: un ciclo completo de evento cerrado,
es decir registro de evento, equipos, competidores, entrenadores
y jueces emitiendo puntuaciones.
Decisión: se desarrolla cuando la app logre ejecutar ese ciclo
completo de punta a punta. Mientras tanto no existe carpeta en
`lib`.

## Capacidades absorbidas

Las expresiones artística, dificultad y ejecución se modelan
dentro de la funcionalidad de calificación, que ya posee su
tipo de jurado, sus entidades y su caso de uso de puntuación
final. No se crean carpetas separadas para ellas.

El panel de administración contiene el tablero de métricas y
actividad del rol administrativo. No se crea una carpeta de
tablero aparte mientras no exista un contrato de resumen para
un rol distinto del administrador.

## Reglamento

Hoy es contenido estático tipado dentro del caparazón de
administración. Solo se convierte en funcionalidad propia
cuando exista una colección de reglamento en el backend que
permita su edición en tiempo de ejecución.

## Capitán de equipo

No es un rol de usuario. Es una capacidad extra de un
competidor, representada por su marca de capitán en la
entidad de competidor. No se añade al catálogo de identidad.

## Catálogo pendiente de shared

El catalogo actual no define estado vacio ni placeholder de
modulo. Existen empty states improvisados en la vista, lo cual
viola la regla de no improvisar cuando falta un widget de marca.

Al auditar shared, como bloque final del plan, se crean:

* AeroEmptyState para listas sin datos y resultados de busqueda
  vacios. Sustituye los empty states manuales de competitors,
  teams y role management.
* AeroModulePlaceholder para funciones aun no implementadas.
  Sustituye los destinos crudos de coach y organizer en el
  enrutador, y evalua la vista temporal de juez principal.

Mientras shared no se audite, no se crean nuevos empty states ni
placeholders improvisados en ninguna feature.

## Validacion visual pendiente

El color slate asignado al rol desconocido en el catalogo de
colores se valida en interfaz cuando se renderice el chip de rol
en la presentacion de autenticacion. Si tras verlo se confunde
con el gris de espectador, se mueve a un tono no gris. No se
considera cerrado el modelo de roles hasta esa validacion.

## Repositorio de roles postergado

La coleccion Roles existe en el backend con campo permissions de tipo
json libre y estado activo o inactivo en minuscula, renombrada a plural
por la migracion de rename. Pero no tiene datos sembrados y ningun
consumidor la lee hoy, porque la gestion de roles muta el campo role
del usuario via el repositorio de autenticacion, no la tabla Roles.

Crear su repositorio ahora seria codigo muerto. Se desarrolla cuando
existan dos precondiciones: datos sembrados en Roles y un consumidor
real que lea el catalogo dinamico de permisos. Mientras tanto el
modelo de identidad sigue siendo el enum canonico y el permiso
dinamico queda como intencion, no como implementacion.

Forma de permissions acordada para cuando se cree: arreglo de cuerdas
con los nombres del catalogo de permisos, mapeado al conjunto tipado
de dominio. El campo json del backend es opaco, asi que el cliente
fija la forma.

## Alineamiento de toolchain postergado

El aviso de build_runner que compara la version de lenguaje del SDK
con la del analyzer no se resuelve con pub upgrade. La causa raiz es
que analyzer queda clavado por la cadena riverpod_lint,
riverpod_analyzer_utils y custom_lint_visitor, cuyo sufijo de version
declara contra que analyzer esta compilado.

Precondicion: migrar la cadena completa de riverpod de forma
coherente, incluyendo annotation y generator, con versiones objetivo
verificadas por pub outdated y gate global, no por upgrade suelto.

Consecuencia observada del intento fallido: pub upgrade movio 43
dependencias, includo dos saltos mayores en build y equatable, y
build_runner 2.15 elimino la bandera delete conflicting outputs que
usa el ritual de gate. Se revertio el lock sin commitear.

Decision derivada: la capa cuatro de admin usa providers manuales,
como el resto de la casa, y la migracion a anotaciones viaja en este
frente junto con la cadena riverpod.

## Cabeceras con ruta vieja

Cuatro archivos conservan en su comentario de cabecera la ruta de
administracion desde la que fueron movidos en sesiones anteriores:
competitor_repository, event_list_view, team_repository_impl y
team_repository. No afectan al grafo de imports porque son comentarios,
pero mienten sobre la ubicacion del archivo. Se corrigen al abrir el
frente de cada feature, no antes, para no mezclar naturalezas.

## Layout de notifiers de interfaz

La convencion de la casa coloca notifiers de estado de interfaz dentro
de data di. Eso provoca que data di importe presentacion, como ocurre
en auth con el notifier de gestion de roles y en competidores con el
filtro de equipo. La ubicacion correcta es presentacion providers. Se
unifica en un pase de layout posterior al cierre de administracion,
con grep de consumidores por cada notifier movido.

## Pase visual del header del panel

El header del panel se construye hoy con widgets crudos y lectura
forzada del usuario. La correccion de comportamiento y tipado se hace
en capa cuatro. La reconstruccion visual con el catalogo de marca se
hace en el pase de shared, junto con AeroEmptyState y
AeroModulePlaceholder, para no inventar firmas de catalogo sin leerlas.

## Delta al cierre de administracion, version 0.1.0

Resuelto en este ciclo y ya no deuda abierta:

- Reubicacion de hojas de competidor y equipos a sus features.
- Creacion de modelos de datos de administracion con DTO de actividad.
- Contrato de repositorio podado a dos metodos y definido.
- Proveedor de administracion con cliente global inyectado y Failure
  tipado en AsyncValue.
- View del panel con navegacion tipada, seccion desde la ruta, cierre de
  sesion esperado y usuario protegado.
- Casos de uso reubicados de auth a administracion.
- Provider y header muertos eliminados por codigo muerto.
- Catalogo tipografico completo y saltos finales en todo el arbol.
- Legibilidad de configuracion, gestion de roles y tarjeta de roles en
  ambos temas.
- Suite de pruebas de administracion con veintiun casos verdes.

Nueva deuda registrada con precondicion:

- Prueba del repositorio de administracion contra PocketBase.
  Precondicion: cliente http inyectable.
- Heuristica de dos segundos de la actividad. Precondicion: coleccion de
  auditoria.
- Veintiun avisos de los tres widgets de administracion en shared.
  Frente de shared.
- Vinetas del reglamento camufladas. Frente de catalogo.
- Catalogo de botones con altura y relleno. Frente de catalogo.
- Monograma frente a avatar de usuario. Frente de catalogo y tema.
- Selector de tema con persistencia e interruptor. El cableado ya existe
  en main; falta persistencia e interfaz. Frente de tema.

Decision de versionado adoptada: 0.MINOR.PATCH previo a 1.0, minor por
cierre de feature, 1.0.0 con esquema de backend congelado y las seis
features auditadas. Hito actual 0.1.0.

## Norma de EOL para registrantes generados

Se anadio .gitattributes con text eol=lf para los diez registrantes
de plugins generados por flutter en android, ios, linux, macos y
windows. La causa es que el generador escribe LF y core.autocrlf en
Windows introduce deriva de finales de linea, lo que marco el
registrante de macos como modificado sin cambio de contenido, probado
por un diff vacio salvo el aviso de conversion. La regla fija LF en el
arbol de trabajo y elimina la deriva futura. No renormaliza blobs ya
comiteados con CRLF: si un registrante ya almacenado se marca como
modificado por EOL, se renormaliza esa ruta puntual con la bandera de
renormalizar de git add, no el arbol entero.

## Deudas abiertas tras el endurecimiento de equipos

Acoplamiento del literal de rol. Las reglas del server comparan el rol
contra Admin con mayuscula inicial. Hay que confirmar que el valor del
enum de rol del app serializa exactamente esa cadena, si no, todo el
CRUD de administrador falla en silencio con 403. Verificacion pendiente.

Falta un tipo de fallo de autorizacion en core. Hoy el 403 se traduce a
ServerFailure con mensaje de permiso denegado, porque AuthFailure es de
login y reutilizarlo mentiria semanticamente. La distincion de UX la
carga el mensaje. Frente de core.

Adopcion transversal del escape de filtro. El utilitario de core lo
consume equipos; competidores y eventos interpolan igual y deben
adoptarlo en sus frentes.

Borrado logico como bool. El contrato de equipos conserva void; el cambio
a bool y el manejo del error en el notificador van al pase de
presentacion de equipos.

Equipos inactivos legibles. Las reglas abren la lectura a cualquier
autenticado, incluido el estado inactivo; el app filtra por estado en las
consultas. Aceptado, anotado.

Centralizacion de textos a medias. Los mensajes del app estan escritos a
mano por todas partes, incluidos los de validacion y error que viven en
dominio y datos, lo que acopla esas capas a la copia de presentacion y a
un solo idioma. La centralizacion iniciada no termino. Frente de
lenguaje con decision previa: dominio devuelve codigos o cadenas.

Guiones en la interfaz. Los rangos de edad del reglamento usan guion. Si
la norma de escribir sin guion aplica tambien a la copia del app, hay que
reformularlos en el frente de lenguaje; si solo aplica a documentos, se
deja como esta. Decision pendiente del autor.

Limitacion de copyWith en la entidad de equipo. La implementacion manual
de copyWith usa la convencion de campo nulable con operador de oracion a
la izquierda, asi que no puede desasignar faculty, coachId, coachName ni
las marcas de tiempo. El formulario de edicion no puede quitar el
entrenador via copyWith. Precondicion de solucion: migrar TeamEntity a Freezed,
que distingue no cambiar de poner nulo con parametros opcionales reales.
Hay un test canario en la suite de dominio que fija la limitacion; cuando
Freezed la resuelva, el test fallara y avisara de borrar este bloque y
actualizar el test.

## Cierre del acoplamiento del literal de rol

RESUELTO. Verificado que el enum de rol serializa Admin con mayuscula
inicial, identico al literal de las reglas de la coleccion Teams del
server, y que la conversion desde almacenamiento compara por igualdad
exacta sin normalizacion. El riesgo de 403 silencioso en el CRUD de
administrador queda descartado. El bloque de deuda anterior se marca
como cerrado.

## Fase obligatoria de planilla de equipo

Requisito funcional confirmado por el autor, no opcional. No se
implemento en su momento por apuro de demo, cuando se queria mostrar
la apariencia de la app sin la persistencia real. El selector de
planilla se retiro del formulario en el pase de presentacion porque
recogia un archivo que el esquema vivo no podia guardar, pero la
funcionalidad vuelve como fase propia, no como deuda suelta.

Precondiciones que la fase debe cubrir, en orden de capas. Backend,
anadir un campo de archivo a la coleccion Teams y su migracion, lo
que obliga a reconciliar el historial de migraciones de Teams que hoy
no cuadra con el esquema vivo. Datos, mapear el campo en el modelo con
lectura segura y escritura, y decidir si la entidad expone el
identificador de archivo o un objeto de archivo. Presentacion,
restaurar la subida real con validacion de extension y tamano y la
llamada multipart de PocketBase, en lugar del selector muerto que se
quito. Esta fase va despues de cerrar equipos, calificacion, eventos y
competidores, y no se mezcla con el pase de forma de equipos porque
toca backend y datos, naturalezas distintas.

## Deudas abiertas tras el pase de presentacion de equipos

Crudos de catalogo en la presentacion de equipos. Indicadores de
carga circulares, estados vacios improvisados, avatares crudos,
tarjetas con filas de lista, contenedores, superficies sensibles a
pulsacion, detectores de gesto y dialogos crudos viven en los
selectores, la lista y la seccion. Deben migrar al catalogo cuando
shared se audite. Prohibido crear estados vacios nuevos mientras
tanto. Deuda de shared.

Colores cableados con ternarios de brillo. La seccion, el formulario
y la lista de equipos eligen texto y superficie con ternarios de
brillo en vez del esquema de tema. Van al frente de tema con el resto
del shell.

Patron de estado de formulario manual frente a valor asincrono. El
notifier de formulario usa banderas planas de carga, error y exito,
mientras el de lista usa notificador asincrono. No es un fallo, es
inconsistencia de patron que el frente de disposicion deberia
unificar. Deuda de disposicion.

Conteo de equipos incluye inactivos. El conteo por universidad y
facultad cuenta todos los registros sin filtrar estado, mientras la
lista si excluye inactivos. Los contadores pueden divergir de la lista
visible. Deuda de analitica, verificar la semantica deseada.

Pruebas de widget de presentacion. No se hicieron en este ciclo porque
requieren el catalogo estable. Deuda de shared, se cubren al auditar
el catalogo.

## Desviacion del checklist de cierre en pruebas de repositorio

El checklist de la informacion tecnica exige pruebas de repositorio
con dobles. Las de equipos se difieren porque el repositorio recibe un
cliente concreto de PocketBase y no un transporte inyectable, asi que
doblar la red exige antes refactorizar el contrato de acceso.
Precondicion: cliente de transporte inyectable en el repositorio de
equipos. Las pruebas de notificador que si se hicieron cubren la
logica de presentacion a nivel de estado, no la traduccion de red.
No es un olvido, es un alcance diferido con causa escrita.

## Deuda de filtrado de asignaciones ocupadas en los selectores de equipo

Destapada por el pase visual del cierre de equipos. Ambos modales,
entrenador y competidores, deben excluir a quienes ya formen parte de
un equipo activo. No se implementa en el cierre porque es crecimiento
de alcance: exige fijar reglas de dominio que el autor no ha declarado
y ampliar contratos de repositorio a una consulta cruzada entre
funcionalidades.

Precondicion de dominio, fijar dos reglas antes de codificar. Uno, la
unicidad del competidor, es decir si un competidor puede pertenecer a
un solo equipo activo o a varios, por ejemplo un duo mixto y un solo.
Si puede estar en varios, filtrar los ocupados esconderia competidores
validos y seria un bug. Dos, la multiplicidad del entrenador, es decir
si un entrenador dirige un solo equipo o varios. Si dirige varios,
filtrar los coachIds ocupados esconderia entrenadores validos y
romperia la creacion. El autor debe declarar ambas reglas, no se
asumen.

Precondicion de datos, exponer la consulta de asignaciones ocupadas.
Hoy el modal de competidores consume el proveedor de seleccion que
lista competidores sin saber de equipos, y el de entrenador lista
usuarios con rol de entrenador sin saber de equipos. Para filtrar hace
falta que el contrato de repositorio de equipos exponga los
identificadores de competidor y de entrenador ya en uso en equipos
activos, o que el de competidores y el de autenticacion sepan la
asignacion actual. Eso es trabajo de dominio y datos, no de
presentacion, y no cabe en un cierre ya empujado.

Precondicion de presentacion, una vez fijadas las reglas y expuesta la
consulta, los dos modales filtran la lista que renderizan por los
identificadores ocupados, con el estado vacio del catalogo cuando no
queda nadie, no un empty state improvisado.

## Reglas de dominio de las asignaciones de equipo, cerradas

Entrenador por equipo. Cerrado con evidencia del esquema vivo: la
relacion del entrenador es individual a la coleccion de usuarios, o
sea un entrenador dirige un solo equipo. Filtrar los identificadores
de entrenador ya ocupados es correcto y no esconde entrenadores
validos.

Competidor por equipo. Cerrado por declaracion del autor: un
competidor pertenece a un solo equipo activo. Filtrar los ocupados es
correcto.

## Deuda ampliada: coherencia de modalidad del roster, no solo filtrar

ocupados. Destapada por el autor al revisar el filtrado. El problema
real no es quitar a quienes ya estan en un equipo, es que el roster
debe cuadrar con la modalidad del evento. Las modalidades admiten
individuales masculinos, individuales femeninos, duo mixto, trio y
quinteto, y cada una exige un numero y un reparto de sexos concreto:
un duo mixto pide dos competidores de sexos distintos, un quinteto
pide cinco. Si el selector solo filtrara ocupados, un usuario podria
armar un duo mixto con una sola persona o con dos del mismo sexo, y
los jueces verian un roster incoherente con la categoria que califican.

Hueco de dominio que lo bloquea. La entidad de equipo guarda una lista
plana de identificadores de competidor sin categoria ni modalidad, asi
que hoy no hay donde expresar la regla. Precondicion antes de tocar el
selector: decidir donde vive la modalidad, si la impone el evento, la
declara el equipo o la hereda de los competidores, y como se valida el
cupo y el reparto de sexos del roster contra esa modalidad. Eso es
trabajo de dominio, datos y presentacion a la vez, toca evento,
competidor y equipo, y no cabe en el cierre de equipos. Se registra
como frente propio de reglas de roster, no como linea suelta del
filtrado.

## Deuda de producto: frontend funcional de juez y visitante en panales

Revelada por el autor. Las pantallas de juez, que califican en vivo,
y de visitante, que ven resultados, son el frontend funcional real de
la app y estan tocadas muy superficialmente, no construidas. Esto
reencuadra el frente de calificacion: no es deuda de forma de una
feature existente, es funcionalidad no construida, y la vista de
visitante ni siquiera tiene frente abierto. Precondicion: auditar
calificacion y la vista de visitante como construccion, no como
limpieza, con el mismo orden de capas y el gate de pruebas.

Consecuencia para el reordenamiento de frentes de produccion. El autor
plantea posponerlo hasta cerrar la fase inicial, y se acepta, porque
subir permiso de red de Android, sincronizacion sin conexion y
seguridad por rol a la cima no tiene sentido si no hay juez que
consuma el permiso ni visitante que vea el resultado protegido. La
fase inicial incluye construir calificacion y la vista de visitante de
verdad, no solo sanear las features de gestion. El reordenamiento se
plantea cuando esas pantallas existan.

## Deuda de docs: README publico desalineado con el estado real

Destapada al revisar los documentos de referencia. El README del
repositorio, que es la pagina publica de GitHub, repite las mentiras
del informe viejo: declara administracion en revision y equipos
pendientes cuando ambos ya no lo estan, e impone anotaciones de
Riverpod y dobles con mocktail que el codigo contradice por decision
registrada en el informe unificado. Un README publico que miente es
peor que un doc interno que miente, porque lo lee cualquier interesado
de produccion. Precondicion: alinearlo con el informe unificado dentro
de la reclasificacion independiente del informe a produccion, que el
autor ya decidio como commit propio. No se toca el README aqui porque
es documentacion de producto con naturaleza propia y la reclasificacion
la aborda en bloque.

## Casos borde del frente de disponibilidad de asignaciones

Registrados antes de implementarlo. Uno, al editar un equipo hay que
eximir su propio roster de la consulta de ocupados, o el selector
esconderia al entrenador y a los competidores que ese equipo ya tiene
y el usuario no podria conservar su seleccion. Se resuelve con un
parametro de exclusion por identificador de equipo en la consulta, no
filtrando en el modal. Dos, los rosters de equipos inactivos deben
quedar libres, asi que la consulta de ocupados filtra por estado
activo; si no, un borrado logico secuestraria competidores para
siempre. Tres, la copia del estado vacio debe distinguir entre no hay
registrados y todos estan asignados, porque el texto actual dice que
se registre un entrenador primero y eso seria mentira cuando la causa
real es la ocupacion. Ese cambio de copia toca la deuda de
centralizacion de textos ya registrada.

## Correccion de vocabulario de dominio

El modulo se llama puntuacion, no calificacion. Segun la FIG los
jueces puntuan a los competidores, y ese es el termino del negocio.
Los identificadores en ingles del codigo ya son correctos. La copia
de interfaz tiene al menos una cadena con el termino equivocado, la
descripcion del rol de juez principal, que dice que valida
calificaciones. Se corrige en el frente de lenguaje junto con el
resto de la copia, y los bloques de deuda que hablaban de
calificacion se leen como puntuacion.

## Orden de frentes por direccion de dependencia

Decision del autor, aceptada. Puntuacion se construye al final, no
 despues de equipos, porque consume identidad de juez, roster,
categoria y evento; construir al consumidor antes que sus
dependencias obliga a reescribir su capa de consumo cada vez que algo
de abajo se mueve. Primero se cierran los frentes que pueden cambiar
contratos de otros modulos, con shared antes de eventos para que
eventos adopte el catalogo final una sola vez. El catalogo de shared
se deriva de un inventario de usos crudos en todas las features, no
de auditar cada feature a fondo. La vista de visitante consume la
salida de puntuacion y va despues de el.

## Cierre de equipos en 0.2.0 e inventario global medido

Equipos cerrada segun checklist de codigo. Reconciliacion de
inventario: la cabecera con ruta vieja del repositorio ya estaba
corregida como efecto del reescrito del endurecimiento, asi que solo
la del contrato se corrigio en el pase de forma. El bloque que hablaba
de dos cabeceras de equipos queda resuelto.

Inventario global en hallazgos del analizador al cierre: administracion
y equipos en cero. Autenticacion 44 de informacion. Competidores 86 de
informacion. Core 141 de informacion y una advertencia. Eventos 11
errores, 209 de informacion y dos advertencias. Puntuacion 51 errores,
182 de informacion y una advertencia. Shared 5 errores y 261 de
informacion. Total 67 errores, cuatro advertencias y 923 de
informacion.

Lectura: los errores de eventos estan solo en presentacion y son las
mismas clases corregidas en equipos. Los de puntuacion se concentran en
tres modelos de datos con lecturas implicitas de dinamico, que bajo
conversiones estrictas son error de analisis y ademas riesgo de fallo
en ejecucion si el backend entrega otro tipo. Los de shared estan en el
catalogo que consumen todas las features, asi que su arreglo tiene el
mayor apalancamiento por error corregido.

## Estado de puntuacion: en construccion, no codigo muerto

El modulo tiene codigo real: tres modelos de datos, repositorio,
notifier, vista principal y dos widgets en shared. El inventario mide
51 errores, 182 de informacion y una advertencia. No es un modulo
vacio, es un modulo a medio construir de la epoca sin control de
versiones. Por eso la regla de eliminar codigo muerto NO se le aplica:
su codigo se reaudita y se reescribe en su frente, no se borra.

Decision de orden confirmada por el autor y aceptada: sus errores no
se arreglan ahora. Razones. Uno, no hay despliegue, asi que no hay
riesgo vivo de caida. Dos, el modulo se va a construir de verdad, asi
que sanear sus modelos ahora es retrabajo probable sobre un contrato
que puede cambiar. Tres, el saneamiento de lecturas es mecanico y se
hace mejor con el esquema real delante, igual que se hizo con equipos
contra el esquema vivo y no contra las migraciones viejas.

## Bloqueo de lanzamiento: rutas hacia pantalla sin construir

El router importa la vista principal de puntuacion y la construye en
tres constructores de ruta. Eso la hace alcanzable para el compilador
y direccionable por URL en web, aunque ningun menu lleve a ella.
Alcanzabilidad de compilacion, de navegacion y de direccion directa
son tres cosas distintas y las tres son verdad a la vez.

Precondicion de lanzamiento: antes de cualquier despliegue, o la
pantalla esta construida y probada, o las rutas se retiran o se
protegen por rol. No se despliega una ruta que renderiza una pantalla
a medio hacer cuyo modelo de datos falla con datos reales.

Verificacion pendiente que puede cambiar la prioridad: si el
redireccionamiento del router manda al rol de juez a una ruta de
puntuacion al iniciar sesion, entonces no hace falta escribir la URL,
es el camino normal, y un juez que entre hoy cae en la pantalla a
medias. Hasta leer el router no se afirma ni se descarta.

## Hallazgos del enrutador, medidos sobre el archivo real

Uno, defecto de inicio de sesion de tres roles de juez. El mapa de
ruta por rol manda al juez de arte a /judge/artistry, al de dificultad
a /judge/difficulty y al de ejecucion a /judge/execution, y esas tres
rutas construyen la vista principal de puntuacion. El redireccionamiento
posterior al login devuelve esa ruta cuando el usuario viene del login,
asi que no hace falta escribir la URL: es el camino garantizado. La
premisa de que la pantalla era practicamente inalcanzable queda
falsada con evidencia.

Dos, asimetria que confirma el diagnostico. El juez principal ya tiene
una vista marcadora propia, mientras los otros tres jueces reciben la
vista real a medio construir. Alguien sabia que puntuacion no estaba
lista y protegio a uno de cuatro.

Tres, mentira de estado al espectador. El mapa de rol manda al
espectador a /pending-approval, que es la pantalla de cuenta en espera
de aprobacion. Un espectador activo y aprobado ve que su cuenta esta
pendiente, lo cual es falso. No existe vista de visitante ni de
resultados, asi que el rol no tiene destino propio.

Cuatro, marcadores crudos en el propio enrutador. Las rutas de
entrenador y organizador construyen un texto centrado sin Scaffold ni
catalogo, y el constructor de error usa boton crudo y color cableado.

Cinco, recreacion del enrutador. El proveedor observa el estado de
autenticacion y construye un enrutador nuevo en cada cambio, lo que
reinicia la pila de navegacion. El patron correcto es un escucha de
refresco, no recrear la instancia.

Seis, diagnostico de rutas activo siempre. La bandera de registro de
diagnostico esta en verdadero sin condicion de compilacion, asi que
tambien registra en lanzamiento.

Prioridad: el hallazgo uno es defecto de la compilacion actual, no
bloqueo de lanzamiento, porque se alcanza por uso normal. Se corrige
enrutando a los tres jueces a un marcador, igual que ya esta el
principal, y se mantienen diferidos los 51 errores del modulo. Los
hallazgos tres a seis se registran como deuda de core y de producto.

## Hallazgo uno del enrutador: RESUELTO

Los cuatro roles de juez aterrizan ahora en el marcador generalizado,
con el titulo tomado de la etiqueta del catalogo de identidad. Ningun
juez alcanza la vista principal de puntuacion por inicio de sesion.
Los 51 errores del modulo siguen diferidos y el conteo del analizador
no baja, porque el analisis cubre archivos aunque no sean alcanzables.

Deuda menor derivada: el nombre de la clase del marcador conserva la
palabra principal aunque sirve a los cuatro roles. No se renombra
porque la vista esta destinada a ser absorbida por el marcador de
modulo del catalogo al auditar shared, y ese bloque ya lo registra.

## Frente de producto: gestion de usuarios como pantalla propia

Decision del autor, aceptada con evidencia visual. La gestion de roles
y usuarios se monta hoy desplegada dentro de la seccion de
configuracion. En telefono eso entierra los ajustes reales bajo N
tarjetas de usuario, y cada tarjeta crece al mostrar el estado de la
cuenta. El patron correcto ya existe en la propia app para colecciones:
pantalla con encabezado, chips de filtro, accion principal y lista. La
gestion de usuarios es una coleccion, no un ajuste.

Alcance acordado. Uno, seccion propia de administracion con entrada en
el menu lateral, al mismo nivel que equipos y eventos, no colgada de
configuracion. Dos, la seccion de configuracion queda solo con sus filas
de preferencias y el cierre de sesion, como lista de destinos que se
abren al pulsar. Tres, filtros por estado de cuenta y por rol, ademas de
la barra de busqueda actual, que se conserva para busquedas especificas.
Cuatro, el filtro por estado es el que hace descubrible la aprobacion,
que hoy exige recorrer la lista entera.

Decision de capa que abarata el frente. Los filtros se aplican en
cliente sobre la lista ya cargada, porque el repositorio de usuarios
usa lista completa y trae todos los registros. Por tanto el frente es
solo de presentacion mas el catalogo de secciones, sin tocar contrato
de repositorio ni backend. Si el volumen de usuarios crece hasta hacer
inviable traerlos todos, entonces se pasa el filtrado al servidor y eso
ya es deuda de escalabilidad registrada aparte.

Precondiciones y consecuencias verificadas. El catalogo de secciones de
administracion gana un valor, lo que rompe a proposito la prueba que
afirma que tiene seis; hay que actualizar el conteo a siete y anadir la
etiqueta nueva al mapa de etiquetas. El enrutador gana una subruta, el
menu lateral gana una entrada y el conmutador de seccion del panel gana
un caso. La seccion de configuracion pierde el montaje de la gestion y
el divisor que la separaba.

Orden acordado. Primero el cableado de aprobacion, que son dos archivos
y desbloquea la entrada de todo usuario que no sea administrador, y
cuyo codigo vive en la tarjeta y el notifier, asi que sobrevive intacto
al traslado. Despues este frente. No se mezclan en un commit porque uno
es defecto funcional y el otro es reestructuracion de arquitectura de
informacion.

Nota de naming. El widget actual se llama gestion de roles, pero pasa a
gestionar usuarios, roles y estados. Su nombre queda corto y se evalua
renombrarlo en este frente, no antes.

## Errata de historia: registro mezclado en un commit de arreglo

El commit 8cb9270 se publico con tres archivos cuando su mensaje declara
dos. Ademas del notificador y la vista de cuenta pendiente, arrastro este
documento con el registro del frente de gestion de usuarios como pantalla
propia, que estaba preparado en el indice desde el turno anterior y no
tenia commit propio.

Causa raiz. El lead entrego un bloque con preparacion del documento sin
su commit en el mismo bloque, dejando residuo preparado en el indice. Y la
guardia del commit siguiente describia el residuo como sin preparar,
cuando el riesgo real era que ya estuviera preparado. Es la segunda vez
del mismo patron: la primera fue el lote de documentaciones de equipos,
que se aplico sin commit y luego inflo la guardia de cinco a diez rutas.

Decision. No se reescribe la historia. El commit ya esta publicado y la
regla de no reescribir commits publicados es de seguridad, mas fuerte que
la de atomicidad, que es de higiene. El codigo del commit es correcto y
esta verificado, asi que revertirlo para rehacerlo en dos generaria ruido
sobre codigo bueno. Se acepta la impureza y se anota aqui.

Contramedida mecanica adoptada. Los commits pasan a limitarse por rutas
en la propia orden de commit, con separador de rutas y la lista explicita
despues. Esa forma commitea solo el contenido de las rutas nombradas e
ignora lo preparado en el indice para cualquier otra ruta, asi que el
residuo ya no puede colarse. La guardia de estado se mantiene como
verificacion, no como unica defensa. Salvedad: esa forma toma el contenido
del arbol de trabajo de las rutas nombradas, asi que no se usa con
preparacion parcial de un mismo archivo.

Segunda contramedida de proceso. El lead no entrega preparacion de
archivos sin su commit en el mismo bloque. Si un documento se prepara para
un commit futuro, se entrega el bloque completo o no se prepara.

## Nota de color semantico del estado de cuenta

En la tarjeta de usuario el estado activo se pinta con el color primario
del esquema y el pendiente con el terciario, que en este tema resulta
verdoso. El resultado es que pendiente parece exito y activo parece
neutro, semantica invertida por accidente del esquema. Se corrige en el
frente de tema con roles semanticos de exito y advertencia, no con
colores cableados.

## Regla operativa de recarga tras cambiar codigo

Tres defectos falsos se reportaron por compilar viejo: el boton de
verificar estado, las rutas de jurado y el listado de usuarios. El costo
fueron turnos de diagnostico sobre codigo correcto. La regla queda
escrita para no repetirlo.

Recarga en caliente. Inyecta codigo nuevo en la maquina virtual y
conserva el estado. No vuelve a ejecutar el punto de entrada ni los
inicializadores de nivel superior, y no recrea instancias ya cacheadas.
Sirve para cambios dentro del cuerpo de construccion de un widget o de
un metodo que se vuelve a invocar. No sirve para estructura.

Reinicio en caliente. Reinicia el aislamiento de Dart, vuelve a ejecutar
el punto de entrada y reconstruye todo el estado desde cero. Pierde el
estado, lo cual es deseable cuando el estado viejo es el problema. No
recompila codigo nativo ni relee configuracion de plataforma.

Parada completa y relanzamiento. Recompila Dart y nativo, relee el
manifiesto, el registro de plugins, los recursos declarados y los valores
de definicion de compilacion. Es el unico que sirve cuando cambia el
manifiesto de dependencias, un permiso de plataforma o un valor de
compilacion.

Trampas verificadas de este proyecto. El proveedor del enrutador cachea
una instancia con su lista de rutas, asi que cambiar rutas exige
reinicio en caliente como minimo. El notificador de autenticacion guarda
una marca de sesion restaurada que sobrevive a la recarga, asi que la
restauracion no se vuelve a ejecutar. El notificador de gestion de
usuarios dispara la carga una sola vez al construirse, asi que una
recarga no refresca la lista y parece que faltan registros.

Regla adoptada. Cambio de rutas, de proveedores, de clases selladas o de
enumeraciones exige reinicio en caliente antes de juzgar el resultado.
Cambio de manifiesto, de recursos, de definiciones de compilacion o de
codigo nativo exige parada completa. Y ninguna prueba viva se reporta
como fallo sin declarar antes que modo de recarga se uso.

## Regla de generacion: no correr el generador sin necesidad

Evidencia: las ultimas corridas del generador en cada puerta de calidad
reportaron cero salidas escritas, o sea no habia nada que regenerar. Se
pagaron entre cuarenta y cien segundos por corrida mas un demonio de
construccion residente que retiene memoria, en un equipo de ocho gigas.

Regla. El generador solo se corre cuando el commit toca fuentes con
anotaciones de generacion, clases con partes generadas, o el manifiesto.
Commits de documentacion, de presentacion sin anotaciones, de logica pura
o de pruebas no lo necesitan. La puerta de calidad de esos commits es
analisis mas pruebas, sin generador.

Contexto. El demonio de Flutter del editor se cayo durante este frente.
Es tooling, no la app ni el backend ni el repositorio. La hipotesis
principal es presion de memoria por procesos de Dart apilados, y se
confirma midiendo procesos residentes y memoria libre, no afirmando.

## Cierre del flujo de aprobacion de cuentas

Cerrado con evidencia en las dos ramas. Rama de exito: aprobar desde el
panel deja la tarjeta en activo y retira el boton; el usuario pendiente
pulsa verificar estado, el mensaje confirma la aprobacion y el
enrutador lo lleva al marcador de su jurado. Rama de fallo: con el
backend detenido a proposito por el autor, aprobar muestra el aviso de
fallo en lugar de silencio.

Con esto ningun usuario que no sea administrador queda encerrado por
falta de aprobacion, que era el defecto mas bloqueante del producto.

Queda abierto y registrado, no cerrado por este frente. El destino del
espectador en el enrutador, que lo manda a la pantalla de espera aunque
su cuenta este aprobada. La etiqueta de estado en ingles que ve el
usuario en la pantalla de espera. La copia que promete notificaciones
que no existen. El contraste y la posicion del aviso, que se pierde
sobre la barra de navegacion. La accion de refrescar el listado de
usuarios, que hoy no existe y hace que un cambio externo no se vea. Los
siete avisos de forma de la seccion de gestion, que absorbe el frente de
rediseno.

## Presion de memoria medida en el equipo de desarrollo

Medicion: memoria visible total 7.2 gigas, libre 0.7 gigas, cerca del
noventa por ciento en uso. La caida del demonio de Flutter del editor es
coherente con ese margen. El demonio no reincidio y el servidor de
analisis y el demonio de tooling quedaron en verde.

Matiz honesto sobre la hipotesis. Se esperaban los procesos de Dart como
consumidores principales por apilamiento de puertas de calidad, pero su
conjunto residente medido fue de decenas de megas y todos arrancaron en
el mismo minuto, o sea son la flota del editor y no acumulacion. Eso no
los exonera: Windows recorta el conjunto residente de los procesos
inactivos y los pagina, asi que residente no mide comprometido. La
medicion siguiente mira bytes privados y los mayores consumidores del
sistema, para no nombrar culpable sin dato.

Regla operativa derivada. No apilar la aplicacion en ejecucion con la
puerta de calidad completa, porque cada una anade maquinas virtuales
sobre un sistema ya al noventa por ciento. La omision del generador
cuando no hay fuentes anotadas baja ese pico. Y cerrar las pestanas del
navegador que no se usan, en especial el panel del backend cuando no se
esta consultando.

## Cierre de la hipotesis de memoria con bytes privados medidos

Medicion de compromiso. Los cinco procesos de Dart suman unos
seiscientos megas de bytes privados, con uno solo en quinientos
veintiseis, que es el servidor de analisis. Su residente estaba recortado
a setenta y cuatro megas, lo que confirma que Windows pagina los procesos
inactivos y que el residente no sirve para medir consumo.

Correccion de la prediccion del lead. Se esperaban gigas en Dart por
apilamiento de puertas de calidad. No fue asi: seiscientos megas es
consumo real pero no dominante, y los cinco procesos arrancaron juntos,
o sea son la flota del editor y no acumulacion.

Hallazgo decisivo. El mayor consumidor residente del sistema no es una
aplicacion: es la compresion de memoria de Windows, con mil setecientos
treinta y dos megas. Ese almacen es sintoma de presion severa, no causa:
Windows comprime paginas en RAM en lugar de mandarlas todas al disco, y
ahi caben varios gigas de datos comprimidos.

Reparto real. El editor aporta tres procesos con unos seiscientos megas
residentes entre ellos. El navegador aporta cuatro procesos en la lista
de los doce mayores, con unos quinientos megas. Mas el antivirus, el
explorador y el sistema. No hay un unico culpable: la suma del editor, el
navegador, Dart y Windows sobre siete gigas y dos es la causa.

Acciones de alivio, de mayor a menor efecto. Uno, ejecutar la app en un
dispositivo Android fisico, que la saca del equipo por completo y libera
la flota del navegador, ademas de dar experiencia movil real.
Precondicion barata de verificar: el manifiesto de depuracion de la
plantilla de Flutter ya suele declarar el permiso de red, asi que la
deuda registrada podria estar exagerada en su parte de dispositivo
fisico; falta comprobar el texto claro para HTTP en red local. Dos,
cerrar pestanas del navegador que no se consultan, en especial el panel
del backend. Tres, no apilar app en ejecucion con puerta de calidad
completa, ya registrado.

Alternativa con contrapartida. Ejecutar en escritorio Windows evita el
navegador, pero se pierde la emulacion de dispositivo y la verificacion
de ancho movil, que es justo lo que se usa para el pase visual. No se
adopta sin decidir esa contrapartida.

## Correccion de la deuda de Android con el manifiesto leido

Medicion. El manifiesto de depuracion y el de perfil SI declaran el
permiso de red, cada uno en su linea seis, como trae la plantilla de
Flutter. El manifiesto principal no lo declara. Y no hay declaracion de
texto claro en ninguno de los tres.

Correccion. La deuda registrada decia que la falta de permiso de red
bloquea release y dispositivo fisico. Es mitad falsa. En depuracion el
permiso existe, asi que un telefono fisico ya puede abrir sockets. Lo
que falta para desarrollo en dispositivo es el texto claro, porque
Android bloquea HTTP sin cifrar desde la version nueve y el backend de
desarrollo sirve HTTP en red local.

Alcance real que queda. Uno, desarrollo en telefono fisico: anadir texto
claro solo al manifiesto de depuracion, con lo que release sigue cerrado
por defecto y no se abre superficie de produccion. Dos, lanzamiento:
declarar el permiso de red en el manifiesto principal, porque sin el la
compilacion de release no tiene red en absoluto. Son dos cambios de una
linea cada uno, en archivos distintos y con naturalezas distintas, asi
que no se mezclan.

Nota de seguridad. El texto claro no se declara en el manifiesto
principal ni de forma global. Abrir HTTP sin cifrar en produccion seria
cambio de postura de seguridad, no ajuste de desarrollo, y exigia antes
decidir si el backend de produccion sirve HTTPS.

## Correccion mayor: la guia de catalogo describe widgets inexistentes

Inventario real medido por arbol. Catalogo Aero: doce archivos, alerta
de dialogo, avatar, fondo, insignia, boton, tarjeta, formulario, entrada
de texto, selector, esqueleto de carga, interruptor y area de texto.
Administracion: cuatro, accion rapida, tarjeta de metricas, tarjeta de
asignacion de rol y tarjeta de seccion. Puntuacion: dos, tarjeta y hoja
de formulario. Total dieciocho.

La guia de uso describe unos cincuenta y tres. Es un catalogo
aspiracional heredado de la estructura anterior a la migracion, no un
inventario del arbol actual. Prueba adicional: el grupo de toggles que
el autor recupero importa una ruta relativa de la estructura plana, usa
la fuente directa en vez de los roles del tema, no tiene documentacion y
cablea colores, asi que no es portable tal cual.

Correccion del lead. Varias deudas registradas por el lead apuntan a
widgets como si existieran: indicador de progreso, aviso temporal, grupo
de radios, separador y grupo de toggles. Ninguno existe. Esas deudas se
releen como crear la pieza, no como adoptarla. La causa es citar la guia
sin contrastar el arbol, el mismo vicio de suponer en vez de leer.

Catalogo que si hace falta crear, seis, con uso crudo probado. Estado
vacio, para listas sin datos y busquedas sin resultado. Barra de filtros
de seleccion unica, para usuarios y eventos. Aviso temporal con su tema,
por el defecto de contraste probado. Marcador de modulo, para los
destinos crudos de entrenador y organizador y el marcador de jurado.
Indicador de progreso, para los indicadores circulares crudos. Hoja
modal, porque el encabezado con degradado y el boton de cierre estan
duplicados en tres hojas.

Catalogo que ya existe y falta adoptar, cuatro. Insignia para los chips
de rol y estado hechos a mano. Dialogo de alerta para el borrado de
equipos. Avatar para los avatares crudos. Tarjeta para los contenedores
crudos.

Diferidos hasta que su superficie exista, tres. Tabla y paginacion para
resultados de visitante. Deslizador para captura de puntuacion.

Rechazados para esta app, unos treinta. Barra de menus, migas de pan,
menu contextual, tarjeta al pasar el raton, popover, redimensionable,
carrusel, area de scroll con estilo, comando con atajo y similares, por
ser de escritorio o de nicho sin superficie actual. Crearlos seria
sobreingenieria.

Accion pendiente. Reescribir la guia de uso para que refleje el
inventario real y la lista de lo que falta, con su justificacion. Mientras
no se reescriba, la guia no es fuente de verdad del catalogo y toda
decision de widget se contrasta con el arbol.

## Salvedad de la forma de commit limitada por rutas

La contramedida adoptada tras la errata del commit mezclado era
commitear con separador de rutas y la lista explicita, para que el
residuo del indice no pudiera colarse. Esa forma tiene un limite que el
lead no verifico antes de adoptarla: solo acepta rutas que git ya
conoce. Un archivo nuevo, sin rastrear, produce el error de que la ruta
no coincide con ningun archivo conocido, y el commit no se crea.

Prueba. Las dos piezas nuevas de catalogo y sus dos pruebas quedaron sin
commitear con ese error, mientras el analisis y las pruebas ya estaban en
verde. El arbol quedo con cuatro archivos sin rastrear y nada roto.

Regla refinada. Para archivos nuevos hay que prepararlos con add, lo que
los hace conocidos, y despues commitear con la forma limitada por rutas.
Las dos protecciones se componen: el add hace conocida la ruta nueva y el
limite por rutas sigue ignorando cualquier otro residuo preparado. Para
archivos ya rastreados el add es innecesario y la forma limitada basta.

Correccion de metodo del lead. Adoptar una contramedida sin probar su
caso de archivo nuevo es el mismo vicio de afirmar sin verificar que esta
bitacora viene registrando. Toda contramedida se prueba en los dos casos,
archivo modificado y archivo nuevo, antes de declararla estandar.

## Cierre de codigo del frente de gestion de usuarios y hallazgos del catalogo

Publicado con diez rutas, mas el refactor y la documentacion de la
entidad de usuario, la adopcion de los predicados de estado en la
tarjeta, y el arreglo de render del catalogo. Verificado despues de cada
commit: perimetro en vacio, sesenta y siete errores de linea base y
sesenta y cinco pruebas verdes.

Pase visual del frente PENDIENTE. Toca superficie, asi que el checklist
impide declararlo cerrado del todo sin el pase en claro y oscuro.

Correcciones de metodo del lead en este frente, tres. Uno, el filtro y la
etiqueta de estado se disenaron con dos estados tomados de una captura
del backend, cuando el contrato de dominio declara tres; la muestra no es
el contrato. Dos, el grep de los predicados uso coincidencia de subcadena
y caso una variable local del enrutador, lo que habria hecho creer que
habia consumidores. Tres, se cito la guia de catalogo como regla cuando
describe piezas que no existen en el arbol.

Decision sobre los predicados de estado. Se adoptan en la tarjeta en
lugar de eliminarse, porque expresan la semantica del dominio y retiran
de presentacion los literales duplicados. Deuda de raiz: el estado es una
cadena suelta en entidad, modelo, enrutador, filtro y tarjeta; el arreglo
es un enumerado con conversion desde almacenamiento, igual que el
catalogo de identidad, y toca unas siete rutas del frente de
autenticacion.

Enmienda del checklist por evidencia. El analizador no detecta desbordes
de render: dos Row del catalogo desbordaban y sus avisos eran invisibles
para el. Se adopta que toda pieza de catalogo nueva o tocada viaje con
prueba de render a ancho estrecho, ademas de su prueba de logica. La
desviacion de diferir pruebas de widget queda costeada con este episodio.

Causa real de la inconsistencia de botones, pendiente de decision. El
variante primario usa los tokens monocromos heredados, negro sobre claro
y blanco sobre oscuro, mientras la marca es el degradado fucsia. Solo los
sitios que pasan degradado explicito salen con marca, y de ahi la
apariencia aleatoria. Recomendacion del lead: que el primario use el
degradado de la casa por defecto, con el parametro explicito pudiendo
sobrescribirlo, lo que unifica todos los primarios sin tocar sitios de
llamada. Requiere aprobacion del autor y pase visual, y va en commit
aparte.

Maquinaria muerta del envoltorio de campo, probada. La notificacion
personalizada tiene tres ocurrencias, todas en su propio archivo, y cero
disparadores. La clave global de tipo estado de campo esta colgada de un
subarbol con clave, que no tiene estado, asi que su estado actual es nulo
siempre. Conclusión: la deteccion interna de errores y el aviso de foco
estan inertes, y los parametros de error y de foco son una API que
miente. El impacto visible es limitado porque el campo de texto muestra
sus propios errores. Decision preferida: eliminar la maquinaria en lugar
de repararla, porque repararla duplica lo que el campo ya hace, y de paso
retira el aviso de tipo crudo. Precondicion: grafo de consumidores, para
conservar los parametros que alguien si use.

Deuda abierta del frente de usuarios. Uno, refresco automatico al entrar
a la seccion, porque el proveedor sobrevive la navegacion. Frente de
disposicion. Dos, naming del widget y del proveedor, que dicen roles pero
gestionan usuarios, roles y estados. Tres, crudos conservados donde ya
existian, encabezado, busqueda y caja de error. Frente de shared.

Nota sobre documentos de referencia. Las copias subidas del informe y del
README son instantaneas previas al cierre de equipos, declaran
administracion en revision y equipos pendientes, e imponen anotaciones y
dobles con mocktail que el codigo contradice por decision escrita. La
fuente de verdad es el repo, no las copias. Su alineacion sigue siendo el
gesto independiente ya acordado.

## Regla de bloques autocontenidos en la terminal

Fallo de proceso del lead. Un bloque de commit uso la variable de
codificacion declarada en un bloque anterior, sin declararla de nuevo. En
una sesion nueva la variable era nula y la escritura del archivo de
mensaje fallo con error de argumento nulo, asi que el commit no se creo.

Regla adoptada. Todo bloque que escriba un archivo declara su propia
codificacion, su propia ruta y su propio mensaje. Ningun bloque depende
de variables de un bloque anterior, porque el autor puede ejecutarlos en
sesiones distintas o despues de reiniciar la terminal. Es la misma
familia que la regla de no entregar preparacion sin commit: cada bloque
se basta a si mismo.

## Cierre del arreglo del dialogo de alerta

Verificado en ambos modos con capturas. En oscuro el fondo toma la
superficie del esquema y el titulo, el contenido y Cancelar se leen. En
claro igual. Los dos sintomas, titulo invisible siempre y Cancelar
invisible en oscuro, desaparecieron con un solo cambio de roles
ambientales.

Linea base medida del archivo, nueve avisos previos. Cinco referencias de
comentario a piezas que no existen en el arbol, tres lineas largas y una
documentacion faltante del constructor. No se anadio ninguno.

Hallazgo derivado. Las cinco referencias rotas apuntan a dialogo, hoja,
aviso temporal, banner de alerta y menu contextual, todos descritos en la
guia de catalogo pero inexistentes. La ficcion de la guia se propago a los
comentarios de documentacion del codigo, y el analizador la marca como
referencia no visible. Se corrigen en el pase de documentacion del frente
de shared, junto con la reescritura de la guia.

## Requisito de producto: rechazo de solicitudes y acciones masivas

Requisito del autor, con motivo. Cualquiera que instale la app puede dejar
una solicitud de acceso sin tener relacion con la federacion, asi que el
administrador necesita limpiar la cola de pendientes. Y en un evento
aprobar uno por uno es lento, asi que hacen falta acciones masivas.

Decision de semantica, respondida al autor. Rechazar NO borra el
registro. El borrado fisico romperia la integridad referencial, porque el
entrenador de un equipo es una relacion a la coleccion de usuarios, y
borrarlo dejaria la relacion huerfana y el equipo sin entrenador visible.
Tambien perderia el rastro de que esa persona pidio acceso y se le nego,
y permitiria que se registre otra vez de inmediato. Rechazar pasa el
estado a inactivo, igual que el borrado logico de equipos, asi que la
cola se limpia, el acceso queda bloqueado y la decision es reversible.

Limitacion conocida. Inactivo no distingue solicitud rechazada de
miembro desactivado. Si la federacion necesita ese detalle de auditoria,
hace falta un estado propio de rechazado y un campo de motivo, lo que
toca esquema del backend y se registra como frente propio, no como
parche.

Diseno de las acciones masivas, pendiente de aprobacion. Uno, el alcance
es el conjunto visible tras los filtros activos, nunca toda la
coleccion; aprobar todos sin filtro aprobara tambien a los inactivos y
seria irreversible en segundos. Dos, confirmacion obligatoria con el
numero exacto de cuentas afectadas, destructiva para rechazar. Tres, se
salta a quien ya esta en el estado destino, para no escribir de balde.
Cuatro, ante fallo se continua con el resto y se informa el conteo real
de exitos y fallos, porque parar el lote por un registro malo es peor el
dia del evento. Cinco, sin cambio de contrato: el notificador itera el
metodo unitario que ya existe, y el lote del servidor queda como mejora
de escalabilidad registrada.

## Cierre del frente de gestion de usuarios, con pase visual verificado

Cerrado de punta a punta. Catalogo extendido con estado vacio y barra de
filtros controlada. Seccion propia de usuarios con encabezado, contador,
busqueda, dos filtros, refrescar y estado vacio. Configuracion reducida a
preferencias. Tarjeta con rol, estado y transiciones. Lote de aprobacion y
rechazo, y reactivacion, sobre el filtro que le da sentido.

Pase visual verificado en ambos modos con capturas. Con filtro todos no
hay botones de lote y queda un solo hueco. Con pendientes aparecen aprobar
y rechazar con el mismo conteo. Con inactivos aparece reactivar. Las
acciones de la tarjeta van apiladas con aprobar arriba. El estado
pendiente ya no se parte a mitad de palabra. Y el titulo de la
confirmacion se lee completo con su numero, en dos lineas si hace falta.

Balance del frente. Pruebas de cincuenta a sesenta y nueve. Errores de
sesenta y siete a sesenta y seis, primera bajada de la linea base en toda
la conversacion. Catalogo con dos piezas nuevas y cuatro adoptadas.

## Deuda diferida por decision del autor, dos

Uno, prueba de widget del guard de alcance. Hoy la restriccion del lote al
filtro vive en la vista y solo la cubre el pase visual, que ya la verifico
con captura. El autor decide diferirla porque implementarla ahora seria
pulir de mas. Archivo destino: suite nueva de la seccion en
test/features/auth/presentation/views/sections/, usando el doble que ya
existe en test/features/auth/support/fake_user_repository.dart. Casos
minimos: con filtro todos no existen los botones de lote, con pendientes
existen los dos, con inactivos existe reactivar. Razon para no olvidarla:
el riesgo que cubre es dejar a la federacion entera sin acceso en un clic,
y un guard de riesgo catastrofico no deberia depender solo de ojos.

Dos, anchura del dialogo de confirmacion. El titulo con un digito de
conteo salta a dos lineas. Se podria ensanchar un poco el dialogo para que
los conteos de dos a nueve quepan en una linea. Es pulido visual, no
defecto: el numero se lee completo, que era el requisito de seguridad.
Registrado como pulido, no como bloqueo.

## Correcciones de metodo recurrentes del lead en este frente

Tres, todas del mismo tipo: entregar sin verificar. Uno, tipos explicitos
en variables locales con inicializador, que este proyecto prohibe, y que
el autor o su editor corrigieron varias veces. Regla: var o final sin tipo
cuando hay inicializador, tipo explicito solo sin el. Dos, alcance
semantico incompleto: la regla de conjunto visible protegia contra operar
toda la coleccion pero no contra operar el conjunto equivocado, y el autor
lo detecto preguntando. Regla: el alcance de una accion masiva se valida
contra la semantica de la accion, no solo contra su tamano. Tres, entregas
sin ancla: una linea suelta para borrar, que aparece en varios archivos
donde es legitima. Regla: toda edicion se entrega con bloque unico
alrededor, o con sustitucion acotada al archivo y contada.

## Prioridad del interruptor de tema, pedida por el autor

El autor cambia el tema del sistema operativo a mano en cada pase
visual, porque la app lo sigue y no hay interruptor propio. Eso encarece
cada puerta de calidad con superficie, y el frente de shared necesita
muchas. El registro ya decia que el cableado existe en el punto de
entrada y que faltan persistencia e interfaz.

Recomendacion del lead: hacerlo antes de la guia y del frente de shared,
porque es una herramienta que abarata todo lo que viene despues, no un
pulido. Precondicion de lectura: punto de entrada, archivo de tema y
proveedor de preferencias, para no duplicar el cableado existente.
Destino de la interfaz: la fila de preferencias de configuracion, que
hoy es un marcador y con esto gana su primer destino real.

## Destinos de rol pendientes en el enrutador, ampliados por el autor

El bloque del espectador queda ampliado. No es solo el espectador: los
destinos de entrenador y organizador tambien son texto centrado crudo
sin Scaffold ni catalogo. El autor pide cubrirlos en el mismo frente de
destinos, con una salvedad explicita: el de organizador puede esperar
mucho mas porque su funcionalidad no esta planteada aun.

Alcance del frente cuando se abra. Espectador, con marcador honesto
mientras no exista vista de resultados. Entrenador, con marcador o con
su vista si para entonces existe. Organizador, marcador minimo, y su
funcionalidad queda como frente propio sin fecha. Los tres consumen el
marcador de modulo del catalogo, asi que el frente depende de que esa
pieza exista.

## Cuarta correccion de metodo del lead, mismo vicio que la primera

El defecto de entregar un import que el archivo no nombra se repitio por
cuarta vez, y por tercera en dos turnos. Primero fue fallos en el
notificador de lote, donde el escritor devolvia booleano y el tipo
Failure no intervenia. Ahora fue preferencias en el notificador de tema,
donde el tipo lo aporta la inferencia del proveedor y tampoco interviene.
El analizador lo marca como import sin uso y tiene razon.

Causa raiz, comun a las cuatro: razonar el import desde "este tipo
participa en la operacion" en vez de desde "este archivo escribe el
nombre del tipo". La inferencia resuelve tipos que el archivo nunca
nombra, y ahi el import es basura.

Contramedida reforzada: solo se importa lo que el archivo nombra
explcitamente en una anotacion, un cast, una declaracion o un literal de
tipo. Si el tipo llega por inferencia de un proveedor o de un metodo, no
se importa. Verificacion mecanica antes de entregar: correr el analizador
sobre el perimetro y confirmar que no hay import sin uso nuevo.

Diferencia legitiva que fija la regla: en el punto de entrada el import de
preferencias SI es correcto, porque ahi se escribe el nombre del tipo en
una llamada estatica. La misma dependencia, dos archivos, un import
basura y uno legitimo, y la diferencia es solo si el nombre aparece.

## Quinta correccion de metodo del lead, pase visual como verificacion posterior

Evidencia. Cuatro commits de correccion destapados por pases visuales
ejecutados DESPUES de commitear: el desborde de render del catalogo, el
titulo y el boton invisibles del dialogo, el alcance semantico del lote
que podia desactivar miembros activos, y la fila de tema descolgada. Un
quinto hallazgo, el contraste del estado pendiente en claro, se aplazo a
los tokens semanticos. El autor propone, con razon, que el pase visual sea
un gate previo al commit, como el arquitecto que revisa antes de mezclar a
master.

Causa raiz, misma que las cuatro anteriores: actuar sobre suposicion en
vez de sobre evidencia leida, aplicada a la superficie. El lead entregaba
codigo de superficie asumiendo que se veria bien, sin haberlo visto en
vivo y sin declarar los puntos de riesgo que el pase debia verificar. El
autor descubria el defecto al commitear y generaba un commit de
correccion. Un commit que se corrige varias veces no esta cerrado, esta
mal declarado, y viola la atomicidad real aunque el mensaje lo afirme. El
hot reload existe precisamente para no commitear a ciegas, y el proceso lo
ignoraba.

Contramedida adoptada. El pase visual pasa a gate PREVIO al commit. Flujo:
aplicar codigo, correr puerta estatica de analisis y pruebas, recargar la
app, ejecutar el pase visual en claro y oscuro contra la lista de puntos
de riesgo que el lead declara en la entrega, arreglar cualquier defecto
destapado, repetir la puerta estatica si se toco codigo, y commitear una
sola vez con la superficie ya vista en vivo. Toda entrega de superficie
del lead incluira esa lista; sin ella el pase es un ritual ciego.

Reconciliacion con el hardware del autor, ocho gigas y gpu integrada. La
puerta estatica y el pase visual no se apilan, se alternan: la app se
levanta para el pase y se para para la puerta pesada si el pico de memoria
molesta, o se acepta el pico puntual al final del ciclo. La regla dura no
negocia: no se commitea superficie sin haberla visto en vivo.

Consecuencia para el checklist del informe. La linea del pase visual se
enmienda para que diga gate previo y no verificacion posterior, en el
mismo gesto documental.

## Sexta correccion de metodo del lead, grep de la pieza y no solo de sus tokens

El autor hizo grep de AeroBadge y encontro dos consumidores vivos en
eventos, mientras yo habia declarado que el badge no tenia consumidor
vivo. Hice grep de los tokens de estado (consulta que si hice) pero no de
la pieza. Esa omision es el mismo vicio de suponer, aplicado a la
superficie de una pieza del catalogo.

Causa raiz: razonar el impacto de mutar una pieza desde "que tokens usa"
en vez de desde "quien construye la pieza". Una pieza puede tener
consumidores que la bypassan con parametros custom, y eso cambia por
completo si un cambio a su tabla interna es observable o no.

Contramedida adoptada: antes de mutar una pieza del catalogo, grep de la
pieza (su nombre de clase y su constructor), no solo de sus tokens. Y
leer los consumidores para ver si usan la variante o la sobrescriben con
custom. El gate de superficie aplica solo a lo que el cambio altera en
vivo; si los consumidores bypassan, el gate se reduce a no regresión y la
verificacion real es la prueba numerica.

## Hallazgos del gate del subfrente uno de shared, deuda de subfrentes futuros

EventStatusBadge cablea paleta de Material (blue, green, grey shade100 y
shade700) sin soporte de modo oscuro. En oscuro esos badges salen como
parches claros sobre la tarjeta oscura. Es defecto previo, no introducido
por el subfrente uno. Naturaleza de adopcion y descableado: debe migrar a
variantes semanticas del catalogo o al menos a tokens de la casa con
soporte de brillo. Subfrentes cuatro y cinco.

event_list_view destapa inventario de deuda de shared al leerlo: los
chips de filtro de estado y fecha son crudos (GestureDetector mas
Container con gradientes cableados, incluido un hex 0xFF8B00FF que
deberia ser glowViolet) en vez de AeroFilterBar; hay un
CircularProgressIndicator crudo (deuda de indicador de progreso,
subfrente tres); un Divider crudo; un debugPrint con un TODO y codigo
comentado; un Theme anidado en el selector de rango que cablea primary a
fucsia; y la cabecera del comentario del archivo dice admin cuando la
ruta real es events, residuo de renombrado. Nada de esto se toca en el
subfrente uno. Se registra para los subfrentes que les corresponden.

Confirmacion de naturaleza del subfrente uno: es fundamento sin consumidor
vivo hoy, porque los dos consumidores de eventos bypassan las variantes
con custom. Su verificacion es la prueba de contraste calculado, no el
ojo en eventos. El ojo en eventos solo confirma no regresión.

## Gate del subfrente uno de shared, sin regresión y defecto previo confirmado

Verificado con capturas en claro y oscuro. Los dos consumidores de eventos
sobrescriben texto y fondo con parametros custom, asi que la tabla nueva de
variantes no altera su aspecto, que es el resultado esperado de un commit
fundacional sin consumidor vivo. La foto oscura muestra ademas el defecto
previo registrado, la pil dora de azul claro de Proximo pegada sobre la
tarjeta oscura, mientras la pil dora de categoria se adapta porque usa
alfa sobre el fucsia. El defecto es de EventStatusBadge, que cablea tintas
claras de la paleta de Material sin ajuste por modo, no del subfrente uno.

## Septima correccion de metodo del lead, decidir estilo antes que tokens

El lead arreglo el contraste de las variantes semanticas del badge eligiendo
relleno solido por aritmetica de razon, sin contrastar esa eleccion con el
estilo que ya vive en la app ni con el contexto de render. El unico badge
vivo y los chips hechos a mano son de tinte suave, y el badge se usa a diez
y doce puntos en listas densas, donde el relleno solido anade ruido visual.
El lead fijo solido. La inversion es de orden, no de calculo: el conjunto de
tokens depende del estilo, asi que la decision de estilo debia preceder a
subfrente uno, no seguirlo.

Causa raiz, misma familia que las seis anteriores pero en una dimensión
nueva: verificar solo lo que la herramienta mide. La prueba de contraste
afirma razon mayor o igual a cuatro punto cinco y paso en verde, porque el
relleno solido es legible, pero legible no es lo mismo que adecuado al
contexto y al estilo del sistema. El numero no caza la inadecuación de
estilo.

Contramedida adoptada. Al corregir el estilo visual de una pieza del
catalogo, evaluar contra tres cosas antes de escribir, no solo contra la
razon de contraste. Uno, el uso vivo existente de esa pieza, por grep de la
pieza y lectura de sus consumidores. Dos, el contexto de talla y densidad
donde se renderiza. Tres, el estilo de facto del sistema. Y toda eleccion de
estilo que propague a muchos sitios va al autor antes de codificarse, porque
el gate caza defectos en superficie viva pero no puede cazar una
inconsistencia de estilo en un commit fundacional que aun no tiene
consumidor, ya que no hay nada que ver en vivo. Para commits fundacionales
la verificacion de estilo y contexto es del lead antes de commitear.

## Decision de estilo del badge abierta, pendiente del autor

La adopcion de insignia en chips de rol y estado, y la migracion de
EventStatusBadge a variantes, propagan el estilo de la tabla de variantes a
todas las superficies de estado de la app. Eso es identidad visual del
autor, no suposicion del lead. El lead no escribe codigo de estilo hasta que
el autor elija.

Opcion recomendada, tinte suave por modo. Restilar la tabla a fondo tenue y
texto saturado por modo para success, warning, destructive e info, retirar
los tres tokens de relleno solido de subfrente uno que quedan sin uso,
anadir ocho pares suaves, y actualizar la prueba de contraste para afirmar
cada par en su modo. Primario queda solido de enfasis y secondary queda
suave, que es la mezcla coherente de sistema. La adopcion preserva el look
suave de hoy y solo corrige el defecto de modo oscuro. Costo honesto: el
commit de correccion deja sin efecto la eleccion de tokens de subfrente uno,
por el error de orden del lead, no por defecto del diseño suave.

Opcion alternativa, relleno solido. Subfrente uno queda en pie, se anade un
token de azul solido para info con texto blanco, y la adopcion convierte las
insignias de eventos y los chips de estado en pil dora solida, un cambio de
look visible que el autor aceptaria en el gate. Menos agitacion, pero impone
un estilo no pedido, y si el autor lo rechaza en el gate, la agitacion
vuelve igual.

Sub decision de rol, declarada para no adivinarla. El rol es identidad con
nueve colores propios, no semantica de estado. No se inventan nueve variantes
de badge. Se enruta el color de rol a traves del contenedor de la insignia
con custom, usando el token de rol por modo que ya aporta el ayudante de
tema, de modo que la insignia pone forma, talla y tipografia y el rol pone
color. Variantes de rol explicitas se consideran sobreingenieria salvo que el
autor las pida.

Plan de ejecucion tras la eleccion. Si suave, dos commits, primero correccion
de tabla sin efecto vivo verificada por numero, luego adopcion con gate en
vivo en eventos y tarjeta de usuario en claro y oscuro. Si solido, un token
de info solido y adopcion que impone el cambio de look, con gate en vivo y
aviso de que es cambio de estilo no pedido.

## Gate del movimiento B de shared, pasado con evidencia

Verificado con capturas en claro y oscuro. Proximo sale azul tenue con
texto azul profundo y legible en oscuro, antes un parche claro sobre la
tarjeta oscura. En curso sale verde tenue. Finalizado sale neutro suave.
La pil dora de categoria queda intacta porque no se migro, y eso es el
detector de que la migracion no toco de mas. El diff del commit fue un
solo archivo, event_status_badge, con cinco sustituciones ancladas.

## Aclaracion de la X del miercoles en el selector de fechas

El autor pregunta por que el miercoles sale como X en el calendario. No
es defecto de la app ni del movimiento B. El diff de B fue un solo
archivo y el selector lo construye showDateRangePicker de Material con
locale es_ES. La X es la abreviatura de miercoles que fija CLDR para
espanol, convencion de la localizacion, no codigo nuestro. Cambiarla
seria pelear contra CLDR o escribir un builder propio del picker, lo que
es frente de lenguaje con decision propia, no shared. No se toca aqui.
Se registra para que no se reintroduzca como duda.

## Decision O3 confirmada para el chip de rol, con vencimiento

El autor apraza O1 y pide confirmacion tras leer la tarjeta. Se confirma
O3 por ahora, con vencimiento escrito en el frente de autenticacion, no
indefinido. Motivo de direccion de dependencia: el enumerado de estado
registra que retira los literales sueltos de entidad, modelo, enrutador,
filtro y tarjeta, y el codigo lo confirma con Active, Inactive y Pending
Approval en primaryAction, secondaryAction, statusLabel y statusColor.
El frente de autenticacion va a reescribir esta tarjeta de todos modos,
asi que el pase unificado es inminente y real. Diferir el chip un ciclo
no lo agrava porque ya esta roto hoy, y el pase unificado lo arregla con
el estado invertido y la adopcion del dialogo y los avisos en una sola
apertura, en vez de tres. O1 no se pierde: cuando llegue, la decision de
estilo de nueve roles se toma con el autor viendo la pantalla, no pegada
a un commit de tokens a ciegas, igual que el badge.

## Defecto de contraste del chip de rol, probado por calculo del lead

No es pulido diferible, es defecto de legibilidad preexistente. El chip
cablea texto saturado sobre tinte alfa 0.15 mezclado con la superficie.
Calculo a mano del lead, razon de contraste WCAG para texto pequeno:
admin claro 2.97, admin oscuro 4.09, espectador claro 3.85, todos bajo
el umbral de 4.5. El numero es evidencia humana del defecto, no una
prueba automatizada todavia. La prueba automatizada de roles viaja con
O1 en el pase unificado de autenticacion, donde el ayudante de tema se
extiende a pares de contenedor y texto por rol. Se registra el numero
para que el hallazgo no se evapore y para que O1 lo afirme.

## Deuda de documentacion destapada por el gate de B

El perimetro de event_status_badge trae cuatro avisos de informacion de
documentacion publica faltante, en el constructor y los tres campos. Son
previos, no anadidos por B, porque B no creo campos nuevos. Viajan al
subfrente dos de shared, documentacion publica de piezas existentes.

## Cierre del frente de pertenencia de shared, con evidencia mecanica y visual

El commit 69f2615 vacia shared de las seis piezas que no le pertenecian. Evidencia convergente de dos naturalezas independientes. Mecanica: el reescaneo de similitud no deja ningun renombrado al cien (95, 97, 99, 98, 99, 86), el grep de aceptacion sobre shared devuelve vacio, errores sin variar en sesenta y seis y pruebas en setenta y nueve, y el commit registra trece cambios efectivos con seis renombrados que conservan su porcentaje. Visual: el autor corrigio a mano las dos cabeceras que mentian (scoring_card y scoring_form_sheet) y presento capturas de su linea uno apuntando a features/scoring/presentation/widgets. Las dos senales coinciden, asi que la correccion esta probada por numero y por ojo a la vez, no por una sola fuente.

Valor del gate previo, primera aplicacion exitosa en superficie documental. El gate previo al commit, adoptado tras la quinta correccion, cumplio su funcion exacta: el escaneo de similitud detecto dos cabeceras al cien antes de commitear, o sea dos comentarios mintiendo sobre la ubicacion, que el analizador no ve porque son comentarios. El autor las arreglo a mano y el reescaneo confirmo la bajada por debajo del cien. Sin el gate, esas dos mentiras hubieran quedado horneadas en el arbol, sumando dos cabeceras con ruta vieja a las cuatro ya registradas. Esto valida la contramedida en el caso documental, no solo en el de render.

Octava correccion de metodo, cerrada con dato. El defecto era planificar un frente desde que piezas tocar en vez de desde que piezas pertenecen aqui. El grep de pertenencia detecto el acoplamiento tipado en dos archivos, pero la lectura completa destapo un tercero, scoring_card, que importa limpio y contrabandea semantica de dominio por su API y por hardcodear la maquina de estados con textos de negocio. Contramedida aplicada y verificada: antes de dividir un frente en subfrentes, correr el grep de pertenencia Y leer las piezas ambiguas, porque el grep solo ve acoplamiento tipado y no ve el contrabando semantico. El frente se cerro con las tres salidas por inversion (role_assignment_card a auth, scoring_card y scoring_form_sheet a scoring) y las tres por proposito (admin_quick_action y admin_stats_card a features/admin, section_card renombrada a aero_section_card dentro de shared).

Salvedad de atomicidad, gesto unico por estraddle de un consumidor. role_management_section importa a la vez role_assignment_card (inversion) y aero_section_card (proposito), asi que partir el cierre en dos commits por naturaleza dejaria un commit intermedio con un import apuntando a un archivo inexistente en ese commit, o sea compilacion rota en el bisect. Como nada estaba publicado, la atomicidad real se logra con un solo gesto que declara las dos razones en el mensaje, no con dos gestos que se rompen entre si. Esto no contradice la regla de commit atomico por naturaleza: la naturaleza aqui es un unico movimiento estructural de reubicacion con dos motivaciones, y el estraddle de un consumidor lo fuerza a ser uno.

## Deuda documental destapada por el frente de pertenencia, pendiente de edicion contra texto vivo

El movimiento de seis piezas fuera de shared deja obsoletos tres documentos que aun las listan como parte de shared. No se editan desde memoria ni desde las copias subidas como referencia, porque esas copias no son el texto vivo despues de 69f2615: la copia de widgets_usage subida es la guia aspiracional vieja de unas cincuenta y tres piezas, no la reescrita de veinte archivos; y las copias de README e informe aparecen duplicadas entre la version vieja que miente y la reclasificada, ninguna garantizada como la actual en disco. Se pide el texto vivo de los tres archivos y se edita con anclas contadas contra el, midiendo antes de afirmar numeros.

Puntos obsoletos detectados, para que la edicion sea dirigida y no adivinada.

widgets_usage.md, guia del catalogo que debe inventariar solo lo vivo en shared: el encabezado de veinte archivos baja a quince; el grupo Catalogo Aero de catorce sube a quince al entrar aero_section_card como contenedor puro; los grupos Administracion (cuatro) y Puntuacion (dos) salen por completo porque sus piezas ya no viven en shared; la linea que hablaba de deuda de documentacion de esos grupos se reescribe, pues esa deuda viaja ahora con las piezas a sus features y se registra en el informe y el README, no en la guia del catalogo; y se anade una linea de contrato que diga que este documento solo inventaria lo vivo en shared y que las piezas que salieron por pertenencia se buscan en su feature.

informe_tecnico.md: la linea de Puntuacion que dice dos widgets en shared pasa a dos widgets en su propia carpeta de presentacion; la distribucion de errores del cierre debe volver a medirse por archivo sobre el arbol vivo, porque el movimiento traslada el error de scoring_form_sheet del cubo de shared al cubo de puntuacion, pasando shared de cuatro a tres y puntuacion de cincuenta y uno a cincuenta y dos, con total estable en sesenta y seis; y existe una discrepancia previa entre el inventario global (shared cinco errores) y la metrica del cierre (shared cuatro) que solo una medicion fresca resuelve, asi que no se escribe ningun numero de distribucion sin volver a medirlo por archivo.

README.md: la linea de deuda que dice veintiun avisos en los tres widgets de administracion en shared queda obsoleta porque esos tres ya no estan en shared (dos en features/admin, uno renombrado a aero_section_card en shared), y esos avisos viajan con ellos; la concentracion de errores en puntuacion, eventos y catalogo compartido se ajusta tras la remedicion; y la linea de Puntuacion en estado por modulo incorpora los dos widgets y su error trasladado.

intentions.md misma: el bloque historico del delta al cierre de administracion menciona los tres widgets de administracion en shared como hecho; se anota, no se borra, que tras el frente de pertenencia admin_quick_action y admin_stats_card viven en features/admin y section_card paso a aero_section_card en shared, preservando el rastro historico sin mentir sobre el presente. El bloque de cabeceras con ruta vieja (competitor_repository, event_list_view, team_repository_impl, team_repository) no se ve afectado por pertenencia, porque son archivos distintos que no se movieron; y pertenencia no anadio cabeceras obsoletas netas, porque las dos que introdujo el movimiento fueron detectadas por el gate y corregidas antes de commitear.

Verificacion cosmetica pendiente. El arbol de trabajo debe quedar sin las subcarpetas admin y scoring de shared, vacias tras el movimiento. git no rastrea directorios vacios, asi que la limpieza es del explorador y de futuras listas de archivo; se confirma con el cmdlet Test-Path en falso sobre ambas rutas y con git status en vacio despues del commit, que el pegado anterior no mostro.

## Decima correccion de metodo del lead, confiar en un parser sin verificar que captura todo

Evidencia. El contador estricto con regex devolvio 880 infos a mano mientras el
editor del autor marca 885, con warnings (4) y errores (66) casando. El hueco de
cinco cae todo en info, o sea mi regex perdio cinco lineas de diagnóstico y las
descarto en silencio al no casar con el patron estricto. Es la misma familia que
la novena: usar la salida de un comando de medicion como verdad sin corroborarla
contra una cifra externa conocida (aqui, el 885 del editor) ni contra su propio
total.

Causa raiz. Razonar el conteo desde "mi regex extrae severidad, ruta y posicion"
en vez de desde "el comando emite N lineas de diagnostico y debo capturar las N".
Un parser lossy subcuenta, y un subcuento usado como verdad para afirmar booleans
de docs (cero avisos) puede dar por cero un area que en realidad tiene una de las
lineas perdidas.

Contramedida adoptada. Toda medicion que alimente una afirmacion de docs se
corrobora con un contador no lossy (toda linea que empiece por severidad) contra
una cifra externa conocida (el badge del editor) ANTES de fijar numero alguno.
Y las booleans de "cero avisos" se verifican listando las lineas de esa area con
el contador no lossy, no asumiendo que la ausencia en la tabla estricta significa
cero.

## Hallazgos de la medicion no lossy y del analysis_options leido, deuda de docs y de config

Distribucion de errores medida y fiable (strict y loose coinciden en error y
warning): total 66, shared 3, events 11, scoring 52. Valida el anexo del cierre
del frente de pertenencia (shared 4 a 3, scoring 51 a 52) y corrige con dato
fresco la discrepancia historica del inventario global (shared 5). Los infos por
area quedan pendientes del contador no lossy de esta vuelta.

Colapso de la afirmacion de cero avisos, destapado por la lectura del desglose.
Tras el frente de pertenencia, administracion ya no es cero (16 infos de
admin_quick_action y admin_stats_card movidos hacia dentro de la feature), la
seccion de usuarios y la tarjeta de asignacion tampoco (ahora en auth, 20 infos),
y solo equipos sobrevive en cero entre las areas con codigo. La linea de README e
informe que lista "administracion, equipos, seccion de usuarios y tarjeta de
asignacion" en cero avisos es falsa desde el commit 69f2615 y se corrige con el
desglose no lossy confirmado.

Typo real en analysis_options.yaml, latente. El exclude declara [build/,
/.g.dart, **/.freezed.dart]. El segundo patron, /.g.dart, no excluye nada util:
en glob, la barra inicial ancla a raiz y /.g.dart buscaba un archivo literal
llamado .g.dart en la raiz, no los generados. El patron correcto es
**/*.g.dart. Hoy es inocuo porque no hay .g.dart en disco (gen=0 y el listado de
generados lo confirman o lo desmienten segun esta vuelta), pero en cuanto corra
build_runner los .g.dart se analizaran sin excluir mientras los .freezed.dart si
quedan excluidos por el tercer patron, una asimetria que inflara los conteos de
info y warning sin que nadie lo espere. Correccion de una linea, naturaleza de
config, commit aparte del de docs, y sin cambio de conteo hoy.

Segunda mentira documental hallada leyendo el texto vivo, ajena a pertenencia.
Tanto el informe como el README listan todavia, en su bloque de deuda que degrada
calidad, la linea "guia de uso del catalogo, que describe piezas inexistentes y
cuyas referencias rotas llegaron a comentarios del codigo". Esa ficcion ya estaba
cerrada por los commits e3529f9 (reesitura de la guia al inventario real) y
e746fd0 (retirada de las referencias rotas de los comentarios). La linea sobra y
miente sobre deuda abierta; se elimina en el commit de docs. La regla operativa
del informe que remata "no con la guia de uso, que describe piezas inexistentes"
tambien se reescribe, porque la guia ya no describe inexistentes.

Deuda de documentacion reubicada por pertenencia. La linea de deuda "los tres
widgets de administracion en shared" (21 avisos) se desdobla tras el movimiento:
16 avisos viajan con admin_quick_action y admin_stats_card a features/admin, y 5
quedan en shared como aero_section_card; role_assignment_card llevava sus avisos
a auth. La guia del catalogo ya no inventaria esas piezas, asi que su deuda de
documentacion publica se registra en el informe y el README por feature, no en la
guia. La linea de deuda de catalogo se reescribe a "boton y envoltorio de
formulario" mas la nota de las piezas reubicadas.

## Reconciliacion de conteos cerrada, con causa exacta de las dos mitades

La diferencia entre el editor y el analizador tenia dos causas distintas,
no una. Los cinco que solo aparecian en el editor son entradas de tipo
por hacer que la extension sintetiza desde comentarios, no diagnosticos
del analizador; el CLI nunca las emite, asi que ochocientas ochenta mas
cinco igual a ochocientas ochenta y cinco. Los seis que solo aparecian en
el CLI son errores del formulario de evento que la exportacion del editor
no traia, porque esa exportacion era una instantanea vieja: sus errores
suman sesenta, no sesenta y seis, mientras el contador actual del editor
dice sesenta y seis e iguala al CLI. El editor ya los ve, el archivo
exportado no.

Aritmetica final verificada. Errores sesenta y seis, repartidos en
puntuacion cincuenta y dos, eventos once y catalogo compartido tres. Los
once de eventos son cinco de la vista de lista y seis del formulario.
Advertencias cuatro, todas de estilo de comentario por hacer.
Informaciones ochocientas ochenta del analizador, mas cinco marcadores
que solo el editor surfacea.

Regla de autoridad adoptada. Los numeros de los documentos son los del
analizador del CLI con el alcance del config. Los marcadores de por hacer
se declaran aparte como deuda, no se suman a la informacion del
analizador, porque mezclarlos fue lo que lanzo la persecucion de
fantasmas. El contador del editor corrobora, no subordina.

Numero caduco destapado en esta vuelta. Los tres documentos declaraban
sesenta y nueve pruebas cuando hoy son setenta y nueve: el frente de tema
sumo cuatro y el de contraste cinco mas uno. Se corrige en el mismo gesto
documental. Leccion: al cerrar un frente hay que remedir tambien el
conteo de pruebas, no solo el de errores, porque ambos se mueven.

## Regla de separacion de titulos, con su causa mecanica

El autor corrigio a mano titulos pegados al parrafo anterior. La causa no
era olvido del espacio, era el patron de escritura: la cadena de bloque
terminaba sin salto final, asi que cada anexion nueva pegaba su titulo a
la ultima linea del archivo. El defecto era reproducible y mio.

Contramedida determinista. Toda anexion lee el archivo, recorta el final
con TrimEnd, y escribe el contenido recortado mas dos saltos, mas el
bloque, mas un salto. Asi la separacion queda garantizada sin depender de
como termino el archivo antes. Y todo titulo lleva linea vacia antes y
despues dentro del propio bloque.

## Mapa medido del frente de documentacion de shared

Desglose de informaciones por archivo, medido y verificado contra el
total de shared, que suma ciento noventa y tres. Selector treinta y seis,
area de texto treinta y tres, boton veintiseis, interruptor diecinueve,
entrada de texto diecinueve, insignia dieciocho, envoltorio de formulario
doce, tarjeta siete, esqueleto seis, avatar cinco, tarjeta de seccion
cinco, dialogo de alerta cuatro, fondo tres.

Los tres errores de shared estan en dos archivos: dos en el selector y
uno en el esqueleto. Son los de mayor apalancamiento del arbol porque el
catalogo lo consumen todas las features, y van primero como arreglo, no
como documentacion. Bajararian la linea base de sesenta y seis a sesenta
y tres.

Leccion de costo. Las dos piezas que nacieron documentadas, estado vacio
y barra de filtros, tienen cero avisos. Las trece heredadas suman
ciento noventa y tres. Se adopta que toda pieza nueva nace con
documentacion publica completa, porque retrofitar cuesta dos ordenes de
magnitud mas que documentar al nacer.

## Hallazgos de la lectura del selector y el esqueleto, deuda de otros subfrentes

Defecto de modo oscuro del esqueleto. Cablea grises claros fijos en su
degradado, sin ajuste por brillo, asi que en oscuro el marcador de carga
sale como parche claro sobre la superficie oscura. Es el mismo defecto que
tenia la insignia de estado de evento. Naturaleza de descableado, no de
arreglo de errores, y no se toca en el commit que resuelve los futuros.

Hueco de validacion del selector, por verificar. La pieza expone texto de
error pero no expone validador, asi que un desplegable marcado como
obligatorio pinta el asterisco pero no participa en la validacion del
formulario que lo envuelve. Antes de afirmarlo como defecto hay que leer
sus consumidores y ver si validan por su cuenta en el notificador. Se
registra como verificacion pendiente, no como defecto probado.

Duplicacion de hoja modal confirmada con evidencia. El modal de seleccion
multiple del selector reproduce encabezado con color de marca, boton de
cierre y fila de acciones, el mismo patron que las hojas de competidor y
de equipos. Es la tercera ocurrencia leida, asi que la pieza de hoja modal
del catalogo tiene su justificacion probada y no especulativa.

Piezas por crear, cuatro, con regla de nacimiento. Marcador de modulo y
aviso temporal primero, porque el marcador desbloquea los destinos de rol
y el aviso temporal limpia los avisos crudos repetidos; hoja modal e
indicador de progreso despues, la hoja con tres ocurrencias probadas y el
indicador con uso crudo en la vista de lista de eventos. Las cuatro nacen
con documentacion publica completa y con prueba de render a ancho
estrecho, por la regla de costo adoptada: las dos piezas nacidas
documentadas tienen cero avisos y las trece heredadas suman ciento
noventa y tres.

## Errata de magnitud en el arreglo del catalogo, ya publicado

El commit 6a0a542 declara seis sustituciones contadas y su diff real es de
ciento setenta y cuatro inserciones y ochenta y tres borrados. La
diferencia es el formateador canonico, que refloweo completos dos archivos
heredados que nunca habian pasado por el. El arreglo funcional son seis
lineas; el resto es forma absorbida por ser el mismo archivo.

No es afirmacion falsa, es omision de magnitud. Las seis sustituciones
existen, pero el mensaje no dice que el formateador aporta el grueso del
diff. Se registra como errata y no se reescribe, porque el commit ya esta
empujado y la regla de la casa prohibe reescribir historia publicada.

Causa de proceso, del lead y nueva. Se entregaron en el mismo turno un
bloque de correccion del mensaje y un bloque de empuje, sin encadenarlos.
Con conexion inestable el autor empujo en cuanto pudo, que es conducta
razonable, y la ventana de correccion gratuita se cerro. El defecto es del
diseño del turno, no de la conducta del autor.

Contramedida adoptada. Cuando exista una correccion de mensaje pendiente
sobre commits locales, el empuje no se ofrece en paralelo: se entrega
dentro del mismo bloque, despues de la correccion, o se retira del turno
hasta que la correccion este hecha.

Leccion tecnica de paso. Elegir espera en vez de envoltura para evitar
reindentar fue inutil, porque los archivos eran heredados sin formatear y
cualquier corrida del formateador los reflowea igual. Lo correcto es
declarar el reflujo, no intentar evitarlo, porque la puerta exige
formatear.

## Refinamiento de la regla de medicion, cruce aritmetico antes de teorizar

Evidencia. Tras aplicar el lote uno de documentacion, una lectura del
analizador devolvio novecientas setenta y seis informaciones y cinco
avisos, cuando el lote debia bajar de ochocientas sesenta y tres a
ochocientas treinta y seis. El lead formulo la hipotesis de un registrante
de plugins bajo la carpeta de herramientas, regenerado por la corrida de
pruebas y no cubierto por la exclusion.

La medicion mato la hipotesis. El alcance de lib dio el mismo total que el
workspace completo, ochocientas treinta y seis, asi que nada fuera de lib
aporta diagnosticos. Y el numero coincide exactamente con la aritmetica
del cambio: dieciocho de la insignia, cinco de la tarjeta de seccion y
cuatro del dialogo, veintisiete en total. La lectura inflada fue
transitoria y no reproducible, con el analizador recien escritas tres
veces las mismas rutas y formateado despues. No hay causa probada y no se
inventa.

Refinamiento adoptado. Cuando un conteo contradice la aritmetica del
cambio, se remide antes de formular hipotesis, y la autoridad es una
lectura que cumple dos condiciones a la vez: autoconsistente entre
alcances, con lib mas test igual al total, y cuadrada con la delta
prevista del cambio. Una sola lectura no es evidencia, y toda hipotesis
sobre la causa de un conteo anomalo se somete a la medicion por alcance
antes de escribirse como hallazgo.

Nota de proceso. El bloque de diagnostico no corrio las pruebas, asi que
la puerta del commit debe incluirlas siempre, aunque el bloque previo
hubiera medido analisis. Un bloque de diagnostico no sustituye a la
puerta.

## Regla de los tres controles binarios, y por que se retiro el interruptor

Interruptor. Ajuste binario con efecto inmediato, sin boton de guardar.
El usuario lo toca y ya esta aplicado. Consumidores legitimos previstos:
notificaciones activadas, sincronizar solo con wifi cuando exista
sincronizacion, recordar sesion. Hoy esas filas de preferencias son
marcadores, asi que el consumidor no existe.

Casilla. Booleano cuyo efecto es diferido, porque forma parte de un
formulario con boton de guardar o de una seleccion multiple que se
confirma. Por eso la seleccion multiple del selector usa casillas.

Barra de filtros. Eleccion entre dos o mas alternativas nombradas. Por
eso el selector de tema usa la barra con sistema, claro y oscuro, y no un
interruptor, que solo representaria dos estados.

Boton con confirmacion. Transicion de estado destructiva, como activar o
desactivar una cuenta. Un toque no debe bastar para dejar a alguien sin
acceso, asi que la tarjeta de usuario usa boton y dialogo, nunca
interruptor.

Retiro del interruptor. El grep de la clase y de la ruta devolvio seis
coincidencias, todas dentro del propio archivo. Cero consumidores,
diecinueve avisos, nunca renderizado, mezcla de la API heredada de color
con la de propiedad de estado sin prueba que la valide, y semantica
incoherente en la fila, donde el aviso recibido solo se dispara al tocar
el interruptor y no al tocar la fila. Se retira y queda en el historial,
recuperable con un comando. Cuando preferencias tenga ajustes reales se
reescribe con consumidor, documentado al nacer y con prueba de render.

## Piezas muertas detectadas al documentar, pendientes de grep

Boton. El parametro isRequired esta declarado y documentado como
marcador sin efecto, porque no interviene en ningun punto del render.
Quitarlo exige grep de consumidores, porque es API expuesta, y es
naturaleza de refactor, no de documentacion.

Entrada de texto. Su clase con estado no guarda ningun estado, asi que
podria ser sin estado. Simplificarla es refactor con prueba de render, no
forma.

Ambas se registran aqui para que no se evaporen y se traten en el
subfrente de piezas muertas con su grep y su prueba.

## Hallazgos del lote tres de documentacion, deuda de otros subfrentes

Avatar. Declara un parametro de imagen que no interviene en ningun punto
del render, y su documentacion afirmaba que mostraba la inicial si no
habia imagen, lo que es falso porque no hay soporte de imagen. La
documentacion se corrigio con la verdad y el parametro se marco como
reservado sin efecto. Quitarlo exige grep de consumidores y es refactor.
Su degradado ademas esta cableado a mano en vez de tomar el de la casa.

Fondo decorativo. Su base es un color fijo oscuro y no sigue el brillo del
tema, asi que en modo claro se ve como marco oscuro alrededor del
contenido, visible en las capturas del autor. Su documentacion afirmaba no
depender del tema, que era literalmente cierto pero ocultaba que no se
adaptaba. Se documento la verdad. Cambiar la base es decision de diseno
del autor, no defecto que el lead corrija en silencio.

Esqueleto. Sus grises fijos siguen sin seguir el brillo, ya registrado.

Nota de instrumento, bajo la regla de medicion. La verificacion de
marcadores por hacer devolvio cuarenta y tres en vez de cinco porque la
busqueda de cadenas es insensible a mayusculas por defecto, y casaba con
metodo, todo y todos dentro de la documentacion en espanol que el propio
lead acababa de escribir. Los cinco marcadores reales estaban en la
lista. Contramedida: toda busqueda de marcadores en ingles se hace con
distincion de mayusculas, porque el codigo esta en ingles y la prosa en
espanol, y sin ella la prosa contamina el conteo.

## Borde muerto del boton primario, hallado leyendo la vista de acceso

Hecho cerrado y verificable sin paleta. El metodo de colores del boton
devuelve un borde fucsia de dos pixeles para la variante primaria, pero
el render lo descarta cuando hay degradado, con la condicion de lado
ninguno si hay degradado. O sea el borde de la variante primaria es
codigo muerto dentro de la propia pieza: se calcula y nunca se pinta,
igual que el marcador sin efecto del boton y la imagen reservada del
avatar.

La duda del autor sobre si hace falta borde queda respondida con el
codigo y no con opinion. No hace falta, porque el degradado delimita la
forma, y el feedback de presionado lo da la onda de Material interna del
boton elevado, activa aunque se ponga elevacion cero, mientras el giro de
carga es la capa de validando. Dos capas distintas, ambas presentes. El
borde solo volveria a importar si el degradado no contrasta con el fondo,
y eso se verifica con la prueba numerica en el frente de fondo.

Accion pendiente, naturaleza de refactor. Quitar el borde muerto exige
grep de consumidores de la variante primaria y prueba de render, porque
es API expuesta. Se registra aqui para que no se evapore y se trata en el
subfrente de piezas muertas junto con el marcador del boton y la imagen
del avatar.

## Contraste de la pestana de acceso, bug de la vista y no de la paleta

Hecho medido. El contenedor de la pestana era un color fijo oscuro y el
texto inactivo un token de texto sobre blanco con alfa cero coma siete.
Calculados con la formula de luminancia de WCAG, ambos modos daban un
ratio de uno coma cuatro, o sea ilegibilidad probada por numero, no por
ojo, y eso explica el reporte del autor de que era ilegible en los dos
modos.

El arreglo no muta la paleta. Los tokens correctos ya existian:
superficie tenue por modo y texto de superficie tenue por modo. Con
contenedor por brillo y texto inactivo por token de cada modo, los ratios
suben a cuatro coma seis ocho en oscuro y trece en claro, ambos por
encima del umbral de cuatro coma cinco que exige texto de catorce puntos
normal. El defecto era que la vista usaba un token de texto sobre blanco,
con alfa, sobre un fondo gris fijo.

Dependencia registrada con el frente de fondo. El logo de la vista de
acceso usa un token de texto casi blanco, legible hoy porque el fondo del
acceso es oscuro fijo. Si el fondo pasa a seguir el brillo, ese logo
blanco sobre claro seria ilegible, asi que el frente de fondo debe
decidir el color del logo por modo y no solo el del fondo.

Respuesta a la duda del borde muerto del boton. Funcionalmente no
importa, el render ya lo anula con la condicion de lado ninguno cuando
hay degradado. Legiblemente si importa, porque confunde a quien lea el
metodo de colores. No se quita ahora porque tocar el catalogo exige gate
de ojo y grep de consumidores del retorno del metodo de colores. Viaja al
subfrente de piezas muertas junto con el marcador sin efecto del boton y
la imagen reservada del avatar.

## Altura de control uniforme, frente de catalogo y no arreglo local

Decision del autor aceptada: un mismo campo de altura para campo y boton,
propuesta de cuarenta y ocho pixeles, que sube el campo desde unos
cuarenta y dos y conserva el suelo accesible del boton, importante para
los jueces mayores.

No es un arreglo local del acceso. Fijar la altura en la entrada de texto,
el selector simple y el boton propaga a todos los formularios del arbol,
eventos, competidores, equipos y acceso, porque son piezas del catalogo
con multiples consumidores. Por eso va como frente aparte, con una
constante compartida de altura de control, gate de ojo propagado y
medicion en telefono fisico, donde el campo de texto puede comportarse
distinto que en navegador. La entrada de texto multilinea y el selector
multiple quedan fuera por ser de alto variable.

No se mezcla con el arreglo de contraste de la pestana, que es local de la
vista y no toca el catalogo.

## Alcance del proveedor de tema confirmado, el control de acceso es local

Hecho medido, no asumido. El proveedor de tema se monta en el alcance
raiz: el ProviderScope de main envuelve el widget raiz, que construye el
MaterialApp.router, y la ruta de acceso es una ruta de ese router. La
vista de acceso ya es un widget consumidor con acceso al alcance, asi
que puede observar el proveedor de tema y escribir en el notificador sin
tocar infraestructura. La hipotesis de que el acceso viviera fuera del
alcance, planteada como riesgo a medir y no como afirmacion, queda muerta
por el codigo. El control de tema en el acceso es un anadido local a la
vista, no un refactor de montaje.

Esto valida el metodo de medir antes de afirmar: la hipotesis se declaro
como riesgo pendiente de dato, y el dato la resolvio a favor de un gesto
pequeno, igual que resolvio la hipotesis del registrante de herramientas.

## Deudas de adopcion del catalogo destapadas en el enrutador

Dos hallazgos de la lectura del archivo de rutas, naturaleza de
descableado, no del gesto actual. Las rutas de entrenador y organizador
pintan texto crudo del Material en vez de tipografia de la casa. El
constructor de error del enrutador usa un boton elevado crudo con
navegacion, en vez de la pieza del catalogo. Ambas se registran para que
no se evaporen y se tratan en el subfrente de descableado con su grep de
consumidores.

## Evidencia positiva del frente de Android

El estilo de la barra de estado ya esta montado a nivel de app con logica
de los tres modos: cuando el modo es sistema se lee el brillo de
plataforma, y cuando es claro u oscuro se fija el estilo correspondiente.
O sea el frente de Android no tiene que montar el overlay, solo verificar
en dispositivo fisico que los iconos de la barra de estado se ven bien en
los tres modos. Eso reduce el bloqueo de lanzamiento a verificacion y no
a construccion.

## Selector de tema en el acceso, aprobado por ojo en los tres modos

El selector emergente de la esquina superior derecha sustituye la barra
inferior rechazada por el autor. Muestra la opcion activa con su icono y
su etiqueta, abre menu con las tres opciones y marca la elegida, y al
cambiar afecta a toda la app incluido el propio acceso. Gate de ojo
pasado con capturas en claro, oscuro y sistema. El error de tipo del
intento previo fue inyectar un reference por constructor en un widget
consumidor, que ya lo recibe en su construccion; se borro el parametro.

## Area segura del selector, riesgo que el navegador no puede verificar

El posicionado estaba fuera del area segura, a doce pixeles del origen
del cuerpo, asi que en un telefono con muesca o barra de estado alta la
pastilla podia quedar debajo. Las capturas del autor son de navegador,
donde los recortes son cero, asi que ahi se ve bien y en dispositivo
podria no verse.

Se envuelve la pastilla en area segura con abajo e izquierda en falso y
relleno superior de doce. Con recortes cero el render es identico al
aprobado, porque el area segura no anade nada y el relleno devuelve los
mismos doce pixeles. Su efecto real solo aparece en dispositivo, y esa
verificacion vive en el frente de Android, que sigue siendo bloqueo de
lanzamiento.

## Deudas del selector, registradas y no mezcladas

Asimetria de fondo. La rama clara cablea blanco puro mientras la oscura
usa el esquema de color. Naturaleza de descableado.

Tipografia cruda. La pastilla y las opciones del menu usan estilo de
texto directo en vez del catalogo tipografico de la casa. Naturaleza de
descableado.

Alto de toque insuficiente. La pastilla mide unos treinta pixeles, por
debajo del minimo accesible de cuarenta y ocho, que importa porque los
usuarios finales pueden ser jueces mayores. No se sube aqui porque
cambiaria el aspecto que el autor acaba de aprobar; entra en el frente
de altura de control de cuarenta y ocho ya aceptado, junto con entrada
de texto, selector simple y boton, con su gate de ojo propagado.

Duplicacion de pares. Los pares de icono y etiqueta aparecen en la
expresion de seleccion y otra vez en los elementos del menu. Se
registran para extraerlos a una lista constante en el subfrente de
descableado.

## Frente de altura minima de control, y el error de caparla

Decision del autor aplicada. Se crea un archivo de dimensiones en el
tema, porque no existia y la altura no pertenece a la paleta. La
constante de cuarenta y ocho se aplica a la entrada de texto, al
selector simple, al boton y a la pastilla de tema.

Error de diseno del lead, cazado por el gate de ojo. La primera version
fijaba minimo y maximo a cuarenta y ocho para forzar igualdad exacta. Un
tope duro sobre un campo decorado es fragil, porque su alto natural
varia con la pista, el texto de error, el icono y las metricas de la
fuente; cuando el natural supera el tope, el decorador comprime la caja.
El autor lo reporto con capturas: los campos se encogian segun su
estado. La puerta estatica habia pasado sin variacion, asi que el
defecto solo era visible en pantalla, que es exactamente para lo que
existe el gate de ojo.

Contramedida. Se aplica solo el minimo, nunca el tope. La uniformidad se
cumple como todos los controles de al menos cuarenta y ocho, y una
diferencia de uno o dos pixeles por metricas de fuente es imperceptible.
Forzar igualdad exacta era el objetivo equivocado. Con solo el minimo,
la condicional de etiqueta flotante y multilinea deja de hacer falta y
el codigo queda constante. La documentacion de la constante se corrige
para decir minimo y no alto fijo.

Pieza pendiente registrada. El modo solo icono del boton sigue en
cuarenta y cuatro porque sus consumidores pasan cuarenta y cuatro
explicito, y subirlo sin tocarlos provocaria conflicto de
restricciones. Exige grep de consumidores y prueba de render.

## Deuda de variante en el formulario de equipo

Reporte del autor con captura. La accion de agregar competidores del
formulario de crear equipo usa la variante primaria, con degradado de
marca, cuando debe seguir el mismo estilo de contorno que la accion de
agregar equipos del formulario de crear evento. Es una accion
secundaria que abre un selector, no la accion principal de enviar, asi
que competir visualmente con el envio rompe la jerarquia.

Naturaleza de adopcion de variante en una vista de feature, no de
catalogo. Exige leer el archivo del formulario de equipo. Se registra
para tratarlo en el subfrente de descableado y adopcion.

## Cola confirmada por el autor

El frente de fuentes empaquetadas queda detras de este. Esta confirmado
por medicion que la tipografia se pide en tiempo de ejecucion, lo que
produce salto de layout en el arranque y deja la app con fuentes de
reserva si no hay red. Es bloqueo de lanzamiento por arranque sin
conexion, no solo estetica.

## Defecto de validacion destapado por el pase visual del frente de altura

Causa leida en codigo, no supuesta. El envoltorio de formulario declara
el modo de autovalidacion en interaccion del usuario a nivel de
formulario, y en Flutter eso valida todos los campos en cuanto cualquiera
recibe interaccion. Sintoma reportado por el autor con capturas: escribe
en un campo y saltan los errores de los que no toco.

Correccion propuesta. Cambiar el modo por defecto a validacion al perder
el foco, que valida cada campo cuando sale de el y deja en paz los no
tocados. El envio sigue validando todo porque eso lo hace la llamada
explicita de validacion. Es una linea, pero cambia el comportamiento de
todos los formularios, asi que exige gate de ojo propagado y verificacion
de que el valor existe en la version de Flutter del proyecto, cosa que el
analizador confirma solo.

## Deuda de coherencia de mensajes, frente propio

Peticion del autor. Las validaciones y los textos de los dialogos y
avisos estan dispersos y cada vista inventa su redaccion, asi que un
mensaje dice una cosa y otro dice otra para la misma situacion. Pide un
catalogo de mensajes con plantilla fija y un punto unico de validacion,
para que la estructura sea igual en toda la app.

Naturaleza: frente propio de dominio y presentacion, no parche. Mezclarlo
con un arreglo de formulario esconderia el alcance real, que es
transversal a todas las features.

## Hallazgo de tipografia, empaquetar no elimina el salto

La biblioteca de fuentes carga siempre de forma asincrona, incluso con
los archivos empaquetados en su carpeta convencional. Asi que
empaquetar cura el arranque sin red y la dependencia de la red, pero no
elimina el salto de metricas del primer fotograma.

Via correcta para eliminar el salto. Declarar las familias en la seccion
de fuentes del manifiesto y referenciarlas por nombre en el estilo de
texto, retirando la dependencia de la biblioteca. Las fuentes cargan con
el motor, sin paso asincrono, sin salto y sin red.

Pesos que el archivo de tipografia pide: Sora seiscientos y setecientos;
Manrope cuatrocientos, quinientos y seiscientos. Cinco archivos.

Verificacion pendiente. El metodo de precarga dice en su documentacion
que evita el parpadeo del primer fotograma, y eso no es cierto con carga
asincrona. Hay que comprobar si alguien lo llama y corregir su
documentacion o retirarlo segun el dato.

## Validacion por campo al perder el foco, causa y correccion

Causa confirmada en el archivo. El envoltorio de formulario declaraba el
modo de interaccion del usuario a nivel de formulario, y su propia
documentacion lo anunciaba como caracteristica, por defecto tras la
primera interaccion. En Flutter ese modo a nivel de formulario valida
todos los campos en cuanto cualquiera recibe interaccion, asi que la
documentacion describia como virtud lo que era el defecto reportado.

Correccion. Modo por defecto de validacion al perder el foco, que valida
cada campo cuando sale de el y deja quietos los no tocados. El envio
sigue validando todo por la llamada explicita. Se corrige la
documentacion del campo para describir la conducta real.

Alternativa probada si el modo no propaga. Dejar el formulario con
autovalidacion desactivada y pasar interaccion del usuario por campo, que
rastrea solo la interaccion de ese campo y funciona en cualquier version.
Cuesta tres archivos en vez de uno, y por eso se prueba primero la via de
una linea. El analizador delata si el valor no existe en la version del
proyecto, y el ojo delata si no propaga.

## Precarga de fuentes muerta, medida

El metodo de precarga aparece solo en su propia definicion, cero
llamadores en todo el arbol. Es codigo muerto, y su documentacion promete
evitar el parpadeo del primer fotograma, algo que una carga asincrona no
puede cumplir. Mintiendo y muerta a la vez.

Decision. No se borra en este gesto porque el archivo de tipografia se
reescribe completo en el frente de fuentes, y borrarlo ahora duplicaria
el trabajo. Queda registrado con su medicion para que no se evapore.

## Manifiesto sin seccion de fuentes, medido

El manifiesto solo declara recursos, no familias ni pesos ni archivos de
fuente. Confirma que la tipografia se pide en tiempo de ejecucion. El
frente de fuentes declarara las familias con los cinco pesos que el
archivo de tipografia pide, retirara la dependencia de la biblioteca y
verificara arranque sin red y sin salto de metricas.

## Residual de la validacion al perder el foco, defecto real y no perfeccionismo

Reporte del autor tras el pase visual. El modo al perder el foco valida
solo en el desenfoque, nunca al cambiar el texto, asi que un error ya
mostrado no se limpia mientras el usuario lo corrige; hay que tocar otro
campo para que se reevalue. No es defecto de nuestro codigo, es
inherente al modo elegido.

Juicio del lead. Es defecto real de retroalimentacion, no perfeccionismo:
un error que persiste tras corregirse le dice al usuario que sigue mal
cuando esta bien, y con jueces mayores eso genera duda. Pero no es
bloqueo de lanzamiento.

Via barata, descartada por lateral. Formulario con autovalidacion
desactivada y modo de interaccion por campo. Tres lineas, limpia en vivo
y deja quietos los no tocados, pero grita durante el primer tecleo, por
ejemplo correo invalido desde la primera letra. Cambia una molestia por
otra, no mejora.

Via correcta, hibrida. El campo calla hasta su primer desenfoque y desde
ahi valida en vivo, asi que el error aparece al salir y desaparece
mientras se corrige. Cuesta unas cincuenta lineas en tres piezas del
catalogo porque hay que rastrear el primer desenfoque con nodo de foco,
y la entrada multilinea pasaria a tener estado. De paso justifica el
estado de la entrada de texto registrado como muerto.

Prioridad decidida. Va detras del frente de tipografia, que bloquea el
arranque sin conexion. Se commitea el arreglo del defecto gordo, ya
aprobado por ojo, y el residual queda registrado con sus dos vias.

## Cierre del frente de tipografia, verificado en telefono fisico

Hecho medido. El formato de maquina da sesenta y tres errores, cuatro
avisos y seiscientas ochenta y cinco informaciones, y el desglose por
regla suma lo mismo. Las fuentes estaticas y sus licencias entran como
recursos, el manifiesto declara las dos familias con sus cinco pesos y
pierde la dependencia de la biblioteca. La tipografia pasa a tema
constante con nombre de familia.

Verificado en telefono fisico en claro y oscuro, con Sora en titulos y
Manrope en cuerpo distinguibles. En Android las fuentes viven dentro del
paquete, asi que el modo avion no puede afectarlas; la prueba sin red
queda como confirmatoria y no como unica evidencia.

Retiro de diez paquetes, incluida toda la cadena de proveedor de rutas
que solo existia para servir a la biblioteca. Los dos registros de
plugins de escritorio cambian como consecuencia mecanica y no se pueden
verificar en esta maquina por falta de cadena de C++; no afectan a
Android ni a web.

## Barra de estado del acceso, y la regla de acoplamiento al fondo

Defecto cazado solo en dispositivo. En modo claro los iconos de la barra
de estado eran oscuros sobre el fondo morado oscuro del acceso,
ilegibles. Causa leida: el ajuste global fija el estilo de la barra segun
el brillo, pero el fondo del acceso no sigue el brillo, asi que en claro
chocan.

Arreglo acotado a la vista de acceso, no al fondo decorado. Si se
envolviera el fondo, cualquier pantalla con superficie clara que lo use
heredaria iconos claros sobre fondo claro y romperia su modo claro. En el
acceso el fondo es oscuro con certeza, asi que el ajuste vive ahi con
estilo claro fijo.

Regla de acoplamiento. Lo que vive sobre el fondo del acceso, barra de
estado y texto del logo, debe ignorar el brillo mientras el fondo lo
ignore. Cuando el fondo llegue a seguir el brillo en su frente, la barra
y el logo deben volver a seguirlo, y este ajuste fijo debe retirarse.

## Veredicto estetico y rol del arte original

Veredicto sincero del lead a peticion del autor: el arte original se ve
mejor que el fondo actual, y por bastante. Es arte de arranque con
cintas de degradado y profundidad; el fondo actual de circulos duros
parece marcador de posicion.

Distincion de rol que cambia la conclusion. Esa imagen es una pantalla
de arranque, sin interfaz encima. Poner cintas densas detras de un
formulario hundiria la legibilidad de los campos y cargaria un raster
pesado por fotograma. El rol correcto de un fondo de formulario es ser
discreto.

La premisa de que no se podia es falsa. Como imagen empaquetada es un
recurso mas; lo dificil era reproducirla por codigo, y eso no hace falta.
Se registra como frente propio de pantalla de arranque, pendiente de que
el autor entregue el archivo de imagen.

## Deuda de proceso: la decision del fondo claro se dejo morir

El autor y el lead acordaron que el fondo seguiria el brillo si los
colores claros daban buen contraste verificado. La decision quedo
registrada y se dejo starving detras de tipografia y validaciones sin
volver a ella. Es fallo de proceso del lead. Se reabre como el frente
inmediato siguiente: variante clara del fondo con circulos atenuados y
desenfocados, texto del logo siguiendo el brillo, y barra de estado
volviendo a seguir el brillo.

## Frente de fondo claro cerrado, con acoplamiento cumplido

Hecho aplicado y verificado. La base del fondo decorado sigue el brillo:
lavanda muy clara en claro y oscura en oscuro. Los circulos se atenuan en
claro para no competir con el contenido. El texto del logo sigue el brillo
y la barra de estado vuelve al ajuste global, retirando la region anotada
fija que se puso mientras el fondo ignoraba el brillo. Es la regla de
acoplamiento registrada, aplicada al pie de la letra.

Prueba numerica anadida: contraste del texto del logo sobre la base clara
y sobre la base oscura, ambos por encima del umbral. Ochenta y una
pruebas verdes.

## Premisa falsa corregida: el login oscuro no usa imagen

Peticion del autor: una imagen para el claro como las del oscuro. Con
evidencia: el login oscuro pinta circulos procedurales, no imagen. Los
tres archivos de imagen presentes en disco estan sin rastrear y sin
cablear en ningun widget, y los dos png son de fondo oscuro, asi que
usarlos en claro destruiria el modo claro. No se commitean: binarios sin
referencia son peso muerto.

## Decision pendiente sobre el claro demasiado lavado

Via recomendada: profundizar el claro subiendo solo la opacidad de los
circulos en modo claro, dentro del fondo decorado, sin tocar tokens
compartidos ni anadir raster. Recupera presencia de color conservando el
centro limpio para el formulario.

Via alternativa, no recomendada para el login: cablear una imagen de
cintas en variante clara como fondo. Mete un raster denso detras de un
formulario, que es lo que el rol de fondo debe evitar; ese arte pertenece
al frente de pantalla de arranque. Si se elige, el jpg crudo del generador
no debe entrar nunca: artefacto con nombre opaco.

## El acceso vuelve a fondo oscuro de marca, y la regla de color sobre fondo fijo

Decision del autor tras ver el experimento: el fondo del acceso es oscuro
en ambos modos como identidad de marca, con el arte de cintas, y se deja
de intentar un fondo claro para esa pantalla. La variante clara del fondo
decorado se conserva para el panel y demas pantallas que siguen el brillo.

Defecto que lo demostro. Con fondo oscuro fijo y texto del logo siguiendo
el tema, el modo claro pintaba gris oscuro sobre arte oscuro y el nombre
de la app desaparecia. La barra de estado no fallo porque ya era clara
fija.

Regla general escrita. Lo que se pinta directo sobre un fondo que no
sigue al tema hereda el color del fondo, no el del tema. El seguimiento
del tema solo aplica a superficies que siguen al tema. El texto del logo
del acceso vuelve a claro fijo y la constante del experimento pasa a
llamarse por su papel real de fondo de marca.

Poda de arte. De los dos png declarados solo uno se pinta; el sobrante y
el jpg crudo del generador se retiran del manifiesto y del disco. Binarios
sin consumidor son peso muerto.

## El negro de arranque es el fondo de ventana de Android, no una splash

Observacion del autor: al lanzar no se ve arte, se ve negro y luego el
login. Causa: no existe pantalla de arranque construida; ese negro es el
fondo de ventana por defecto de Android antes del primer fotograma de
Flutter. El arte de arranque existe como archivo pero nunca se cableo.

Frente pendiente con herramienta correcta: flutter_native_splash, que
genera el drawable nativo y cubre el hueco anterior al motor. Una splash
dentro de Flutter solo tapa despues del arranque del motor, no el negro
nativo, asi que no sirve para este defecto.

## Casco oscuro fijo como identidad de marca, cierre del frente

Decision del autor tras ver la niebla clara: el casco vuelve a ser oscuro
en ambos modos. El modo claro aclara tarjetas, campos y controles, nunca
el casco. La variante clara del fondo queda retirada por completo, no
oculta, porque un casco que apenas asoma entre tarjetas opacas no puede
cargar atmosfera: se lee como mancha.

Se conservan los lavados radiales que el autor aprobo en oscuro, que son
vectoriales y no pagan raster ni desenfoque. La base es oscura fija y las
fuerzas de lavado son las de oscuro en ambos modos.

Tres instancias de la regla de acoplamiento. La barra de estado queda con
iconos claros siempre en el ajuste global, porque toda parte superior es
oscura o saturada. El texto del marcador de juez y el de rol desconocido
pasan a claro fijo sobre el casco. El panel queda exento del barrido
porque todo su texto vive sobre superficies opacas que no siguen al tema:
cabecera con gradiente, barra inferior blanca y menu lateral blanco.

## Rol desconocido como estado de caida, verificado sin navegacion

Aclaracion del autor: a la vista de rol desconocido se cae, no se llega,
porque el enrutador redirige fuera de ella a cualquier rol valido. Por
tanto no se puede abrir a proposito para un gate de ojo.

Verificacion por dos vias independientes: la prueba numerica de contraste
del texto claro sobre la base oscura, y la paridad exacta con el marcador
de juez, que si paso el gate de ojo del autor con la misma sustitucion y
los mismos tokens. No se pide navegacion a un estado que por diseno no la
permite.

## Cierre del desplazamiento de linea base

La lectura de cinco avisos y setecientas treinta y una informaciones era
transitoria. Al remedir cayo a cuatro y seiscientas ochenta y cinco, los
valores estables. Se confirma la regla ya escrita: una lectura que
contradice se remide antes de teorizar, y el paquete de reglas que se
re-resuelve tras cambios grandes de manifiesto puede desplazar la base
sin que haya defecto nuestro.

## Gesto de ruta de la splash, capa rica montada como ruta inicial

Decisión de arquitectura en dos capas. La capa nativa no puede pintar una
imagen a sangre, solo color y logo centrado, asi que el arte de cintas no
vive ahí. La capa rica se monta como ruta inicial del enrutador, no como
envoltorio en main, para aprovechar el enrutamiento ya limpio y no tocar
el montaje raíz. La ruta se llama splash y gobierna su propia salida con
un temporizador de entrada, meseta y salida de unos dos mil quinientos
milisegundos.

Guarda temprana del redireccionamiento. El redirect expulsaba toda
ubicación no autenticada hacia login, asi que una ruta inicial splash
moría instantáneamente en AuthInitial. Se añade una exclusión temprana
que devuelve null cuando la ubicación es splash en cualquier estado, de
modo que la splash decide cuándo ir a login y el redirect calcula el
destino real al salir de ella.

Consolidación de dos arreglos. El autor corrigió que context.go devuelve
void en go_router diecisiete y se llama directo, no envuelto. El lead
reescribió la vista de splash completa para codificar ese arreglo sin
ambigüedad y para silenciar discarded_futures envolviendo forward, que sí
devuelve TickerFuture. Reescribir el archivo propio en vez de anclar regex
sobre un archivo editado a mano es la vía determinista.

## Error de herramienta del lead, YAML pasado al formateador de Dart

El lead incluyó pubspec.yaml en dart format. Ese comando solo lee código
Dart, trató el YAML como fuente Dart, y de ahí los caracteres ilegales en
las tildes y la pista de la línea uno sobre variables declaradas con
const, final, var o nombre de tipo. No corrompió archivos, el formateador
aborta al no parsear y no escribe, el pub get ya había validado el YAML, y
el análisis y las pruebas volvieron limpios. Contramedida, formatear solo
archivos Dart. Regla escrita, nunca pasar un manifiesto al formateador de
código.

## Atasco de pegado en consola, parser sucio no contenido

El bloque grande de registro y commit no corrió porque el intérprete de
PowerShell ya estaba en modo continuación antes de pegarlo, lo que prueban
los signos de continuación al inicio del pegado. El pegado se acumuló sobre
un parser abierto y nada ejecutó, ni registro ni puerta ni commit. Los
here-strings de registro y de mensaje funcionan en terminal limpia, como
demostraron los commits previos, asi que el fallo fue de método de pegado,
no de contenido del bloque. Contramedida, terminal nueva y bloque grande
con guarda auto-defensiva de la vista de splash, que lee el archivo y
verifica las tres piezas canónicas antes de commitear, para no depender de
que el autor haya conservado el import y el envoltorio del forward tras su
edición a mano del void.

## Deuda de perfeccionamiento, prominencia del logo en la splash

Reporte del autor con foto, el logo se ve secundario por estar arriba y
no integrado, en parte por el arte. Veredicto del lead, no centrar el
conjunto de marca en el medio exacto, porque el cruce de cintas magenta y
violeta está ahí y el logo tiene degradado rosa y magenta, magenta sobre
magenta mata la separación, riesgo que el autor intuyó. Agrandar sin más
tampoco salva. Vía correcta registrada para un gesto posterior, mantener
el conjunto en la zona calma de arriba, subir el tamaño de forma moderada
de ciento treinta y dos a unos ciento cincuenta y seis, y añadir un velo
localizado detrás del conjunto, degradado vertical suave de transparente
abajo a semioscuro arriba solo en esa franja, para lectura con contraste
garantizado. No se implementa aquí para no romper la atomicidad del gesto
de ruta.

## Deuda diferida, latencia de la arranque y fotograma blanco previo

Reporte del autor con video y fotos: del fundido al acceso pasan unos
cuatro segundos. La animacion dura dos mil quinientos milisegundos, asi
que sobran alrededor de mil quinientos. Hipotesis del lead, sin medir
todavia: decodificacion del PNG de dos megas en un telefono modesto mas
la transicion de ruta. Se difiere a peticion del autor para cuando la app
este terminada o casi.

Plan propuesto para ese gesto, no aplicado: precargar la imagen antes de
arrancar el temporizador, medir el reparto real entre decodificacion y
animacion, y decidir si se acorta la meseta o se navega al terminar la
meseta en lugar de al completar la salida.

Correccion de un hecho dicho antes. El fotograma previo al motor es
blanco, no negro, como mostro la foto del autor. Es la ventana de
lanzamiento por defecto de Android, y la capa nativa pendiente la tapara
con el color de marca. El fotograma oscuro siguiente es el fundido Dart
arrancando en opacidad cero sobre la base del andamio, esperado.

## Prominencia del logo en la arranque, centrado con velo a sangre

Decision del autor: centrar el conjunto de marca y anadir velo si ayuda a
que el fondo no se lleve el contraste. Se revisa la recomendacion previa
del lead de mantenerlo arriba, porque la capa nativa centra el logo y
mantener la Dart arriba cambiaba el problema de contraste por un salto de
posicion en el primer fotograma de marca, que es peor.

Defecto de la propuesta anterior, cazado antes de codificar. Un velo
rectangular ajustado al conjunto deja canto duro, porque el radio del
degradado radial se mide contra el lado corto de la caja y no llega a
cero antes del borde, asi que el rectangulo se recorta visible sobre el
arte. La forma correcta es velo a sangre centrado, que se desvanece
dentro de la pantalla y no tiene borde que recortar.

Forma adoptada. Velo radial a sangre con meseta opaca hasta la mitad del
radio y desvanecido completo antes del borde, radio como fraccion del
lado corto para que escale en pantallas estrechas, conjunto centrado y
logo en ciento cincuenta y seis.

Verificacion numerica integrada en la suite de contraste existente,
reutilizando su calculo de luminancia y de razon, sin duplicar nada. El
autor entrego el archivo para evitar la deuda que habria creado un
archivo autocontenido, y el lead retiro su propuesta de archivo suelto.
Dos pruebas: el nombre se lee sobre el peor caso del arte bajo la meseta
del velo, y sin velo ese mismo blanco se lleva el nombre, que es el
patron que ya usa la suite para probar que el defecto existe sin el
arreglo y que impide retirar el velo creyendo que sobra. Pruebas en
ochenta y tres.

Correccion de metodo, corregir sin verificar existencia. El bloque del
lead intento corregir un parrafo de este registro sin comprobar antes
que la seccion existiera, y el conteo de ocurrencias en cero probo que
nunca se habia anexado. Contramedida: toda correccion de bitacora
comprueba existencia de la seccion antes de sustituir, y toda anexion
comprueba su titulo antes de escribir.

Contramedida de conteos, el contador de texto no es fuente de puerta.
Dos lecturas infladas distintas, setecientas treinta y una y ochocientas
veintiuna informaciones con cinco avisos, contra la lectura de maquina
que lista los cuatro avisos conocidos y cuyo desglose por regla suma
seiscientas ochenta y cinco exactas. La causa del artefacto no esta
probada y no se inventa. Los conteos de la puerta pasan a salir del
formato de maquina con comprobacion de suma de severidades contra el
total, y el conteo de pruebas se vuelve guarda dura y no solo codigo de
salida.

## Capa nativa de la arranque, cierre del frente de splash

Hecho medido. La herramienta de arranque nativo entra como dependencia
solo de desarrollo, con cinco transitivas, y el bloque de desarrollo
conservo sus diez entradas en orden alfabetico. El color se derivo del
literal de la base oscura en la paleta, no de memoria, y dio 0A0515. La
generacion escribio recursos de Android en siete densidades en claro y
en oscuro, los estilos de lanzamiento y los de la API 31 en adelante, y
los recursos y el Info.plist de iOS.

Puerta. Errores sesenta y tres, avisos cuatro, informaciones seiscientas
ochenta y cinco, autoconsistencia por suma de severidades, pruebas en
ochenta y tres, y lista blanca de rutas sin ninguna fuera de alcance.
Pase visual del autor en frio, con fotograma de marca y logo centrado
antes del motor y paso a la capa rica sin costura de color.

Error de herramienta del lead, cerrado. El lead afirmo que en archivo
de configuracion separado las claves van al nivel superior. La
herramienta respondio con su contrato: exige la seccion raiz tambien en
el archivo separado. La generacion aborto antes de escribir nada
nativo, asi que no hubo dano. Contramedida: el contrato de una
herramienta lo dicta su mensaje o su codigo, no la memoria del lead.

Decision de generador. No se corre, porque el cambio de manifiesto es
una dependencia solo de desarrollo y ninguna fuente anotada ni parte
generada depende de ella. Es el refinamiento ya registrado de la regla
de generacion, aplicado al caso de dependencia de herramienta.

## El enrutador deja de repetir el arranque y adopta el marcador

Subparte uno, defecto de repeticion del arranque. El video del autor
mostro que tras pulsar acceso o cierre la URL pasa por la ruta de
arranque antes del destino. Causa medida: el enrutador se recrea en cada
cambio de autenticacion, deuda registrada, y toda recreacion arranca en
la ubicacion inicial, que era la ruta de arranque. Arreglo minimo: una
marca de modulo que dice si el arranque ya se sirvio en esta ejecucion,
puesta cuando la ruta de arranque se sirve por primera vez, y ubicacion
inicial de acceso despues de esa primera vez. La marca sobrevive a las
recreaciones por ser de modulo. El efecto secundario en el
redireccionamiento va documentado porque es determinista e idempotente,
y la alternativa limpia, dejar de recrear el enrutador, es un frente
mayor que no se abre a mitad de catalogo.

Subparte dos, adopcion del marcador en el enrutador. Los destinos de
entrenador y organizador dejan de ser texto centrado sin salida y pasan
al marcador del catalogo con cierre de sesion, que corrige el
atrapamiento medido. El marcador no conoce la autenticacion: recibe la
accion por parametro y el enrutador la aporta desde el proveedor que ya
importa. Viaja en el mismo commit que la subparte uno porque ambos
cambios son el contrato de servicio de pantallas del enrutador, y
separarlos dejaria el enrutador a medio migrar con un defecto conocido.

Cobertura. El arranque suena una sola vez por ejecucion fria. Acceso y
cierre ya no pasan por el arranque. El marcador de juez queda verificado
por el video del autor y por la prueba de ancho estrecho; entrenador y
organizador por paridad si no hay cuentas de esos roles.

## Deudas de competidores, detectadas en el pase visual

Una, genero automatico. Verificar que la deteccion automatica del genero
funcione durante la creacion de competidores, porque el pase visual no la
ejercito y el dato de genero aparece en la tarjeta sin origen claro.

Dos, formulario duplicado y fuera de linea. Existen dos formularios de
competidor, uno con prefijo de catalogo dentro de la funcionalidad y otro
en hoja, y la pantalla llama al que no corresponde, porque el resto de la
app usa formulario en linea. Unificar en linea, retirar o reubicar el
duplicado, y corregir el prefijo que usurpa el espacio de nombres del
catalogo compartido, porque aero es de compartido y no de una feature.

Tres, selectores fuera del catalogo. Revisar que todos los selectores
provengan de la pieza compartida, porque el pase y el inventario sugieren
uso crudo en al menos un formulario de competidor.

Contexto del pase. El aviso visto en la captura, texto en ingles y texto
oscuro ilegible sobre fondo granate, es el SnackBar crudo previo a la
adopcion, no la pieza nueva, que pinta superficie inversa clara en oscuro
con icono y barra de acento. Sirve como evidencia de por que la adopcion
es obligatoria y no como fallo de la pieza, que aun no tenia consumidor.
Por eso la pieza se valida con un piloto: se adopta un sitio primero, se
pasa el ojo sobre ese, y se commitea pieza mas piloto juntos.

Mapeo de errores. El mensaje en ingles viene del backend y la app no debe
pasarlo por transparencia: debe mapearlo al catalogo en espanol. Eso
pertenece al frente de coherencia de mensajes, no a la adopcion del
aviso, y se declara aqui para no perderlo.

## Base de pruebas recalibrada a noventa y una, y deudas vistas en las piezas nuevas

Causa medida del salto de base. La expectativa de ochenta y nueve estaba
mal descompuesta: el toast roto no sumaba sus dos pruebas porque fallaba
la compilacion, asi que la cuenta real es ochenta y seis sin toast, mas
dos del toast corregido, mas dos del indicador, mas una de la hoja, o sea
noventa y uno. La base nueva es guarda dura en noventa y uno. Leccion
escrita: el conteo de pruebas se descompone por archivo antes de fijar
expectativa, no se suma a mano.

Documentacion al nacer, violada y corregida en el propio gesto. Las
piezas nuevas nacieron con siete miembros sin documentacion publica,
cinco en la hoja y dos en el indicador, que es la regla que el lead
acaba de adoptar. Contramedida: la puerta de cada gesto de catalogo
exige perimetro vacio, y esa guarda ya cazaria el descuido.

Doc que mentia sobre el codigo, corregida. El indicador afirmaba que el
fondo lineal se adapta al brillo, y el codigo usa fondo secundario fijo.
La doc fiel es fondo secundario fijo sin rama por brillo.

Deudas de descableado vistas en las piezas nuevas, declaradas con
consumidor. La hoja pinta blanco literal en claro y boton de cierre
crudo de Material. No se arreglan en este gesto para no mezclar
naturalezas: viajan al subfrente de descableado junto con la adopcion de
sus consumidores, donde el ojo en app real las valida.

Decision de gate de las piezas sin consumidor. El aviso, el indicador y
la hoja se validan en el subfrente de piezas por prueba de render a
ancho estrecho y puerta estatica. El ojo en app real viaja con el
subfrente de presentacion de competidores, donde nacen los consumidores
vivos, conforme a la estrategia de piloto acordada.

## Andamiaje de formulario y variante de marca suave en el catalogo

Regla nueva e inviolable de la casa, dictada por el autor. Toda cosa nueva
que se cree evita las deudas arrastradas. Si el cambio necesario resulta
grande, se habla y se decide, no se parchea en silencio.

Que nace. Seis tokens de marca suave por modo, la variante de boton que
los lee, y el andamiaje de formulario de pantalla completa con retorno
anclado arriba y cuerpo que crece y se desplaza por dentro. La superficie
y la sombra salen del tema, no de un ternario de brillo ni de negro
cableado, cumpliendo la regla nueva.

Numeros medidos. Texto profundo sobre fondo tenue claro 5.05, texto
fucsia puro sobre fondo tenue oscuro 5.02, bordes 1.38 y 1.35 declarados
decorativos en ambos modos. El umbral de componente es 3 con literal
entero porque el linter del repo exige entero, y el lead ordeno punto por
error sin cruzar la configuracion.

Costo aceptado y declarado. La superficie oscura del tema es 1A1A2E y la
de la tarjeta de seccion de la lista es 252525, asi que formulario y
lista divergen en oscuro hasta que se descablee la tarjeta de seccion.
Unificarla toca todas las secciones, es cambio grande, y por la regla
nueva se habla en el frente de tema en vez de arrastrar el ternario a la
pieza nueva.

Errores del lead cazados por el ojo del autor. El borde claro salio
verdoso por transponer canales al componer el treinta por ciento, y la
prueba de contraste no lo cazo porque tanto el valor roto como el
correcto reprueban el umbral de componente: el matiz lo cuida el ojo, no
la razon. El radio superior se perdia al desplazar porque el cuerpo pasa
por debajo del encabezado anclado y rellena los triangulos del radio; el
arreglo es recortar el viewport con radio solo arriba. El salto vertical
entre lista y formulario era de ocho pixeles por relleno superior
distinto. El hueco inferior va dentro del desplazamiento, como en la
lista, porque fuera recortaria el viewport y devolveria la caja cerrada.
El alto del encabezado se deriva de la dimension de control del catalogo
mas el relleno, sin numero magico.

Alcance del gesto. Errores 63, avisos 4, informaciones 685, perimetro
vacio y pruebas 97. Las 74 informaciones de la paleta son heredadas de
tokens sin documentacion y van al subfrente de documentacion, no aqui.

## Presentacion de competidores en linea y retiro de duplicados

Que se hace. El formulario de competidores deja la hoja modal y pasa a
pantalla en linea sobre el andamiaje del catalogo. Se retira el formulario
huerfano que usurpaba el prefijo del catalogo dentro de la funcionalidad
y la hoja que ya no se usa. Se adopta el aviso del catalogo con variantes
de exito, error y atencion en espanol, el selector del catalogo en el ano
academico y el indicador lineal en la carga.

Deteccion de sexo. Se activa con once digitos validos del carne y un
indicador distingue la seleccion automatica de la manual, de modo que la
eleccion del usuario no se sobrescribe al corregir el carne.

Geometria. Relleno exterior 16 arriba e igual que la lista, cero abajo
porque el hueco lo aporta el andamiaje dentro del desplazamiento. El pie
muestra solo crear y limpiar a ancho completo, sin cancelar duplicado,
porque el retorno anclado ya cubre esa devolucion.

Que NO se toca. El dialogo de confirmacion de borrado sigue crudo con
botones de Material, porque adoptarlo es descableado y no presentacion.
El mapeo del error del backend al catalogo en espanol sigue en el frente
de mensajes, asi que un fallo tecnico puede verse en ingles y queda
declarado.

Propuesta del autor aceptada para su subfrente. El retorno al principio
pertenece a las listas, no a los formularios, porque en las listas la
accion de crear y el encabezado viven arriba del contenido desplazable.
La pieza recibira el controlador que posee la seccion, aparecera pasado
un umbral sin tapar la barra inferior ni las acciones de la ultima
tarjeta, y reutilizara la variante de marca suave, porque un flotante con
degradado y el icono en blanco reprueba componente en el extremo violeta
con 2.02 medido.

Validacion. Errores 63, avisos 4, informaciones 685, perimetro vacio,
pruebas 97 y nueve rutas. Pase visual del autor aprobado.

## Control de retorno al principio y radio parametrizado del boton

Regreso al subfrente de piezas por retroalimentacion de la presentacion
de competidores. El inventario no tenia control de retorno al principio y
las listas lo necesitan, porque la accion de crear y el encabezado viven
arriba del contenido desplazable.

Que nace. El boton del catalogo parametriza su radio, que estaba escrito
a mano en tres sitios, con valor por defecto igual al historico para no
alterar consumidores. El control de retorno al principio recibe el
controlador que posee el consumidor, no lo crea ni lo libera, aparece
pasado un umbral, se oculta al volver arriba y bloquea el puntero
mientras esta oculto. Reutiliza la variante de marca suave ya verificada,
sin tokens nuevos, y fuerza el area de toque desde la dimension del
catalogo. Nace con prueba de ancho estrecho, de aparicion por umbral y de
vuelta al principio. El boton estrena suite propia con circulo a ancho
estrecho y etiqueta larga que salta de linea sin truncarse.

Criterio del autor sobre la posicion, que sustituye el tope del lead. La
tarjeta contiene el control por abajo, dentro del rango vertical que
alcanza, y por la derecha hay libertad: el control facilita la navegacion
y no compite con el contenido, asi que puede asomar fuera del borde
lateral. El lead habia inventado un tope de ocho pixeles desde una
suposicion estetica que el autor nunca declaro, y lo retira. La
documentacion del margen se escribe con el criterio y sin numeros, porque
un valor en la prosa miente en cuanto alguien lo mueve.

Deuda del catalogo declarada. El modo de solo icono del boton fija su
area minima en cuarenta y cuatro escrito a mano, por debajo del minimo
accesible de la casa. El control lo compensa pasando la dimension
explicita; el arreglo del boton toca todos los botones de solo icono y va
al subfrente de piezas muertas y descableado.

Costo retirado. El colchon inferior de ochenta y ocho que se puso para
que el control no tapara el menu de la ultima tarjeta se retiro por
decision del autor, que prefiere la lista con su relleno normal. El roce
con el menu queda vigilado por el ojo del autor, no por el analizador.

Validacion. Errores sesenta y tres, avisos cuatro, informaciones
seiscientas ochenta y cinco, perimetro vacio y pruebas ciento uno.

## Piloto del control de retorno en la lista de competidores

Que se hace. La seccion de competidores crea y libera su controlador de
desplazamiento, monta la lista y el control en una pila, y devuelve el
relleno de la lista a su valor normal en todos los lados. El control
queda apoyado sobre el relleno inferior de la tarjeta y asoma por la
derecha segun el criterio del autor.

Adopcion acotada. Solo la lista de competidores, como piloto. Equipos,
eventos y usuarios quedan para su propio gesto, porque cada seccion debe
crear y liberar su controlador y eso no se hace en lote sin medir.

Que NO se toca. El formulario de competidores, que ya usa el andamiaje.
El dialogo de borrado, que sigue crudo y va al subfrente de descableado.

Validacion. Errores sesenta y tres, avisos cuatro, informaciones
seiscientas ochenta y cinco, perimetro vacio, pruebas ciento uno y cinco
rutas. Pase visual del autor aprobado con el margen que el mismo fijo.

## Subfrente de retorno, eventos migra al andamiaje

Alcance corregido con medicion. El conteo de tres botones crudos estaba
inflado porque una coincidencia era la etiqueta por defecto del propio
andamiaje. Los sitios crudos reales eran dos, equipos y eventos. La vista
de acceso queda fuera porque no tiene lista a la que volver.

Que se hace en eventos. El formulario devuelve el andamiaje con el
retorno conectado a su parametro de cancelacion, y la seccion deja de
envolver el modo formulario y borra su cabecera cruda. El modo lista
queda intacto.

Parametro muerto resucitado. La cancelacion estaba declarada en los dos
formularios y no se usaba dentro de ninguno. Conectarla al retorno del
andamiaje le da consumidor real y adelanta trabajo del subfrente de
piezas muertas.

Que NO se toca. El aviso crudo de exito de la seccion y el indicador
lineal crudo del formulario se conservan porque adoptarlos es
descableado. La tarjeta de seccion de eventos usa relleno por defecto de
veinte mientras equipos y competidores usan veinticuatro, diferencia
declarada para el frente de tema.

Deuda heredada medida, no introducida. En HEAD el formulario ya tenia
seis errores y cero avisos, y tras el gesto sigue igual. Sus reglas son
capturas sin tipo, futuros descartados e inferencia de la hoja modal,
todas en codigo no tocado. Son reglas de lint escaladas de severidad en
la configuracion del analizador, no errores del compilador, y por eso la
app compila y las pruebas pasan con ese tablero.

Reflujo del formateador declarado con magnitud. Las informaciones bajan
de seiscientas ochenta y cinco a seiscientas sesenta y tres, veintidos
menos: veintiuno en el formulario por reflujo del formateador sobre un
archivo heredado sin formatear, y uno en la seccion por la cabecera
cruda borrada.

Instrumento corregido tres veces. El campo de regla del JSON es una
cadena y no un objeto, y por eso las agrupaciones por regla salieron
vacias varios turnos. Una corrida devolvio el conteo duplicado, con cada
diagnostico dos veces y los totales al doble exacto, mientras la
medicion de HEAD en el mismo bloque salio simple; la corrida siguiente
dio crudo igual a únicos y una sola ruta, asi que fue transitorio y se
conserva la deduplicacion como seguro. Y una funcion que imprimia y
devolvia a la vez hizo que PowerShell fundiera el texto impreso en la
variable de retorno, de modo que la guarda comparo una cadena contra
cero y bloqueo sin causa. Regla nueva del instrumento: ninguna funcion
de medida imprime y devuelve a la vez; el reparto se calcula en linea
con variables escalares.

Guarda corregida. Para archivos heredados la guarda compara por archivo
contra HEAD en errores y avisos, no exige cero absoluto, porque eso
bloquearia por deuda ajena al gesto.

Validacion. Errores sesenta y tres, avisos cuatro, informaciones
seiscientas sesenta y tres, pruebas ciento uno, y pase visual del autor
aprobado en claro y oscuro con retorno fijo y cuerpo desplazable.

## Subfrente de retorno, equipos migra al andamiaje

Cierra el subfrente de retorno en sus dos secciones, eventos y equipos.
La vista de acceso queda fuera porque no tiene lista a la que volver.

Que se hace en equipos. El formulario devuelve el andamiaje con el
retorno conectado a su cancelacion, que estaba declarada y sin uso. La
seccion borra su cabecera cruda, deja de envolver el modo formulario y
separa las dos ramas.

Correcciones de higiene cazadas al leer. La cabecera de ruta mentia,
decia views de sections y el archivo vive en views, vicio ya registrado,
corregido en el mismo gesto. El relleno de la lista usaba vertical ocho
mientras el formulario quedaria en dieciseis, el mismo salto de ocho
pixeles corregido en competidores, unificado a dieciseis. La clave de
valor ligada al modo existia para reiniciar el desplazamiento al cambiar
de rama, y con las ramas separadas el desmontaje ya lo hace, retirada
por redundante.

Reflujo medido en cero. A diferencia de eventos, el formulario de equipos
no arrastraba informaciones heredadas, la medicion previa y actual dan
cero en las dos rutas, delta cero. No hay reflujo que declarar porque no
habia lineas heredadas sin formatear que tocar.

Que NO se toca. Los dos avisos crudos del formulario, el indicador lineal
crudo y el gris cableado de la Universidad y la Facultad se conservan
porque adoptarlos es descableado. La tarjeta de seccion de equipos ya
usa relleno veinticuatro, coherente con competidores.

Validacion. Errores sesenta y tres, avisos cuatro, informaciones
seiscientas sesenta y tres, pruebas ciento uno, y pase visual del autor
aprobado en claro y oscuro.

## Extension y purga de la hoja modal en el catalogo

Regla inviolable del autor aplicada. Lo nuevo no arrastra deudas. El fondo
ternario de brillo de AeroSheet se purga a colorScheme.surface en el mismo
gesto que le da capacidad, no se pospone a descableado. El docstring previo
declaraba ese fondo como deuda a adoptar en descableado, lo cual violaba la
regla porque el fondo sale del esquema de tema y es purgable en el gesto.

Distincion registrada entre deuda purgable y primitiva necesaria. Deuda
purgable: fondo y textos ambientales, salen del esquema de tema. Primitiva
necesaria conservada a proposito: blanco del titulo, subtitulo y cierre en
modo degradado, porque es texto sobre superficie fija de marca y
descablearlo lo vuelve ilegible, e IconButton de cierre en modo plano,
porque el catalogo no provee pieza de cierre y es primitiva de Material sin
equivalente.

Correcciones de caparazon dictadas por el codigo de las seis hojas vivas,
no por gusto: radio superior 20 a 24, cuerpo suelto Flexible a Expanded
cenido, relleno de raiz eliminado para que cada seccion se auto rellene. La
pieza nacio con cero consumidores y por eso su caparazon nunca se valido
contra las hojas que prometia absorber.

Parametros nuevos opcionales con default que preservan la ruta plana:
subtitulo, bandera de degradado, alto maximo. La prueba propia de la pieza
sigue verde, lo que demuestra que las correcciones de caparazon no rompen
el contrato.

Limitacion del instrumento declarada como deuda de proceso: los mensajes de
commit y los anexos a esta bitacora viajan en ASCII porque el pegado en
consola PowerShell corrompe UTF-8 sin BOM. El codigo Dart, editado en VS
Code, si lleva tildes. La normalizacion de tildes en esta bitacora, en el
plan y en los comentarios heredados es F1.2.

## Piloto de la hoja modal como primer consumidor vivo, cierra F1.1

Hallazgo de proceso. AeroSheet se construyo en el vacio en 1.1 y su
caparazon (radio 20, Flexible suelto, relleno de raiz, sin degradado ni
subtitulo) no coincidia con ninguna de las seis hojas vivas que el criterio
del plan decia que absorberia. La practica de probar al nacer se adopto
tarde, justo al chocar con el boton de regresar, y la hoja es la unica pieza
que quedo sin piloto por ese retraso. El piloto en team_competitors_sheet es
lo que por fin valida el caparazon y cierra el residual unico de F1.1.

Deuda del consumidor NO introducida. team_competitors_sheet arrastra
ternario de brillo en el helper (cardDark frente a grey shade50),
CircularProgressIndicator crudo e icono Colors.grey. Nada de eso se toca en
este gesto; va a descableado funcional. La pieza ya esta purgada; el
consumidor no.

Retraccion con dato. La alarma de base inestable del intento anterior (807
informaciones y 5 avisos en HEAD) era artefacto de un stash con una linea de
espacio al final, no deuda real. Con stash limpio, HEAD mide 63, 4 y 663,
identico a DESPUES. El instrumento (stash mas top por archivo) lo resolvió
con numero, no con suposicion. Regla del instrumento reforzada: no afirmar
estabilidad de base sin medirla con stash limpio y top por archivo.

Superficie unificada. El cuerpo de la hoja en oscuro pasa de 252525 a
1A1A2E, coincidiendo con la superficie de los formularios del andamiaje. La
divergencia de superficie en oscuro queda cerrada tambien para las hojas, no
solo para los formularios.

## F1.2 a, app colors documentado con los doce candidatos conservados

Naturaleza documental, verificada por número sin ojo, conforme a la regla
del plan de que los frentes de forma se cierran por conteo.

Qué se hace. app_colors pasa a cero informaciones de documentación pública.
Los setenta y cuatro tokens reciben docstring público en español con tildes,
sin guion medio ni raya y líneas de máximo ochenta columnas, conforme a
Idioma de la App. La cabecera de clase declara la verdad estructural:
convivencia de dos sistemas de color, duplicación de valor, colisión de rol
de 0xFF252525 y desalineación de superficie heredada frente al esquema, y
manda la realineación al frente de descableado interno de tema, no a
documentar. glowFuchsia y glowViolet declaran el consumo interno vía
getGlowGradient que el conteo de referencias externas subestima.

Corrección de justificación del retiro. La afirmación previa de que el tema
no cablea los doce no equivale a que la app no pueda usarlos. La verdad
medida es doble: el esquema de Material 3 ya cubre los diez roles
(accent sobre surfaceContainerHighest, accentForeground sobre
onSurfaceVariant, cardForeground sobre onSurface, destructiveForeground
sobre onError, ring sobre outline y la marca fucsia del foco), y los dos
restantes son duplicados de marca sin uso real (glowPink repite el hex de
coral y getGlowGradient no lo lee, midnight repite backgroundSecondary).
Sumado a la norma de la guía de que superficies y textos salen del esquema
y no de constantes cableadas, los doce son redundantes por diseño, no por
descuido del tema.

Decisión de no borrar en este gesto. El autor ya pegó la documentación, así
que borrar los doce ahora eliminaría doce docstrings recién escritos,
trabajo desperdiciado que la regla de costo de la casa condena. Los doce
quedan en disco con su docstring fiel de candidato a retiro, y el retiro
ordenado con grep de consumidores vacío viaja al frente de piezas muertas,
donde se trata con contexto de catálogo y no a golpe de micro gesto.

Contramedida de instrumento aplicada. La consola se configura en UTF-8
dentro del bloque antes de emitir tildes, lo que retira la deuda de proceso
de ASCII: mensajes de commit y anexos de bitácora viajan con tildes. Regla
adoptada: todo bloque que emita o lea tildes establece encoding primero,
para ser autocontenido en terminal nueva.

Validación. Errores sesenta y tres, avisos cuatro, informaciones
quinientas ochenta y nueve, app_colors en cero documentación pública,
shared en cero, pruebas ciento una, lista blanca de dos rutas.

## F1.3 gesto A, API muerta del botón y del avatar retirada

Dos falsos positivos del instrumento, cazados por sitio y no por conteo. El
conteo de un consumidor de isRequired eran dos líneas comentadas del
formulario de evento, y las dos de imagen eran DecorationImage y AssetImage
del fondo del acceso, una API ajena que mi patrón tragó. Los grafos externos
estaban vacíos de verdad y el retiro era limpio. Regla reforzada: el conteo
sin sitio no decide nada, el sitio decide.

Qué se retira. El marcador isRequired del botón y la imagen reservada del
avatar, ambos declarados y sin efecto en el render, con grafo vacío en todo
el árbol tras el retiro. El borde fucsia de la variante primaria, que se
calculaba y nunca se pintaba porque la primaria siempre lleva degradado y
el render fija el lado en ninguno. Las dos líneas comentadas del formulario
de evento que apuntaban a la API retirada.

Decisión del autor sobre la imagen. Se retira ahora y la capacidad se
extiende con el consumidor delante cuando el perfil la requiera, porque la
forma real vendrá de un campo de archivo de PocketBase con resolución,
carga, reserva y caché. Conservar un String que nunca se renderizó es la
misma conjetura nacida en el vacío que obligó a reescribir el caparazón de
la hoja modal.

Errores del lead corregidos en el propio gesto. El recorte de la rama con
degradado quedó cableado en diez cuando parametrice el radio, bomba latente
para cualquier botón circular con degradado, corregido. El docstring de la
variante de marca suave afirmaba que en claro no llegaba al umbral y que
oscuro estaba por medir, cuando ya se midieron cinco coma cero cinco y
cinco coma cero dos y ambos pasan, corregido.

Décima corrección de instrumento, regresión de regla propia. Había escrito
que ninguna función de medida imprime y devuelve a la vez, y en el bloque
siguiente metí la impresión del crudo contra único dentro de la función de
medición, de modo que la cadena se fundió en el arreglo, el lector de rutas
reventó con nulo y la autoconsistencia dio falso. La medición vuelve a ir en
línea y se filtra todo diagnóstico sin ubicación.

Aplazamiento con costo declarado. La simplificación de la entrada a sin
estado se aplaza a F2.2, porque ese frente le añade nodo de foco y rastreo
del primer desenfoque con mecanismo ya conocido, y convertirla ahora y
devolverle estado después es trabajo doble y decidir la API dos veces.

Hallazgo para el frente de tema. En la variante primaria no solo se
descarta el borde, también el fondo y el texto, porque con degradado el
fondo se fuerza a transparente y el texto a blanco. Retirarlos dejaría
huérfanos a los tokens de texto sobre primario, y eso es realineación de
paleta, no pieza muerta.

Enmienda del plan corregida con dato. El inventario mide treinta y una
coincidencias de paleta de Material en shared: doce de deuda cromática
real, rojo y verde semánticos del diálogo, seis grises de insignia, selector
y esqueleto, y cuatro sombras con negro, más dos ternarios de superficie con
blanco literal, y diecisiete primitivas legítimas de transparente y blanco
sobre degradado fijo de marca. La afirmación previa del lead de que shared
estaba limpio era falsa, y la cláusula de Material del plan se amplía a
shared y al tema, no se mueve, porque moverla habría borrado un frente real.

Validación. Errores sesenta y tres, avisos cuatro, informaciones quinientas
ochenta y nueve, pruebas ciento uno, grafos de isRequired e imageUrl en cero
en todo el árbol, y lista blanca de cuatro rutas.

## F1.3 gesto B, los doce tokens sin consumidor retirados y sus citas reconciliadas

Qué se retira. Los doce espejos de shadcn/ui que el esquema nunca cableó,
más los dos duplicados de marca sin uso. Grafo vacío medido en cuatro
dimensiones: referencias directas en lib, referencias en test, imports con
show o as que cambiarían el prefijo, y uso interno real del catálogo
descontando declaración y comentario. El control positivo del filtro fueron
los dos extremos del degradado, que sí se consumen por dentro.

Por qué son redundantes por diseño y no por descuido. El esquema de
Material 3 ya cubre sus roles: acento sobre surfaceContainerHighest, texto
de acento sobre onSurfaceVariant, texto de tarjeta sobre onSurface, texto
destructivo sobre onError, y anillo de foco sobre outline más la marca del
borde enfocado. Y la norma de la guía manda que superficies y textos salgan
del esquema, no de constantes cableadas, así que cablearlos en una vista
estaría prohibido. Los dos de marca duplicaban hex de coral y de
backgroundSecondary y el degradado no los lee.

Reconciliación, que era el trabajo real. El retiro no era borrar doce
líneas: los doce estaban citados por nombre en la cabecera de clase, en los
comentarios de sección y en los docstrings de tokens supervivientes. Borrar
sin reconciliar habría dejado el catálogo afirmando que comparte hex con
tokens inexistentes, el mismo vicio de documentación que miente que ya
pagamos con la guía vieja. La evidencia de que no quedó ninguna cita
huérfana es la guarda en cero, no un conteo escrito a mano.

Correcciones de fidelidad aprovechando la edición. El inventario de
0xFFFAFAFA omitía secondaryForegroundDark, así que la documentación ya era
inexacta antes del retiro. Los comentarios de sección de claro y oscuro
mezclaban doble y triple barra a mitad de bloque, dejando documentación
colgante que no pertenece a ningún miembro, normalizados a doble barra. Los
conteos escritos como cifra en la prosa se sustituyen por los nombres,
porque un conteo en prosa miente en cuanto alguien mueve un token, la misma
lección que aplicamos al margen del control de retorno.

Registro histórico conservado a propósito. La cabecera de clase nombra los
doce retirados para que no se reañadan sin consumidor delante. Esa mención
es legítima y la guarda la permite.

Undécima corrección de instrumento. La guarda de citas huérfanas
contradecía la regla que yo mismo había declarado en el mismo mensaje: dije
que las menciones en prosa del registro histórico se permiten, y luego
implementé el filtro como cualquier línea de documentación que nombre a los
doce, sin distinguir el docstring de clase del docstring de miembro. Bloqueó
mi propio registro intencional. La guarda correcta distingue por posición:
lo que precede a la declaración de clase es docstring de clase y se permite,
lo posterior son docstrings de miembro y comentarios de sección y ahí una
mención sí es cita huérfana.

Aritmética declarada. Las informaciones se quedan en quinientas ochenta y
nueve y no bajan, porque los doce ya estaban documentados y retirar miembros
documentados no quita diagnósticos. Quien espere una bajada de doce está
repitiendo el cálculo que hice antes de que el autor pegara la documentación.

Validación. Errores sesenta y tres, avisos cuatro, informaciones quinientas
ochenta y nueve, documentación pública de la paleta en cero, declaraciones y
referencias de los doce en cero, citas huérfanas en cero, pruebas ciento uno
y lista blanca de dos rutas.

## F1.4 subgesto uno, el esquema del tema sale del catalogo

Que se hace. Nacen seis tokens de rol del esquema, documentados y con
consumidor en el mismo gesto, porque nacer sin consumidor seria crear API
muerta, que es lo que acabamos de retirar. El esquema del tema deja de
cablear literales y de tomar valores de la paleta de Material, y referencia
el catalogo. Guardas medidas: cero literales hex y cero Material en el tema.

Alcance visual exacto, declarado antes del ojo. De los once valores que el
tema cableaba, nueve conservan el mismo hex y solo cambia la fuente. Los
dos unicos cambios de valor son el contenedor de superficie en claro, que
pasa de FAFAFA a ECECF0 por decision del autor y sube la separacion contra
el fondo de 1.044 a 1.178, y el texto de superficie en oscuro, que pasa de
blanco puro a FAFAFA con contraste 16.34 frente a 17.06, diferencia
imperceptible que unifica catalogo y esquema en un solo token.

Decision de rol registrada. El contenedor de superficie en claro comparte
hex con la superficie tenue de control y se mantiene como token aparte,
porque reutilizarlo seria desajuste de rol: contenedor elevado frente a
fondo de control.

Deuda del primario clasificada con el peso medido. La etiqueta grande del
catalogo tipografico es Manrope a catorce pixeles con peso seiscientos, que
no es negrita ni tamano grande para WCAG, asi que el umbral es cuatro coma
cinco y el texto blanco sobre el extremo fucsia del degradado, medido en
tres coma catorce, reprueba. La deuda deja de estar pendiente de
clasificacion y pasa a decision de estilo del autor en frente propio.

Medicion del contraste de las vias, para decidir con numero. Texto oscuro
252525 sobre fucsia da cuatro coma ochenta y nueve y pasa, pero sobre
violeta da dos coma cincuenta y nueve y reprueba. Blanco pasa en violeta
con cinco coma noventa y tres y reprueba en fucsia. Ningun color de texto
unico pasa en los dos extremos, porque el degradado cruza de luminancia
0.285 a 0.127. Las vias son subir el texto a tamano grande real, oscurecer
el extremo fucsia de marca, o velar la franja del texto.

Estado de F1.4 declarado sin inflar. Este subgesto cumple la parte del
tema del primer criterio. Quedan pendientes el Material de shared y de
core y theme, el borde fucsia del boton elevado a nivel de tema, el
alineado de relleno y radio de la entrada, la tipografia cruda del selector
de tema con sus pares duplicados, el cuarenta y cuatro del modo solo icono,
y el ternario de la tarjeta de seccion.

Validacion. Errores sesenta y tres, avisos cuatro, informaciones quinientas
ochenta y nueve, pruebas ciento uno, cero literales hex y cero Material en
el tema, y pase visual del autor aprobado.

## G1 AeroMenu nacido con piloto y prueba

Que nace. AeroMenu y AeroMenuItem en el catalogo, con documentacion publica
completa y dos pruebas, ancho estrecho y apertura con devolucion del valor.
La pieza delega el anclaje y la accesibilidad en el boton de menu de
Material y aporta solo la apariencia de la casa, porque los overlays hechos
a mano fugan su entrada al desmontar, defecto medido en el borrador de
popover que se descarto.

Piloto en el mismo gesto. La tarjeta de competidor sustituye su boton de
menu crudo por la pieza, con editar en acento de marca y eliminar en rojo
de esquema. Es el primer consumidor vivo, y con el se valido el ojo en
claro y oscuro sobre el menu abierto.

Consumidores pendientes de adopcion masiva. El selector de tema del acceso
y el de configuracion siguen con boton de menu crudo, y se migran en el
frente de adopcion, no aqui.

Validacion. Perimetro en cero, pruebas de 101 a 103, globales sin movimiento
en 58, 3 y 575, y pase visual del autor aprobado.

## G2 colapsable, estado sin filtro alcanzable y cura de la trampa de nulidad

Qué nace. AeroCollapsible en el catálogo, controlada y sin superficie
propia, con animación de tamaño en vez del truco de altura nula que traía
el borrador. Piloto en el filtro de fecha de eventos con tres pruebas de
pieza.

Defecto de producto curado. El estado sin filtro de fecha no era
alcanzable tocando la barra: la ficha Todas le dio un sitio visible y el
botón de limpiar se retiró porque su rol lo asume esa ficha.

Causa raíz medida en el archivo. El clearDateFilter del notificador
combinado era una llamada a copyWith sin argumentos, y como ambos
parámetros caen en el operador de coalescencia sobre el propio campo, el
método reasignaba una copia idéntica del estado. Los preajustes con rango
no nulo sí funcionaban, patrón que delataba la trampa. La cura es un
método de copia con nulidad expresa más una prueba de notificador que
fija un rango, lo limpia y afirma nulidad.

Atribución cerrada por regla y conteo. La comparación de diagnósticos
entre la base publicada y el árbol actual se hace por multiconjunto de
reglas, invariante a desplazamientos de línea. Con ella ninguna regla
crece y las cuatro informaciones de línea larga del proveedor desaparecen
por plegado del formateador, que es el menos cuatro real del archivo y
parte del menos dieciocho global acumulado de todos los gestos.

Corrección de instrumento número doce. Una guarda previa comparaba
diagnósticos por regla y línea, y bajo cualquier edición que mueve líneas
eso fabrica retirados y nuevos falsos; toda diferencia de diagnósticos se
compara desde ahora por regla y conteo, nunca por posición.

Estado duplicado medido y aparcado. El archivo del filtro alberga tres
fuentes de verdad; el grafo muestra que los seis nombres de las dos
sobrantes y de sus ayudantes solo aparecen dentro del propio archivo, así
que están muertos frente a la interfaz y su retiro va al residual de
piezas muertas con commit aparte.

Errata de historia publicada, registrada y no reescrita. Los dos commits
de G1 llevan mensaje y registro en ASCII sin tildes aunque el mecanismo
UTF-8 sin BOM estaba comprobado desde el commit de la paleta. La causa es
mi disciplina al redactar, no la herramienta. La regla de la casa prohíbe
reescribir historia publicada, así que queda como errata. Contramedida
mecánica: todo bloque de commit lee de vuelta el mensaje y bloquea si no
encuentra ninguna tilde o eñe.

Validación. Errores 58, avisos 3, informaciones 571, ninguna regla de
análisis crecida frente a la base, perímetro de errores y avisos del
proveedor en cero, pruebas 108, y pase visual del autor aprobado sobre el
viaje de la ficha Todas en ambos modos.

## G3 campos de fecha y hora con piloto en el formulario de eventos

Qué nace. AeroDateField y AeroTimeField en el catálogo, sin estado porque
el valor lo posee el consumidor, con altura mínima de control, relleno
horizontal dieciséis y vertical doce, radio diez y el par semántico de
tokens de relleno de entrada, para que el formulario mixto se vea
uniforme. Seis pruebas de presentación y ancho estrecho.

Decisión del autor registrada. Los campos y sus selectores se ven con el
color natural del formulario, sin fucsia de adorno. El icono sale del
esquema en variante y el selector hereda el tema sin primario de marca
inyectado, porque el blanco sobre fucsia reprueba el umbral de texto
pequeño con 3.14 medido y una pieza nueva no arrastra esa deuda.

Deuda declarada con causa medida. La esfera del selector de hora sigue el
formato de la localidad y en español es de veinticuatro horas. La bandera
alwaysUse24HourFormat del MediaQuery solo puede forzar veinticuatro,
nunca doce, así que el envoltorio que probamos era inútil y se retiró en
vez de dejar código que promete lo que no hace. Forzar doce exige o una
localización de Material propia que devuelva formato de doce horas
conservando los textos en español, o un selector de hora del catálogo.
Se resuelve en la limpieza del formulario de eventos.

Lección de instrumento. La prueba que añadimos para vigilar la esfera
daba verde porque corría con localizaciones por defecto en inglés, cuyo
formato ya es de doce horas, o sea validaba una localidad distinta de la
de producción. Se retiró, y la guarda que resuelva la deuda debe bombear
con localizaciones en español.

Ganancia atribuida. Al retirar los dos métodos de selección y el formateo
suelto del formulario se fue con ellos un error heredado y una
información: globales de 58 a 57 errores y de 571 a 570 informaciones, y
el formulario de 6 a 5 errores y de 13 a 12 informaciones.

Validación. Errores 57, avisos 3, informaciones 570, perímetro de las
piezas en cero diagnósticos de cualquier severidad, formulario con cinco
errores heredados y cero avisos, pruebas 114 y pase visual del autor
aprobado.

## G4 campo de rango como pieza y el filtro de eventos sin superficies duplicadas

Qué nace. AeroDateRangeField en el catálogo, disparador y resumen a la
vez, con presentación de día y mes abreviado en español y valor de rango
completo con horas, que es lo que el consumidor compara y almacena. Tres
pruebas que declaran la localidad que la pieza usa, aplicando al revés la
lección de la prueba ciega de G3.

Qué se retira del piloto. La ficha Personalizado de la barra, el
contenedor de resumen del rango, el método del selector y el formateo
suelto, porque el campo asume disparador y resumen y mantener las dos
superficies era duplicar un mismo dato. La barra queda con cuatro
preajustes y el campo debajo, siempre visible.

Representación honesta del rango fuera de preajuste. Cuando el rango
elegido no coincide con ningún preajuste, la barra no marca ninguna ficha,
con índice menos uno, y el campo lo resume. Antes ese estado se
representaba con una ficha Personalizado que no era un preajuste.

Validación. Errores 57, avisos 3, informaciones 570, perímetro de la pieza
en cero diagnósticos, lista sin errores ni avisos, los cinco nombres
retirados en cero incluido el import asíncrono, pruebas 117 y pase visual
del autor aprobado en claro y oscuro.

## Retiro dirigido del selector de fecha viejo de eventos

Qué se retira. El archivo del selector de fecha viejo de eventos, con sus
tres nombres públicos: la función de ayuda, el campo y el rango. El grafo
de los tres y de la ruta de import dio cero coincidencias fuera del
propio archivo, así que estaba muerto frente a la aplicación.

Por qué no era solo código muerto. Construía un esquema de color a mano
con ocho roles e inyectaba fucsia con blanco, o sea una segunda fuente de
verdad del tema de los selectores, justo lo que los campos de fecha y de
rango del catálogo vinieron a sustituir.

Naturaleza del gesto. Retiro dirigido justificado por el reemplazo, no
parte del barrido residual general, que sigue aparcado por decisión del
autor hasta terminar la creación de piezas.

Ganancia medida. Informaciones de 570 a 552, o sea dieciocho diagnósticos
menos, con errores en 57, avisos en 3 y pruebas en 117 sin cambio, lo que
prueba que ninguna prueba consumía el archivo.

## G5 conmutador segmentado con variante obligatoria y dos pilotos

Qué nace. AeroSegmentedControl en el catálogo, controlado, con segmentos
de ancho igual sin desplazamiento, altura de control de cuarenta y ocho,
borde exterior y divisores entre inactivos. La devolución entrega el
índice tocado sin alternar a ciegas, y el acceso gana el guard de no
alternar al tocar la pestaña ya activa.

Variante obligatoria y por qué. El tratamiento neutral solo sirve sobre un
contenedor de rol alto, porque su activo es la superficie del esquema y
sobre la tarjeta del acceso se camufla, defecto que el ojo del autor midió
en pantalla. Un valor por defecto escondería esa precondición, así que la
variante se exige. Acceso en marca, configuración en neutral.

Texto del activo de marca, con número. Tinta profunda del catálogo sobre
fucsia da 6.55 y pasa; el blanco da 3.14 y reprueba el umbral de texto
pequeño. Dos guardas de prueba afirman ambas cosas, así que nadie puede
volver al blanco sin romper el suite.

Gradiente estudiado y no elegido. El gradiente natural de la casa, fucsia
a violeta, no admite texto único: la tinta cae a 3.47 en el extremo
violeta y el blanco a 3.14 en el fucsia. El gradiente fucsia a coral sí
admite tinta en todo el recorrido, con mínimo 5.34. El autor decidió dejar
los colores como están.

Correcciones de instrumento. Una puerta imprimía solo el conteo y el
booleano, así que un bloqueo llegaba sin causa; ahora imprime el nombre y
el detalle de cada fallo. Y una guarda antigua prohibía la fucsia en
cualquier segmento, lo que dejó el suite rojo al nacer la variante de
marca; se sustituyó por las guardas de contraste.

Validación. Errores 57, avisos 3, informaciones 552, perímetro de la pieza
en cero, pruebas 123 con el booleano en verdadero, y pase visual del autor
aprobado en claro y oscuro sobre los dos conmutadores.

## RoleBadge y la cura del camuflaje de la variante secundaria

Qué nace. RoleBadge en la funcionalidad de autenticación, con derivación
opaca del par de identidad y tres pruebas que recorren los dieciocho
acentos de rol en ambos modos. La fuente de verdad de la identidad sigue
siendo el helper de rol del tema; la pieza solo deriva el par legible.

Defecto curado en pieza compartida. La variante secundaria de la insignia
rellenaba con el contenedor alto del esquema, que es el rol de las tarjetas
de usuario y de competidor, así que el estado inactivo se camuflaba sobre
su propio fondo y su borde al treinta por ciento no lo delimitaba. Ahora
rellena con la superficie del esquema, separación medida de 1.292 en claro
y 1.389 en oscuro contra el contenedor alto, y su borde va a opacidad
plena con el rol de borde. Nace una guarda que afirma que el relleno de la
secundaria no coincide con el contenedor alto en ningún modo.

Frente de creación cerrado. Con este gesto quedan nacidos y pilotados el
menú, el colapsable, los campos de fecha, hora y rango, el conmutador
segmentado y la insignia de rol. Lo que decidimos no crear sigue sin
crearse con su razón: popover sin consumidor y con fuga de overlay, tabla
y paginación sin superficie, búsqueda cubierta por la entrada, interruptor
retirado, calendario que reintroduciría la biblioteca de fuentes retirada,
y cajón lateral con un solo consumidor conocido y sin grafo de patrones.

Validación. Errores 57, avisos 3, informaciones 552, perímetro de las
piezas en cero, pruebas 128 con el booleano en verdadero, y pase visual del
autor aprobado sobre usuarios y competidores en claro y oscuro.

## Censo de deuda como guarda general del descableado y la adopción

Qué nace. Una prueba de censo que recorre todo el árbol con los mismos
patrones de la auditoría y afirma que ninguna familia de deuda supera la
base medida al cerrar el frente de creación: un hex fuera de la paleta,
treinta y uno de Material no primitivo y setenta y cinco crudos de widget.
Cada frente de adopción actualiza su base al cerrar, de modo que la deuda
solo puede bajar; si alguien la sube, el suite lo caza en verde.

Exclusiones por naturaleza, no por conveniencia. La paleta queda fuera del
conteo de hex porque es la casa de los hex, y las piezas del catálogo
quedan fuera del conteo crudo porque delegan en Material a propósito: el
menú en el botón de menú, la hoja en el modal nativo, la entrada en el
campo de texto. Contarlas sería contar arquitectura como deuda.

Corrección de instrumento. La primera versión de la prueba comparaba rutas
con barra normal mientras Windows devuelve barra invertida, así que la
exclusión del catálogo no coincidía con nada y las veinte delegaciones
internas de las piezas entraban al conteo como deuda falsa. La prueba
normaliza el separador antes de excluir, y funciona igual en Windows y en
Linux.

Validación. El censo impreso coincide con el desglose por archivo de
PowerShell en uno, treinta y uno y setenta y cinco; errores 57, avisos 3,
informaciones 552, perímetro de la prueba en cero y 129 pruebas con el
booleano en verdadero.

## F-AD1 hojas y selectores adoptan el catálogo, censo a sesenta y tres

Qué migra. Las tres hojas de selección pasan a AeroSheet: el selector de
competidores, que además se renombra de modal a hoja porque es una hoja y
el nombre mentía, el selector de juez y el selector de equipos. Veintidós
adopciones en total: tres AeroSheet, tres AeroAvatar, cinco AeroEmptyState,
seis AeroSkeleton y cinco AeroButton. Los ocho patrones crudos de esas
hojas quedan en cero: Card, ListTile, CircleAvatar, DraggableScrollableSheet,
showModalBottomSheet, CircularProgressIndicator, ElevatedButton y TextButton.

Propagación y ajuste declarado en team_form. El archivo lleva dos
naturalezas porque el renombrado del selector obliga a actualizar su
consumidor, y el pase visual pidió que el disparador del selector pase a
variante contorno sin degradado, ya que en la pieza el degradado tiene
precedencia sobre la variante y la línea sola no se vería. Los commits por
ruta son por archivo completo, así que ambas viajan juntas y declaradas en
vez de partir el archivo por parches.

Base del censo actualizada al cerrar el frente, conforme a la regla de que
cada frente actualiza su base: de setenta y cinco a sesenta y tres crudos,
que son exactamente los doce que tenían las tres hojas migradas.

Ganancia medida. Informaciones globales de 552 a 517, porque las hojas
arrastraban miembros públicos sin documentar que se fueron con la
reescritura. Errores y avisos clavados en 57 y 3.

Validación. Puerta con perímetro en cero, censo impreso en uno, treinta y
uno y sesenta y tres, pruebas 129 con el booleano en verdadero, y pase
visual del autor aprobado en claro y oscuro sobre las tres hojas y el
formulario de equipo.

## F-AD2 formularios de evento y equipo adoptan el catalogo, censo a 45

Que migra. Los dos formularios mas densos del arbol. Nueve familias crudas
a cero en ambos: Card, ListTile, CircleAvatar, CircularProgressIndicator,
LinearProgressIndicator, ScaffoldMessenger, ElevatedButton, TextButton e
IconButton. Adopcion del catalogo: AeroToast en los avisos, AeroSkeleton en
las cargas de jueces y entrenadores, AeroButton con iconOnly y variante ghost
en los cierres de chip, y los colores cableados de team_form a roles del
esquema.

Bug de Riverpod curado, no solo descableado. El formulario de evento usaba
ref.watch fuera de build en dos metodos, que es un defecto de estado y no un
olor. Se cura pasando el asincrono de jueces por parametro desde build a
_buildJudgeSelector y usando ref.read en _showJudgeSelector. La guarda
estructural corta el archivo por rango de metodo y lee sobre texto unido,
porque el formateador parte ref y .read en renglones distintos y una lectura
linea a linea daria falso negativo.

Vehiculo de hoja excluido del censo por regla, no por conveniencia. El
vehiculo de una hoja no es deuda, lo es su contenido. DraggableScrollableSheet
nunca conto por esa regla, y showModalBottomSheet se excluye ahora alineando
el patron con la regla ya implicita. Una hoja abierta por el vehiculo nativo
que por dentro es AeroSheet no debe contarse como crudo, y una hoja hecha a
mano sigue cazandose por su Card, ListTile o CircularProgressIndicator
interno. Salvaguarda medida: cuatro crudos reclasificados, no borrados.

Degradacion declarada. El SnackBar de error post submit llevaba accion
Reintentar y AeroToast no provee accion, asi que el reintento queda como
tocar Crear de nuevo. Anadir accion a la pieza es crear pieza, fuera de F-AD2.

Ganancia atribuida. Errores globales de 57 a 52 porque la reescritura limpia
de los dos formularios se llevo cinco errores heredados de codigo no tocado.
Informaciones de 517 a 505 por doce documentaciones faltantes que se fueron
con la reescritura. Los dos formularios quedan en cero errores y cero avisos,
que es la invariant honesta detras de la caida global.

Validacion. Puerta con guarda estructural de Riverpod en verde, censo impreso
en uno, veintisiete y cuarenta y cinco, pruebas 129 con booleano verdadero,
indice coincidente con las tres rutas, y pase visual del autor aprobado en el
video sobre los dos formularios en claro y oscuro.

## F-AD1b las cuatro hojas de seleccion se unifican a gradiente y 0.95, censo a 40

Que unifica. Las cuatro hojas de seleccion quedan identicas: competidores,
entrenador, juez y equipos, todas con headerGradient verdadero y todas con
maxHeight de 0.95. El entrenador se renombra de modal a hoja con el refactor
del editor y se migra a AeroSheet con AeroAvatar de dos iniciales,
AeroSkeleton en carga, AeroEmptyState en vacio y error, y AeroButton en el
pie, retirando sus cinco crudos. Juez y equipos no se reescriben, cambian dos
lineas cada uno. Competidores sube su altura de 0.8 a 0.95.

Omisión que este gesto cierra. El selector de entrenador estaba en el plan de
F-AD1 con cinco crudos y se dejo fuera en el frente original. El encabezado
plano de juez y equipos se preservó en vez de unificarse al gradiente de la
casa, incoherencia que el propio AeroSheet declara como el patron de las
hojas de seleccion. Ambas eran descuido mío, no decision de diseño.

Dato corregido con la linea real. TeamSelectionSheet usa 0.95, no 0.9, porque
la linea dice size.height * 0.95. Se normalizo a 0.95 y no se invento un 0.9
que no existia en el arbol.

Hueco de instrumento, quinta falla de las guardas. La puerta de F-AD1b pidio
el indice impreso pero nunca lo contrasto contra una lista esperada, asi que
una octava ruta ajena al gesto, team_competitors_sheet.dart, se coló sin
alarma. Se corrige añadiendo verificacion de presencia de las siete rutas y
deteccion explicita de la octava, que queda como residuo modificado no
preparado, fuera del commit por rutas.

Octava pendiente como F-AD1c. team_competitors_sheet es una superficie de
visualizacion de los competidores de un equipo, naturaleza distinta de
seleccion. El video la muestra ya unificada con gradiente y avatares de dos
iniciales, pero el censo no bajo mas alla de 40, o sea que su cambio no
elimino crudos de las familias contadas y hay que leerlo para saber si cura
color y material o si esta parcial. El conocimiento base revela que no es un
caso aislado: competitor_form_sheet, competitor_list_view,
role_management_section, home_section, rules_section, settings_section y
admin_dashboard_view siguen hechos a mano, que es el cuerpo de F-AD3 y F-AD5.
Se trata como hipotesis de planificacion, no como verdad del arbol.

Validacion. Las cuatro hojas con gradiente y 0.95 en uno y uno, el entrenador
en cero en las ocho familias crudas, el renombrado propagado en cero y uno,
hojas y consumidor sin errores ni avisos, censo en uno, veintisiete y cuarenta
exactos, pruebas 129 con booleano verdadero, y pase visual del autor aprobado
sobre las cuatro hojas en claro y oscuro.

## F-AD1c el roster de competidores del equipo adopta el catalogo, censo a 39

Naturaleza. Superficie de visualizacion, no de seleccion. Comparte el
tratamiento de las cuatro hojas de seleccion porque el autor unifico su
cabecera en el gesto previo, pero su cuerpo era deuda y aqui se cura.

Que se hace. El autor dejo el raiz intacto con headerGradient y 0.95. Yo
migro el cuerpo: la carga pasa de un indicador crudo a tres teselas de
AeroSkeleton, el vacio y el error pasan a AeroEmptyState con accion de
reintentar por ref.invalidate, y la tesela de competidor pasa de un
Container con avatar a mano y degradado cableado a AeroAvatar de dos
iniciales sobre contenedor alto con borde de esquema. Los colores del
texto pasan a roles del esquema.

Deudas invisibles para el censo, curadas por consistencia y no por numero.
El instrumento solo castiga white70 y no white, y no castiga los degradados
de AppColors, asi que el avatar a mano con getGlowGradient y Colors.white y
el error cableado con AppColors.destructiveLight no movian el censo. Se
extirpan por la misma razon que existe el catalogo, matar la segunda fuente
de verdad del color, y el import de app_colors desaparece porque ya no se
cablea ningun color de la paleta.

Degradacion declarada. El error del roster pinta con el esquema a traves de
la pieza y no con rojo de marca, coherente con las cuatro hojas de
seleccion, que tampoco pintan rojo de marca en sus estados vacios.

Docstring corregido. El archivo prometia deuda de catalogo que ya no tenia
porque el raiz era AeroSheet. Se reescribe para que la documentacion
coincida con el codigo.

Base del censo. Baja de 40 a 39 crudos y de 27 a 26 de Material, por el
indicador de carga y el gris del vacio que si contaba el instrumento.

Validacion. Raiz con gradiente y 0.95 en uno y uno, crudo contado en cero,
material contado en cero, las tres deudas invisibles en cero, adopcion con
tres esqueletos, dos vacios, un avatar y un boton, perimetro en cero, censo
en uno, veintiseis y treinta y nueve, pruebas 129 con booleano verdadero,
indice con dos rutas y cero extras, y pase visual del autor aprobado sobre
el roster en claro y oscuro.

## F-CENSO el guarda del censo excluye la capa de tema del crudo, piso a 38

Que corrige. El censo contaba como crudo un ElevatedButton dentro de
app_theme.dart, la capa de tema. El tema nombra widgets de Material por
diseno para darles estilo, igual que una pieza del catalogo envuelve Material
por diseno y que el vehiculo de una hoja llama al modal nativo por diseno.
Contar lo innombrable falsificaba el piso: la capa de tema jamas podra llegar
a cero y el guarda caparia el suelo para siempre.

Naturaleza de la exclusion. No es conveniencia para bajar un numero. Es la
misma regla de delegacion que ya dejaba fuera las piezas del catalogo y el
vehiculo de hoja. El crudo de la capa de tema se excluye por prefijo de ruta
core/theme, y el material y el hex se siguen contando en todo el arbol sin
excepcion.

Piso honesto. Baja de 39 a 38 crudos. El material se queda en 26 y el hex en
1, porque la exclusion solo toca el crudo. La reconciliacion con el mapa
corregido confirma que el unico crudo excluido es el ElevatedButton de
app_theme, y que los dos de material que el diagnostico viejo escondia viven
en aero_alert_dialog, deuda de color cableado dentro de una pieza, que se
cura en un micro aparte llamado F-CAT.

Instrumento que este micro cierra. El diagnostico del turno anterior excluia
la carpeta del catalogo tambien para el color, mientras el censo commiteado
solo excluye el catalogo del crudo, por eso daba 24 y el censo 26. La
igualdad 24 mas 2 igual 26 es la prueba aritmetica de que la unica diferencia
era esa exclusion erronea. El diagnostico corregido imita el censo y
reproduce 26, 39 y 1.

Defecto de proceso que este bloque repara. El bloque de commit original metia
la bitacora en la lista de rutas presentes, pero la bitacora solo se escribe
dentro del if que exige que ya este presente, una circularidad que bloqueaba
el commit con presentes igual a uno. La correccion deja la lista de presentes
solo con el codigo, exige un presente, escribe la bitacora dentro del if y la
anade al commit aparte.

Validacion. Errores 52, avisos 3, informaciones 505, pruebas 129 con booleano
verdadero, censo impreso en 1, 26 y 38, indice con una ruta de codigo y cero
extras, y guarda estructural del censo en verde tras la exclusion.

## F-AD3d autenticacion y aprobacion adoptan el catalogo, censo a 31 y 19

Que migra. La pantalla de cuenta pendiente y el acceso. En pendiente los
siete literales de Material, naranja y azul, que apilaban alfas sin medir
pasan a los pares semanticos de contenedor por modo, opacos; la tarjeta de
informacion pasa a AeroCard; los dos botones crudos pasan a AeroButton y la
mensajeria del verificar a AeroToast con semantica por resultado. En el
acceso el boton de icono del ojo pasa a AeroButton con iconOnly y variante
fantasma, y el menu emergente del selector de tema pasa a AeroMenu.

Tema seguido, no parcheado. La pantalla de pendiente tenia fondo de marca
fijo mientras el acceso, que tambien tiene fondo de marca fijo, deja que su
tarjeta siga el tema. Mi primera cura metio un ambito AppTheme.dark para
tapar el agujero, y era parche: la variante fantasma lee el esquema y seria
invisible sobre fondo fijo en modo claro. La cura honesta es que la
pantalla siga el tema completa, con lo que el ambito desaparece y la
identidad la cargan el reloj ambar y los paneles semanticos.

Regresion mia curada en el mismo gesto. Al reescribir el verificar retire
la captura previa del mensajero y llame al aviso con el contexto despues de
la espera, sin guarda, lo que produjo tres avisos del analizador. Se cura
con context.mounted tras la espera, unica via posible porque la vista es
sin estado y no tiene montaje propio.

Correccion semantica. El cierre de sesion estaba pintado de rojo
destructivo cuando es una accion reversible; pasa a neutro. El verificar
estado pasa a discreto.

Estado activo sin pieza nueva. AeroMenuItem no tiene campo de seleccion y
crearlo seria extension prohibida en adopcion, asi que la fila activa del
menu de tema se marca con un icono de check construido dinamicamente, que
conserva el affordance usando solo capacidades existentes.

Defecto de pieza destapado por el ojo, que se cura aparte. El acento del
aviso temporal se elegia siempre con el token de contenedor claro sin mirar
el modo, y como la superficie del aviso es inversa, en oscuro el acento
claro cae sobre fondo casi blanco y desaparece. Es deuda previa de la
pieza, no de este gesto, y se cura en su propio micro de catalogo.

Base del censo. Crudo de 38 a 31 y material de 26 a 19.

Validacion. Guarda de contexto presente, ambito oscuro y fondo fijo en
cero, crudo y material de pendiente en cero, perimetro de los dos archivos
en cero, censo en 1, 19 y 31, pruebas 129 con booleano verdadero, indice con
tres rutas y cero extras, y pase visual del autor aprobado.

## Micro de catalogo, el acento del aviso se resuelve contra su superficie inversa

Defecto previo, no del frente que lo destapo. El aviso temporal elegia su
acento siempre con el token de contenedor claro, sin mirar el modo. Como la
superficie del aviso es inversa, oscura en claro y clara en oscuro, en claro
el acento claro caia sobre fondo oscuro y se leia por accidente, y en oscuro
caia sobre fondo casi blanco y desaparecia. El ojo del frente de
autenticacion lo destapo, pero la deuda era de la pieza y afectaba a las
cuatro semanticas y a todos los consumidores.

Cura. El llamador deja de entregar un color y entrega semantica; la pieza
resuelve el acento con el token onContainer del modo contrario, porque si la
superficie se invierte el acento tambien debe invertirse. Medido: el azul
claro sobre la superficie oscura da 8.51 y el azul oscuro sobre la clara da
8.36, ambos por encima del umbral, y el mismo criterio aplica a exito,
atencion y error con sus propios pares.

Guarda nueva. Una prueba abre los cuatro avisos en los dos modos y afirma el
contraste del icono contra la superficie inversa real, que es la medicion
que faltaba y que impide que el accidente vuelva. Pruebas de 129 a 131.

Punto ciego declarado. El censo excluye el catalogo del conteo crudo, asi
que un indicador crudo dentro de una pieza compartida es invisible para el
instrumento. Cualquier decision sobre indicadores debe localizarse con un
grep que incluya compartido, no con el mapa del censo.

Validacion. Token de contenedor claro suelto en cero, guarda en verde en los
dos modos, perimetro de la pieza en cero, censo intacto en 1, 19 y 31,
pruebas 131 con booleano verdadero, indice con dos rutas y cero extras, y
pase visual del autor aprobado sobre los avisos en ambos modos.

## Retiro del lineal redundante en el formulario de competidores

Criterio aplicado. Un segundo indicador se juzga por su alcance, no por si
parece redundante. La barra del formulario de competidores informaba el
mismo estado y en el mismo sitio que el giro del boton de envio, que ademas
deshabilita el boton y evita el doble envio y ya cambia su etiqueta a
gerundio. Mismo alcance es duplicacion, asi que se retira.

Correccion mia. Afirme que la pieza de progreso no existia y la liste entre
las piezas ficticias de la guia. Existe, con el indicador lineal dentro, y
el formulario de competidores era su piloto. El grep con compartido
incluido lo demostro, y tambien explico por que el censo nunca la conto: la
barra vivia dentro de una pieza del catalogo, que el instrumento excluye del
crudo. Por eso este retiro es de coherencia y no de numero, y el censo queda
intacto en 1, 19 y 31.

Pieza sin consumidor. Tras el retiro, la pieza de progreso solo aparece en
su propio archivo y en su prueba. Pasa a revision de API sin consumidor en
su turno, por decision del autor, y no se borra ahora ni a ciegas.

Diferido a F2.1. El texto que dice el boton al cargar es naturaleza de
catalogo de mensajes, no de adopcion, asi que se difiere al frente de
coherencia de mensajes. Dato localizado para ese frente: competidores y
equipos ya usan gerundio y eventos es el unico que no.

Validacion. Lineal e import en cero, perimetro del archivo en cero, censo
intacto, pruebas 131 con booleano verdadero, indice con una ruta y cero
extras, y decision del autor aprobada antes de aplicar.

## Micro de layout, el fondo del catalogo llena su caja y los desbordes del panel mueren

Defecto real. El fondo decorativo usaba ajuste suelto y su primer hijo era
un contenedor sin hijo, que bajo restricciones sueltas se colapsa a cero.
La pieza no llenaba la caja que le dan, su tamano lo decidia el contenido,
el color base no se pintaba y lo tapaba el color del andamiaje. Un fondo
que no llena es contrato roto.

Consecuencia, no causa. Los dos desbordes del panel, el de la barra inferior
por la derecha y el de la columna por abajo, eran consecuencia de esa caja
degenerada: la columna se media con ancho uno y alto casi cero. La cura va
en quien entrega las restricciones, no en el Row ni en el Column senalados.

Cura. Ajuste expandido en la pila del fondo, con lo que los hijos no
posicionados reciben restricciones ajustadas del tamano completo, y caja de
color en vez de contenedor sin hijo, que es mas barata y no tiene el
colapso del contenedor vacio.

Guardas. Una afirma que el fondo llena la caja recibida con un hijo minimo,
que es la prueba del defecto y fallaba antes del arreglo. Otra reproduce la
estructura del panel a 408 por 592 y afirma que no desborda.

Artefacto mio registrado. La primera version de la segunda guarda usaba
cuatro etiquetas desnudas, y la fuente de pruebas dibuja cada glifo como un
cuadrado de un em, asi que inflaba su ancho y fabricaba un desborde que no
existe en la aplicacion: la barra real mide 181 pixeles contra 408
disponibles. La guarda pasa a geometria medida fija, inmune a esa metrica,
y la leccion queda escrita en su documentacion.

Propagacion del ojo. El fondo tiene tres consumidores: el panel, el marcador
de modulo y la vista de rol desconocido. El ojo del autor cubrio el panel en
ambos modos con el menu abierto y cerrado, y el marcador de modulo. La vista
de rol desconocido no se vio y queda pendiente de ojo; su forma, mensaje
centrado, esta cubierta estructuralmente por la guarda de llenado. El
acceso ya no consume esta pieza porque su fondo es una imagen.

Censo intacto en 1, 19 y 31, porque una caja de color no es crudo contado ni
color de Material: este gesto es contrato de layout, no deuda contada.

Diferido a F-CAT. El nombre de la bandera del fondo miente, porque ya no
distingue panel de acceso; sigue viva con dos efectos y tres consumidores,
asi que su renombre va al lote de deuda del catalogo junto a los dos tokens
de color del dialogo de alerta.

## F-AD3a la seccion de equipos adopta el catalogo y el aviso de guardado queda en una sola fuente

Que migra. Los seis crudos de la seccion: el mensajero de Material, el
dialogo de alerta y las cuatro menciones de boton de texto y boton relleno,
porque el patron cuenta constructor y fabrica de estilo. El borrado se
confirma con el dialogo del catalogo, con cancelacion en variante fantasma y
confirmacion en destructiva, y el icono sale del error del esquema.

Defecto real curado, retroalimentacion duplicada. El formulario emite su
propio aviso de exito y ademas llama a la devolucion de exito, que en la
seccion emitia un segundo mensaje. El usuario veia dos avisos para un mismo
guardado. La cura es una sola fuente de aviso, el formulario; la seccion
solo limpia estado, cancela la edicion e invalida la lista.

Deuda de estado declarada, no parcheada. La devolucion de exito puede
dispararse dos veces, una desde el envio y otra desde el escuchador del
notificador. Con la seccion sin avisar ya no es visible, pero sigue siendo
deuda de estado y va al residual, porque tocar el notificador es otra
naturaleza.

Descableado adicional. Los dos ternarios de brillo del encabezado pasan a
roles del esquema, y el subtitulo de carga deja el estilo crudo con alfa sin
medir y usa la tipografia del catalogo.

Foto explicada con dato. La barra verde que aparecia en la captura era
estado anterior al reinicio: el grep de mensajeros crudos en todo el arbol
no encuentra ninguno relacionado con equipos.

Mapa de mensajeros crudos restantes, medido. Tarjeta de rol dos, que es
F-AD4; configuracion uno, que es F-AD5; eventos uno, que es F-AD3c; y
puntuacion tres, aparcada. La pieza de aviso del catalogo emite el suyo por
delegacion legitima.

Base del censo. Crudo de 31 a 25 y material intacto en 19. La suma por
archivo del mapa reconcilia exacto con el censo.

Validacion. Seccion sin mensajero, sin aviso propio, sin dialogo crudo y sin
botones crudos; dialogo del catalogo una vez; perimetro en cero; censo en 1,
19 y 25; pruebas 133 con booleano verdadero; indice con dos rutas y cero
extras; y pase visual del autor aprobado con reinicio completo, mostrando un
solo aviso por guardado.

## F-AD3b y F-AD3c competidores y eventos adoptan el catalogo, censo a 19, y un bloqueo de datos queda registrado

Que migra. Competidores cura sus cinco crudos: el dialogo de alerta y las
cuatro menciones de botones crudos, con cancelacion fantasma y confirmacion
destructiva del catalogo. Eventos cura su unico crudo, el mensajero de la
devolucion de exito, y retira el ternario de brillo y el import de paleta
que quedaban sin uso. Ademas, en competidores los dos ternarios de texto
pasan a roles del esquema y el subtitulo de carga deja el estilo crudo con
alfa sin medir.

Ganancia atribuida. Informaciones de 505 a 503 por las dos documentaciones
publicas anadidas a la clase y al constructor de la seccion de eventos, que
no tenian ninguna. Crudo de 25 a 19. Material intacto en 19.

Hallazgo probado, cableado muerto. La devolucion de exito del formulario de
evento aparece solo en la declaracion del parametro y del campo, lineas 65 y
73, y en ninguna invocacion. La devolucion es codigo muerto. Se conserva con
su limpieza de estado porque si el cableado se arregla hara lo correcto, y
el cableado mismo va al residual, no se parchea aqui.

DEFECTO BLOQUEANTE REGISTRADO, diferido con frente destino. Al abrir el
selector de jueces adicionales del formulario de evento la seccion cae en
pantalla roja con este error de tipos:

    TypeError: Instance of '() => UserEntity':
    type '() => UserEntity' is not a subtype of type '() => UserModel'

No es problema de conexion con la base: es desajuste de tipos en una firma
de fabrica, entidad de dominio contra modelo de datos en la frontera del
repositorio. El error persiste al volver a la seccion. Clasificacion:
bloqueante de la funcionalidad de eventos, no del resto de la aplicacion.
Frente destino: datos y notificador de eventos, con lectura previa de los
proveedores de datos de eventos y del repositorio de usuarios. Prioridad
subida: se cura antes de afirmar eventos cerrado y antes de publicar.

Punto ciego de la puerta, con costo concreto. El analisis estatico limpio y
las 133 pruebas verdes no vieron este choque, porque no existe prueba del
cableado de datos. Es la desviacion ya registrada del cliente de PocketBase
no inyectable, y este choque es su primer costo medido. La cura del frente
debe incluir hacer el cliente inyectable para que una prueba cubra ese
cableado, ademas de alinear el tipo de la fabrica.

Validacion. Competidores sin dialogo crudo, sin botones crudos, sin estilo
crudo con color y sin ternarios de texto; eventos sin mensajero, sin barra
cruda, sin tokens de exito, sin ternario y sin import de paleta; perimetro en
cero; censo en 1, 19 y 19; pruebas 133 con booleano verdadero; indice con
tres rutas y cero extras; y pase visual del autor aprobado sobre
competidores, con el bloqueo de eventos declarado y diferido.

## Micro de choque, covarianza curada en el formulario de evento y asercion del selector registrada

Defecto uno, curado aqui. El mapa de jueces adicionales usaba firstWhere con
un orElse que devolvia UserEntity sobre una lista que en tiempo de ejecucion
es covariante, y como el tipo del parametro aparece en posicion
contravariante, el chequeo reventaba con TypeError en la linea 626 del
formulario. La traza completa lo localizo. Cura: busqueda segura con where mas
firstOrNull, que no depende del tipo runtime de la lista, y sin fabricar una
entidad falsa con usuario y correo vacios solo para pintar una etiqueta; si
el juez no esta, la etiqueta dice que no esta disponible. El import de rol
queda sin uso y se retira.

Honestidad sobre el origen. El bloque inseguro era previo a F-AD2, pero lo
preserve verbatim en ese frente sin marcarlo, asi que paso por mis manos y no
lo cace. Queda declarado.

Defecto dos, latente y ahora registrado. Al curar el primero quedo al
descubierto una asercion de Material en dropdown.dart linea 1079: debe haber
exactamente un item con el valor del campo. Revienta al reconstruir el
selector de jueces adicionales tras elegir uno. La causa vive dentro de
AeroSelect, pieza no leida en este hilo y precondicion de lectura de F2.2: la
pieza recuerda internamente el valor elegido mientras el consumidor filtra
los items para excluirlo, y valor recordado mas item ausente es la asercion.
Clasificacion: defecto de catalogo, no de datos ni de presentacion. Frente
destino: F-CAT y F2.2, con lectura previa de aero_select.dart. No se parchea
en el consumidor cambiando el filtrado, porque seria esconder el defecto de la
pieza donde no vive.

Censo intacto en 1, 19 y 19: nada de esto es crudo contado ni color de
Material, es seguridad de tipos y contrato de una pieza.

Validacion. orElse y fabrica de entidad en cero, firstOrNull presente,
perimetro del formulario en cero errores y avisos, pruebas 133 con booleano
verdadero, indice con una ruta y cero extras, y pase visual que confirma que
el primer choque desaparecio y localiza el segundo con su texto exacto.

## F-AD4 la tarjeta de rol adopta el catalogo y su selector pasa a hoja

Que migra. Los nueve crudos de la tarjeta: el dialogo de alerta con su lista
de teselas, la tarjeta y la tesela de Material, las tres menciones de boton
de texto y la de boton relleno, y los dos mensajeros. El selector de rol pasa
a hoja del catalogo con el mismo patron de tesela que los otros selectores,
radio de seleccion, identidad por RoleBadge medido en vez del contenedor con
alfa cableado sobre el color del rol, y confirmacion que devuelve el rol por
el cierre de la hoja. Los avisos de rol y de estado pasan a AeroToast con
guarda de montaje tras la espera.

Decision del autor registrada. Se probo primero la hoja porque es cambio de
superficie visible y solo el ojo lo juzga. El ojo aprobo y ademas registro
que la hoja respira mejor que el dialogo anterior, que se veia apretado.

Cierre del crudo de autenticacion. Con este gesto la tarjeta queda en cero
crudo y el censo baja de 19 a 10; lo restante vive en el panel, el
enrutador, inicio y puntuacion aparcada.

Defecto de instrumento corregido en la misma puerta. Los greps de la puerta
usaban coincidencia de subcadena, y Card( coincide dentro de
RoleAssignmentCard( igual que AlertDialog( dentro de AeroAlertDialog(, asi
que la puerta conto como crudo los nombres de las clases que lo curan. Se
corrige a patrones con frontera de palabra, identicos a los del censo, que
siempre dijo la verdad con diez.

Validacion. Crudo con frontera de palabra en cero, catalogo presente,
perimetro en cero, censo en 1, 19 y 10, pruebas 133 con booleano verdadero,
indice con dos rutas y cero extras, y pase visual del autor aprobado en
claro y oscuro sobre la tarjeta y la hoja de rol.

## F-AD5 cierra el frente de adopcion, censo a seis crudos, ocho de material y cero hex

Que migra. Los cuatro crudos y once de Material del panel mas el hex unico
del reglamento. El menu lateral pasa de siete tonos arbitrarios a texto
variante del esquema en inactivo y blanco sobre degradado en activo,
identico a la barra inferior que ya funcionaba asi, por decision del autor
que unifica identidad. El reglamento pasa de degradados al sesenta y cinco
por ciento con texto por defecto a pares semanticos de contenedor y texto
medidos por modo, por decision del autor que garantiza contraste. La
cabecera de configuracion pasa del circulo gris al degradado de marca,
coherente con las otras cuatro secciones. El aviso de pronto pasa al aviso
informativo del catalogo. Los dos botones de icono de la cabecera pasan a
boton de catalogo en modo solo icono y variante fantasma. El esqueleto de
metricas y el de actividad reciente pasan a la pieza del catalogo. El
extremo del degradado de la accion rapida de eventos pasa de token de rol
de entrenador a menta de marca, que cura la colision de rol.

Decisiones del autor. Acento del menu unificado con la barra inferior,
opcion A. Reglamento con pares semanticos medidos en vez de degradados sin
medir, opcion A. Ambas decisiones se presentaron con numero antes de
tocar.

Deuda conservada. El GestureDetector con Container degradado de la accion
rapida es el patron que el catalogo no ha nombrado aun como pieza propia;
se conserva como primitiva legitima y se registra como deuda de catalogo
para cuando nazca la pieza. El texto blanco sobre gradiente es primitiva
legitima de marca. La asignacion de los siete tonos en admin_section_ui
sigue viva en el switch aunque el getter de acento se retiro, porque el
menu lateral ya no la consume pero otros consumidores pueden llegar. El
hex del reglamento se curo en el paso uno pero el archivo sigue con un hex
fuera de la paleta que el censo cuenta.

Cierre del frente de adopcion. Con este gesto quedan adoptadas todas las
superficies de gestion, y el catalogo compartido vive en shared sin deuda
de pantalla. La deuda restante es de catalogo interno, dominio, datos,
seguridad y herramienta, y se aborda en los frentes siguientes.

Base del censo. Crudo de diez a seis, material de diecinueve a ocho, hex
de uno a cero. El conteo final es seis crudos, ocho de Material y cero
hex, que son los dos iconos de cabecera, el mensajero de configuracion, el
giro de inicio, el GestureDetector de la accion rapida, y los ocho tonos
del switch de admin_section_ui.

Validacion. Cinco rutas presentes y cero extras, perimetro en cero, censo
en seis, ocho y cero, pruebas 133 con booleano verdadero, hashes identicos
tras el empuje, y pase visual del autor aprobado en claro y oscuro sobre
el panel completo.

## F-CAT cierra la deuda interna del catálogo y tensa los pisos del censo

Qué migra. Los dos tokens de Material del diálogo de alerta, que vivían
en las dos fábricas muertas destructive y success, cableando rojo y verde
de la paleta dentro de una pieza compartida. El grafo de consumidores de
ambas devolvió cero en todo el árbol, con las siete coincidencias del grep
gordo resultando ser AeroToast.success, pieza ajena. La cura honesta es el
retiro, no repintar color muerto. El selector simple gana una guarda que
anula el valor efectivo cuando el valor recordado fue filtrado de los ítems
por el consumidor, evitando la aserción interna de DropdownButtonFormField
de exactamente un ítem con ese valor; la prueba nueva fija los dos casos,
valor ausente pinta pista sin reventar y valor presente pinta la etiqueta.
Se normalizan las tildes heredadas en ASCII de los cuatro archivos del
catálogo tocado y se corrige la fidelidad documental del diálogo, que
afirmaba que la hoja, el aviso y el menú no existían cuando ya existen con
consumidores.

Decisión del autor y hallazgo de lectura. Al leer el selector destapé deuda
nueva que el plan no declaraba: el modo múltiple construye a mano una hoja
con showModalBottomSheet, Container, IconButton, TextButton, ElevatedButton
y CheckboxListTile, duplicando el patrón que AeroSheet existe para absorber,
y su firstWhere con orElse pinta la mentira Desconocido para un valor válido
pero filtrado. No se toca en este gesto para no inflar el frente; se
registra como punto de decisión del autor. El renombre de la bandera
isDashboard del fondo, cuyo nombre miente porque ya no distingue panel de
acceso, se difiere a un micro aparte con lectura previa de sus tres
consumidores, que no tengo leídos.

Tensado de pisos, con falta de proceso declarada. La regla de la casa manda
actualizar la base del censo al cerrar cada frente. El cierre de adopción
bajó el árbol a cero hex, ocho de Material y seis crudos, pero dejó los
pisos del guarda en uno, veintiséis y diez, o sea no bloqueó la ganancia de
adopción. Y el docstring del guarda afirmaba diecinueve de Material mientras
su propio piso decía veintiséis, dos inconsistencias latentes. Este gesto
tensa los pisos a cero, seis y seis, lo que bloquea a la vez la ganancia de
adopción y la de F-CAT, y reescribe el docstring con la medida real. El test
sigue verde porque el árbol iguala el piso.

Validación. Seis rutas de código y prueba presentes y cero extras, perímetro
en cero, fábricas y tokens del diálogo en cero, guarda del selector presente
y valor crudo ausente, ASCII vencido en cero, fidelidad corregida, pisos del
censo en cero, seis y seis, análisis clavado en 52 errores y 3 avisos con
503 informaciones, pruebas en 135 con booleano verdadero, y censo impreso en
cero, seis y seis.

## F-DOC-5 registro de frentes nuevos y decision de usuario creado activo

Falta de proceso propia, declarada. Cerre F-DOC en sus cuatro subgestos y
F-CAT sin marcar su cierre en el plan del repo, que siguio diciendo en
curso y pendiente, y su cabecera siguio declarando 133 pruebas y 8 de
Material cuando el arbol tiene 135 y 6. La regla de marcar el cierre la
escribi yo y la incumpli cinco veces seguidas. Este gesto la paga.

Que se hace. El plan refresca su cabecera con la medida viva, marca F-DOC
y F-CAT como completados con sus hashes, e inserta F-CAT-R y F-USERS con
sus criterios. El changelog gana las dos entradas que faltaban, la del
cierre documental y la del catalogo. El anexo historico del cierre de
adopcion no se muta, igual que la seccion cinco del informe.

Reordenamiento propuesto con razon de dependencia. F3.3 y F-USERS suben
por delante de F-REG. El formulario de crear usuario escribe el estado de
la cuenta, y escribirlo antes del enumerado de F3.3 cablea el literal que
ese frente va a reescribir, o sea trabajo doble. Y el autor pidio usuarios
antes de eventos.

Decision de producto del autor. El usuario creado por el administrador
nace activo. La cola de aprobacion existe para que un desconocido no entre
solo, no para hacerle doble trabajo a quien ya esta autenticado y
autorizado. Crearlo pendiente obligaria al administrador a aprobar lo que
acaba de crear.

Consecuencia de seguridad, precondicion de F-USERS. Si el usuario nace
activo, la regla de creacion de la coleccion en el servidor tiene que
exigir administrador. Si no lo exige, cualquier cliente podria crear
cuentas activas y saltarse la cola entera, y nacer activo se convierte en
puerta trasera. Se lee la regla antes de escribir el boton, no despues.

Decision pendiente del autor, no asumida. Si el administrador fija la
contrasena inicial o el usuario la define despues. Cambia el formulario y
el contrato, asi que se pregunta.

Deuda nueva registrada. La hoja hecha a mano del modo multiple del
selector duplica lo que la hoja del catalogo absorbe, y pinta Desconocido
para un valor valido pero filtrado. Migrarla es cambio grande y queda como
punto de decision del autor, no como parche silencioso.

## F-CAT-R renombre de la bandera del fondo, de isDashboard a reducedGlow

Que se hace. El parametro isDashboard de AeroBackground se renombra a
reducedGlow, que describe su efecto real: reducir la fuerza de los lavados
de 0.3 a 0.2 y suprimir el tercer lavado violeta. El nombre viejo sugeria
identidad de rol cuando en realidad describe intensidad de efecto visual,
y ya no distinguia panel de acceso porque el acceso usa imagen.

Consumidores, con correccion de conteo mia. Declare que solo el panel
pasaba la bandera explicita, cuando son dos: la prueba de contrato del
fondo tambien la pasa, y por eso el editor la renombro en el mismo gesto.
Mi grafo de consumidores miro las vistas y olvido que una prueba que
construye la pieza con el parametro nombrado es un consumidor tan real
como una vista. La guarda de rutas extras del bloque anterior cazo la
omision haciendo su trabajo, y este gesto la incorpora como tercera ruta
en vez de dejarla como residuo. Los otros dos consumidores, el marcador
de modulo y la vista de rol desconocido, usan el valor por defecto y
quedan intactos.

Cambio mecanico, sin alteracion de render. El efecto es identico antes y
despues del renombre, asi que el pase visual del panel en F-AD5 sigue
valido y no se pide ojo nuevo.

Entrada de changelog pendiente. Conforme a la practica establecida con los
micros, la entrada de changelog de este frente viaja al proximo gesto
documental. Queda registrada aqui como pendiente para que no se evapore,
que es el hueco que el frente documental vino a cerrar.

Validacion. isDashboard en cero en todo el arbol incluida la carpeta de
pruebas, reducedGlow presente en pieza, panel y prueba, consumidores por
defecto intactos, perimetro en cero, analisis y pruebas sin movimiento en
52, 3, 503 y 135, e indice con tres rutas y cero extras.

## F3.3 enumerado de estado de cuenta, cirugia de tipos tras revertir el intento roto

Costo del intento roto, declarado sin maquillaje. La primera propuesta de
este frente invento campos que no existen en el esquema, cambio la firma
de fromPocketBase de RecordModel a Map, reescribio el notificador con otra
API y dejo un parametro muerto en la fila Estado de la vista pendiente.
El pico real fue de alrededor de 101 errores; el autor redujo parte a mano
antes de mi captura, que mostro el residuo. La reparacion fue revertir a
b900c22 conservando solo account_status.dart, y rehacer el frente como
cirugia de tipos.

Que migra. El estado de cuenta pasa de cadena suelta a AccountStatus en
entidad, modelo, enrutador, contrato e implementacion del repositorio de
usuarios, repositorio de auth, notificador de gestion, seccion, tarjeta,
notificador de auth y vista pendiente, mas la prueba de filtrado, la
prueba de lote y el doble a mano. La conversion al almacenamiento vive en
la frontera de datos con storageValue, y la lectura usa fromStorage con
caso desconocido. La fila Estado de la vista pendiente imprime la etiqueta
en espanol en vez de la cadena cruda del backend.

Defecto cazado en la edicion del autor. El registro escribia el objeto
enumerado dentro del cuerpo de PocketBase en lugar de su storageValue,
lo que romperia el registro en runtime con analisis verde. Se cura en
este mismo gesto y la puerta lo verifica.

Correccion de instrumento, decimoquinta falla. Select-String de PowerShell
es insensible a mayusculas por defecto, asi que el descubrimiento de
literales casaba con las minusculas active e inactive de
role_config_entity, que son el contrato de almacenamiento de otro
enumerado, el de configuracion de roles de la coleccion Roles, y no deuda
de estado de cuenta. Acotar a la feature no lo curaba porque ese archivo
vive dentro de auth. La cura es descubrimiento sensible a mayusculas,
exclusion por nombre de los dos enums legitimos y control positivo que
afirma que el enum de cuenta si contiene Active con mayuscula, para que
el cero sea evidencia y no accidente.

Cobertura del ojo. El video cubrio claro con filtros, acciones
individuales de desactivar y reactivar con su dialogo y su aviso, y el
flujo de cuenta pendiente con verificar estado hasta entrar al modulo.
Quedan como pase de regresion previo al frente de usuarios el modo oscuro
de la seccion y de la vista pendiente, y la fila de lote con sus dos
dialogos y su resumen. El unico delta de render, la etiqueta en espanol,
se vio en claro y su variante oscura usa el mismo par de esquema ya
aprobado.

Validacion. Descubrimiento sensible a mayusculas en cero con control
positivo, frontera de datos con storageValue, perimetro en cero en las
quince rutas, analisis en 52 y 3 con 501 informaciones, pruebas en 135
con booleano verdadero, censo intacto en 0, 6 y 6, e indice con quince
rutas y cero extras.

## Marcado de cierre atrasado, y la regla pasa de disciplina a mecanica

Tercera violacion de la regla propia. El plan exige marcar el titulo de
cada frente con Frente completado y su hash al cerrarlo, y anadir su
entrada al changelog. Cerre F-DOC-5, F-CAT-R y F3.3 sin hacerlo, asi que
el plan siguio diciendo pendientes y su cabecera siguio declarando
44ec04b con 503 informaciones cuando el arbol va por ec24908 con 501. La
regla quedo en disciplina del lead en vez de en guarda del bloque, y la
disciplina fallo tres veces seguidas.

Contramedida mecanica adoptada. Desde el frente siguiente, todo commit de
cierre de frente lleva su marca en el plan y su entrada de changelog en
el mismo gesto, como rutas del commit, no diferidas a un gesto documental
posterior. El precio son dos rutas documentales mas por cierre y es el
precio correcto, porque el autor pidio traza de retroceso explicitamente
y una traza que se paga despues es una traza que se evapora.

Que paga este gesto. La cabecera del plan pasa a ec24908 con 52 errores,
3 avisos, 501 informaciones y 135 pruebas. Las filas de F-CAT-R y F3.3
pasan a completadas con b900c22 y ec24908. La lista de cerrados gana las
tres entradas. El changelog gana las tres entradas que faltaban, con
seccion nueva de Dominio y datos para el enumerado, que no es catalogo ni
adopcion ni documental. El anexo historico del cierre de adopcion no se
muta, igual que la seccion cinco del informe.

Precondiciones de F-USERS declaradas, no asumidas. Falta leer la regla de
creacion de la coleccion de usuarios en el servidor, que decide si nacer
activo es seguro o puerta trasera a la cola de aprobacion. Falta la firma
del colapsable del catalogo y el catalogo de secciones para el renombre.
Y falta la decision del autor sobre la contrasena inicial del usuario
creado por el administrador.

Validacion. Cabecera viva presente y vencida ausente, anexo intacto,
marcas de cierre presentes, tres hashes verificados como commit real por
git, seccion nueva del changelog presente, analisis y pruebas sin
movimiento, e indice con dos rutas y cero extras.

## F-USERS-a naming de usuarios y del catalogo de secciones, regla de creacion probada

Regla de creacion probada con sondas. La sonda anonima con rol Admin y
estado Active devuelve 400 con data vacio, rechazo de regla; la de
espectador pendiente devuelve 200 creando el registro con rol Viewer y
estado Pending Approval. El publico no puede mintir un Admin activo, asi
que el nacimiento activo del administrador en F-USERS-c queda seguro.
La sonda creo pv9385 en desarrollo; se borra en el panel.

Que renombra. role_management_section a users_section con UsersSection,
role_management_provider a users_provider con UsersState, UsersNotifier
y usersProvider, y admin_section.dart a admin_section_catalog.dart. El
sufijo section en este codigo significa vista, asi que un enum con ese
sufijo mentia por convencion; catalog dice lo que es. El grafo de
consumidores includo auth_providers, el data di que importa el proveedor
de presentacion, deuda de layout ya registrada que el renombre arrastra
sin curar.

Numeros. Errores 52, avisos 3, informaciones 500, una menos que la base
501 por el renombre, pruebas 135 y censo 0, 6 y 6. Ruta ajena
admin_grupo_B.txt queda fuera del commit por rutas.

Correccion de promesa. La regla mecanica de marca de plan mas changelog
aplica al cierre de frente; un subgesto de naming no es cierre de
F-USERS y un commit no puede llevar su propio hash antes de existir, asi
que la marca y la entrada de este micro viajan al cierre de F-USERS.

Validacion. Nombres viejos en cero, nuevos presentes, conteos sin
aumento, pruebas y censo intactos, y commit limitado a las doce rutas del
renombre mas bitacora.

## F-USERS-b filtros de usuarios en colapsable controlado

Que se hace. Las dos barras de filtro de estado y de rol entran como
cuerpo de AeroCollapsible, con el pliegue poseido por la seccion en
_filtersOpen iniciado en verdadero para no esconder nada por defecto.
La cabecera resume cuantos filtros hay activos para que plegar sea
honesto. La busqueda queda fuera del colapsable y el lote tambien,
porque ninguno depende de la visibilidad de las barras.

Ojo. El video cubre plegar y desplegar, el conteo de activos con filtro
puesto, el lote con Pendientes y con Inactivos aunque los filtros esten
plegados, y el estado vacio cuando la interseccion no deja nadie. El
oscuro de la seccion ya se aprobo en pases previos y el colapsable solo
anade cabecera con roles del esquema, asi que es no regresion.

Deuda previa declarada, no introducida. Dos cadenas heredadas siguen en
ASCII sin tilde, Ningun usuario coincide y ver mas usuarios. Viajan al
frente de idioma y mensajes, no se parchean aqui para no mezclar
naturalezas.

Numeros. Errores 52, avisos 3, informaciones 500, pruebas 135 y censo
0, 6 y 6. Ruta ajena admin_grupo_B.txt fuera del commit por rutas.

Validacion. Colapsable una vez, barras dos, busqueda conservada,
perimetro en cero, conteos sin aumento, y commit limitado a la seccion
mas bitacora.

## F-USERS-d1 la bandera de cambio de contraseña entra al dominio y al modelo

Precondición de backend satisfecha con captura. El campo booleano
passwordChangeRequired existe en la colección users y la regla de
actualización con isset está guardada: el dueño no puede enviarse rol ni
estado, y solo puede tocar la bandera si envía contraseña en la misma
petición. La regla sigue pendiente de sonda, que es precondición de la
pantalla de cambio, no de este mapeo.

Trampa cazada antes de escribir. El repositorio lee con
fromPocketBase(record).toEntity(), así que si toEntity no copia la
bandera se pierde en cada lectura y la puerta del enrutador nunca vería
a nadie obligado a cambiar clave. La mitigación entera habría quedado en
teatro con análisis y pruebas en verde. La copia es explícita y la puerta
la exige.

Qué se hace. La entidad gana el campo con valor por defecto falso, para
no romper los constructores existentes ni las pruebas. El modelo lo lee
por comparación explícita del mapa de datos, sin depender de un ayudante
del SDK cuya firma no se ha leído, y un valor ausente se lee como falso.
Dos pruebas fijan el defecto y el valor por defecto. Pruebas de 135 a 137.

Hueco de cobertura declarado. La conversión desde RecordModel no tiene
prueba propia porque su constructor no se ha leído; se cubre por la
sonda del backend y quedará para la prueba de repositorio cuando el
cliente sea inyectable, desviación ya registrada.

Orden de seguridad confirmado. La puerta del enrutador y la pantalla de
cambio van antes que el botón de crear, porque el productor de la
bandera no puede existir antes que quien la consume.

## F-USERS-d2 la puerta de rotacion de credencial y su pantalla

Que se hace. El contrato de autenticacion gana el cambio de clave propia
con reautenticacion obligatoria, porque cambiar la contraseña invalida el
token vigente y sin renovar la sesion el exito del PATCH dejaria una
sesion muerta. El notificador devuelve resultado tipado y no muta el
estado en fallo, porque un estado de error expulsaria al acceso a quien
sigue autenticado con la bandera viva. El enrutador gana la ruta y la
puerta, colocada despues del estado no activo y antes del destino por
rol, con exclusion de su propia ubicacion y suma a las que se redirigen
al destino cuando la bandera ya esta baja. La pantalla es hermana de la
de cuenta pendiente y no usa el andamiaje con retorno, porque el cambio
es obligatorio y un encabezado fijado sin boton seria espacio muerto.

Politica espejada del esquema al nacer. Minimo ocho caracteres,
confirmacion coincidente y diferencia respecto de la actual. El caso de
clave anterior incorrecta se traduce a español en el repositorio por la
clave de validacion del backend, no por coincidencia de texto.

Reglas del backend probadas con sondas. La creacion publica solo admite
espectador pendiente y el administrador autenticado puede crear cualquier
combinacion. La actualizacion es consciente de campos: el dueño no puede
enviarse rol ni estado, y solo puede bajar la bandera si envia contraseña
en la misma peticion. Y el motor exige la clave anterior para cambiar la
de otro registro.

Restriccion registrada. La app nunca debe autenticar como superusuario.
La imposibilidad de fijar clave ajena es una invariante del motor para
registros normales, y desapareceria con un token de superusuario.

Leccion de instrumento. Un 404 con firma de consulta sin filas es rechazo
de regla, no inexistencia, porque el motor aplica la regla como
restriccion de la consulta. La prueba independiente de existencia la dio
un PATCH exitoso sobre el mismo identificador y el mismo principal en la
misma ventana. El 400 es validación de campo. Ninguna afirmacion de
agujero se sostiene sin esas precondiciones.

Ojo cubierto. Claro y oscuro, entrada con bandera viva, minimo ocho,
confirmacion distinta, nueva igual a la actual, clave actual incorrecta
con aviso en español sin salir de la pantalla, y exito con aterrizaje en
el modulo del rol real, juez de dificultad, que es la prueba que faltaba
y que la cuenta de espectador no podia dar.

Hallazgos que no son de este gesto. La mentira del destino del espectador
sube de exposicion porque ahora es el final del flujo de credencial: una
cuenta activa acaba en una pantalla titulada cuenta pendiente que por
dentro dice estado activo. Su frente destino sigue siendo el de visitante
y resultados. Y tras verificar estado con cuenta activa el aviso dice
entrando al modulo y la app acabo en el acceso; observacion con causa sin
probar, a investigar cuando el espectador tenga destino real.

Numeros. Errores 52, avisos 3, informaciones 499, pruebas 139 y censo
0, 6 y 6. La cuenta de sonda queda con rol de juez y bandera baja tras el
cambio; se borra al cerrar el frente junto con las demas sondas.

## F-USERS-e parcheo en sitio tras escritura confirmada

Que se hace. updateUserRole, updateUserStatus y updateUsersStatus dejan de
recargar la lista completa tras una escritura aceptada y parchean la
entidad dentro del estado cargado, con _patchLoaded como unico punto de
edicion. loadUsers queda reservado para el boton de refrescar, la carga
inicial y la busqueda con espera.

Defecto propio cazado por la prueba y corregido. La primera version del
lote parcheaba toda entidad cuyo estado difiriera del destino, incluidas
las escrituras que el repositorio rechazo, porque applyBulkStatus devuelve
conteos y no identificadores. El cierre del escritor anota ahora los
identificadores aceptados en una lista local y solo esos se parchean:
pintar un fallo como exito en la lista seria mentir con datos que el
servidor no confirmo.

Ojo. El pase visual confirma que la insignia de rol cambia en su tarjeta
sin parpadeo de esqueletos y sin salto de posicion, que era el motivo del
frente. El arreglo del lote es de logica y queda cubierto por la prueba
con failIds, no por el ojo.

Correccion de metodo. Cuarta puerta que fijaba el total de pruebas a mano
y fallaba por aritmetica mia, no por codigo: la base tras F-USERS-c era
146 y no 145, asi que el total verdadero de e es 149. Las puertas futuras
descomponen el conteo en base medida mas delta, con lista por archivo,
para que una discrepancia se vea como suma y no se acepte por fe.

Numeros. Errores 52, avisos 3, informaciones 499, pruebas 149 y censo
0, 6 y 6. Dos rutas mas bitacora.

## Cierre de F-USERS gestion de usuarios y credencial administrativa

Orden real de ejecucion y su razon. a renombre e3152cf, b colapsable
acb61fa, d1 bandera 1131837, d2 puerta y pantalla 46e33ae, c creacion
44a6bc9, e parcheo en sitio 12be535. La puerta y su pantalla preceden al
boton de crear porque el productor de la bandera no puede existir antes
que quien la consume: sin puerta, una cuenta nueva conservaria la
contrasena temporal conocida por el administrador sin rotarla nunca, que
es exactamente la suplantacion que el frente vino a cerrar.

Deudas vivas con destino. La mentira del destino del espectador sigue en
el frente de visitante y resultados, ahora con la nota de que una cuenta
de espectador nacida con bandera pasa primero por el cambio obligatorio.
La observacion del verificar estado que acaba en el acceso tras decir
entrando al modulo sigue con causa sin probar y se investiga en ese mismo
frente. El espejado global de restricciones del esquema, usuario de quince
y politica de contrasena, vive en el frente de validacion y mensajes; los
formularios nuevos ya lo espejan desde su nacimiento. F-ROLE-VINC, aviso
consultivo con conteos por tabla al cambiar rol de cuentas vinculadas,
queda disenada aqui y tendra fila de plan cuando puntuaciones, equipos y
eventos vinculen usuarios de verdad; hoy bloquearla seria restringir sin
datos.

Limpieza pendiente con estado. Cuentas de sonda por borrar en el panel:
Test1 y su reutilizacion como juez, Leo16 y Emanuel56 creadas en los pases
de ojo, y las cuentas pv y pa de las sondas de regla de creacion. Estado
pendiente, duenio el autor, sin fecha porque es tarea de panel y no de
codigo. El residuo admin_grupo_B.txt sigue fuera de todo commit por
decision del autor hasta la limpieza final.

Metodo corregido en este frente. Las puertas ya no fijan el total de
pruebas a mano: lo descomponen en base medida mas delta con lista por
archivo, despues de que cuatro puertas fallaran por aritmetica y no por
codigo. Y en endpoints con reglas del backend, un 404 es rechazo de regla
y no inexistencia, salvo prueba independiente de existencia sobre el mismo
identificador y principal.

Numeros al cierre. Pruebas 149 verdes, errores 52, avisos 3 que son
marcadores de obra, informaciones 499, censo de deuda visual 0, 6 y 6.

## F-EQ-INTEGRIDAD gesto uno reglas puras de roster y registro de la limpieza

Limpieza de datos ejecutada y cerrada con matriz en cero. Siete duplicados
resueltos por la regla del autor de guiarse por el roster original, que es
el lado de la proyeccion, con el caso abierto de Diosmany Fernandez
resuelto a Estrellas Acrobaticas por equilibrio de rosters. Nueve derivas
de proyeccion sincronizadas. Rosters resultantes: Estrellas UCi cinco,
Los Grandes dos, Estrellas Acrobaticas dos y Tejon Furioso cero, aceptado
como cascaron temporal porque R-EQ-4 aun no se enforce y solo se aplicara
al guardar, nunca al listar. Los avisos de R-EQ-5 salieron vacios dentro de
los rosters, asi que el pool asignable real queda en dos liberados activos,
Dayron Martinez y Mey Sao Lopez, mientras Ana Lucia Perez inactiva y
Francisco Cuesta Alvarez suspendido no sean elegibles.

Autoridad fijada por decision del autor. teams.competitorIds es la fuente
de verdad de la pertenencia; teamId y teamName del competidor son
proyecciones de lectura que el repositorio de equipos refrescara en cada
escritura de roster a partir del gesto dos. Con dos escrituras
independientes para una misma relacion ninguna regla era medible, que fue
exactamente lo que la auditoria de dos lados destapo.

Regla congelada con decision y valoracion. R-EQ-3, cuota y homogeneidad
por categoria, no aplica a equipos sino a la formacion o inscripcion,
entidad que no existe todavia. Sus tres preguntas abiertas quedan
registradas: quienes forman cada agrupacion dentro de un roster de club,
como se muestran esas agrupaciones a los jueces al calificar, y si un
competidor puede participar en varias categorias a la vez. Se retoma con
el frente de eventos y puntuacion.

Que se hace en este gesto. Archivo de reglas puras del dominio de equipos
con R-EQ-1 duplicados de roster, R-EQ-2 duplicados de entrenador, R-EQ-4
minimo dos con error solo para el camino de guardado, huercfanos de
integridad referencial y R-EQ-5 miembros no activos. Las reglas que
necesitan datos del competidor reciben una proyeccion minima de miembro
con identificador y estado, para no importar el dominio de competidores
desde el dominio de equipos. Ocho pruebas nuevas. Pruebas de 149 a 157.

Correccion de propuesta propia. El formulario de competidor no tiene
selector de equipo, solo conserva el teamId del borrador al editar, asi
que el paso de insignia de solo lectura no existe y se retira del plan. El
unico escritor de pertenencia es el formulario de equipo, que es por que
la sincronia vive en el repositorio y no en la interfaz.

## F-EQ-INTEGRIDAD-2a disponibilidad por autoridad y hoja que solo anade

Que se hace. El selector de roster deriva disponibles por autoridad, con
availableIdsByAuthority como funcion pura del dominio de equipos que cruza
candidatos activos contra todos los rosters menos el que se edita. La hoja
de seleccion pasa a ser de solo altas: recibe alreadyInRosterIds, los
excluye del listado y emite unicamente los marcados en esa apertura, que el
formulario une a sus chips con un conjunto. Quitar sigue siendo trabajo del
chip con su equis, y un miembro retirado vuelve a ofrecerse como candidato
al reabrir la hoja, ciclo que el ojo confirmo en vivo.

Composicion leida del catalogo. El cuerpo de AeroSheet ya es un Expanded,
asi que el estado vacio se centra con Padding y Center sin alturas magicas;
el SizedBox de 320 y su ValueKey de prueba se retiran como muletas que el
plan escribio por no leer el catalogo antes. AeroEmptyState es tarjeta con
borde por diseno y asi se ve correcta dentro del cuerpo blanco de la hoja.

Defectos propios declarados. Una expectativa fosil de 145 pruebas llego
viva a una puerta de teams cuando el arbol ya vivia en 162, y un barrido de
cadena truncada con mirada adelante mal escrita marco como truncadas cinco
lineas correctas porque solo excluia la ese suelta y no el sufijo completo.
Ambos eran instrumentos rotos, no codigo roto, y se corrigieron midiendo de
nuevo.

Umbral con una sola fuente. TeamEntity.minRosterSize es la constante que
leen validate y teamCompositionError, sin ciclo de imports, y el nombre de
test que decia competidor sin ese final quedo corregido como ultima copia
dormida del mensaje viejo.

Numeros. Errores 52, avisos 3, informaciones por debajo de 485, pruebas de
157 a 166 con cinco de disponibilidad y cuatro de hoja, y censo 0, 6 y 6.
Nueve rutas mas bitacora.

## F-EQ-INTEGRIDAD-2b sincronizacion de proyecciones desde el repositorio

Autoridad y frontera. teams.competitorIds sigue siendo la unica fuente de
verdad de pertenencia. teamId y teamName del competidor son proyecciones de
lectura: no autorizan la relacion ni sustituyen el roster. La sincronizacion
vive en TeamRepositoryImpl porque el formulario de equipo sigue siendo el
unico escritor de pertenencia.

Validacion previa. createTeam y updateTeam cargan todas las paginas de equipos,
incluidos los inactivos, antes de escribir. Se construye el roster candidato
con el equipo editado excluido, y se aplican rosterDuplicates y
coachDuplicates. Un duplicado devuelve ValidationFailure en espanol; una falla
al leer los rosters devuelve ServerFailure. En ambos casos no se escribe ni el
equipo ni proyeccion alguna. Esta comprobacion reduce errores ordinarios, pero
no es una transaccion ni una garantia frente a escrituras concurrentes.

Orden y sincronizacion. Primero se confirma la escritura autoritativa del
equipo; despues se calcula el diff puro rosterMembershipDiff. Las altas
escriben teamId y teamName. Los miembros retenidos se leen y solo se actualizan
si alguno de esos campos deriva. Las bajas limpian ambos campos. La funcion
publica nueva tiene doc comment completo; el diff compara como conjuntos,
devuelve identificadores unicos y conserva el orden de cada lista de origen.

Falla parcial y diagnostico. Una falla individual de lectura o escritura de
proyeccion se registra con nivel de error, identificador del competidor y
detalle de la excepcion en el canal dart:developer; se continua con los demas
miembros y se conserva el exito del guardado autoritativo en
Either<Failure, TeamEntity>. El resultado puede quedar temporalmente desfasado:
el registro diagnostico no es una cola ni una reparacion durable.

Deuda no transaccional y destino. Dos clientes concurrentes aun pueden pasar
la validacion previa y competir por el mismo roster; las escrituras separadas
tambien pueden dejar proyecciones desfasadas. Esta limitacion es deuda
registrada, no olvido. Su destino es implementar en ganchos/reglas del backend
la validacion y sincronizacion atomicas, y una reparacion durable de
proyecciones. Ese trabajo queda fuera de 2b. La validacion global tambien
puede rechazar un candidato por duplicados historicos entre equipos ajenos;
se conserva porque las reglas se ejecutan sobre todos los rosters.

Verificacion medida. La funcion pura se cubrio con cuatro casos: sin cambios,
solo altas, solo bajas y cambio mixto con orden estable; las reglas quedaron
en 17 pruebas verdes desde una base de 13. Las siete pruebas nuevas de
repositorio cubren creacion, actualizacion y reparacion de deriva, duplicados
de roster y entrenador sin escrituras, duplicado en pagina posterior, fallo de
lectura sin escrituras y falla parcial con exito autoritativo. Suite teams:
39 + 11 = 50 pruebas verdes. Suite global: 166 + 11 = 177 pruebas verdes.
Dart analyze mantuvo 537 diagnosticos unicos frente a la base (52 errores,
3 avisos, 482 informaciones), sin diagnosticos en las hojas tocadas. Censo
visual sin cambio: 0 hex, 6 Material, 6 crudos.

Regla de entrega. Un unico commit atomico reunira las rutas de codigo de este
gesto y esta bitacora, sin incorporar rutas ajenas ni mezclar otro frente.
No se ha creado commit; su creacion requiere la puerta humana y aprobacion
expresa del autor.

## Cierre de F-EQ-INTEGRIDAD integridad de rosters con autoridad unica

Orden real y hashes. Gesto uno 5e41048 con las reglas puras y el registro de
la limpieza, 2a a4ce3e7 con disponibilidad por autoridad y hoja de solo
altas, 2b 4fdabf5 con sincronia de proyecciones y prevalidacion de
duplicados. La fila seis del plan nacio como F-REG y se renombra en este
cierre a F-EQ-INTEGRIDAD porque el medidor con datos reales que esa fila
prometia es naturaleza de puntuacion y no de integridad.

Deudas vivas con destino. R-EQ-3, cuota y homogeneidad por categoria, queda
congelada con sus tres preguntas abiertas: quienes forman cada agrupacion
dentro de un roster de club, como se muestran esas agrupaciones a los jueces
al calificar, y si un competidor puede participar en varias categorias a la
vez. Su entidad es la formacion o inscripcion y se disena con el frente de
eventos y puntuacion. La consistencia concurrente de la prevalidacion y la
reparacion automatica de derivas viven en ganchos del backend, declaradas
como deuda y no como olvido. El micro de catalogo del contenedor con borde
de AeroSheet queda registrado: el cuerpo ya es un Expanded y centra sin
alturas magicas, asi que el parche de centrado se retiro y la tarjeta con
borde es el diseno correcto de AeroEmptyState.

Frentes sin fila hasta agendarse. F-SCORE-REG hereda el medidor con datos
reales de la vieja fila seis y las reglas de puntuacion; F-ROLE-VINC hereda
el aviso consultivo de vinculos al cambiar rol. Ambos tienen diseno en
bitacora y tendran fila de plan cuando puntuaciones, equipos y eventos
vinculen usuarios de verdad.

Limpieza pendiente que abre el gesto siguiente. Ocho volcados raw y
auditorias de texto en la raiz del repo que no pertenecen al proyecto, las
cuentas de sonda del panel declaradas en el cierre de F-USERS, y el residuo
admin_grupo_B.txt. Se tratan en un commit atomico de limpieza con bitacora,
separado de este cierre documental.

Numeros al cierre. Pruebas 177 verdes, errores 52, avisos 3 que son
marcadores de obra, informaciones 482, censo de deuda visual 0, 6 y 6.

## Gesto de limpieza des-trackeo de volcados y residuos de configuracion

Que se hace. Diez archivos .txt de la raiz salen del indice con git rm
--cached y se conservan en disco, porque admin_grupo_A y admin_grupo_B son
notas del autor con contenido que no se borra, y los ocho volcados no
estorban una vez ignorados. El gitignore gana diez patrones con ancla de
raiz para que no vuelvan a entrar, sin usar un patron global que romperia
licencias y scaffold.

Reclasificacion declarada como defecto propio de calibracion. La
expectativa previa de cero trackeados fuera de la lista de residuos estaba
mal: los ocho restantes son legitimos. Dos son licencias SIL Open Font
License que deben acompanar a las fuentes Manrope y Sora distribuidas en
assets, y seis son CMakeLists.txt del scaffold de Flutter para linux y
windows. Ninguno se toca y queda prohibido tratarlos como residuo en
gestos futuros.

Ignorados sin cambio. Los 107 .txt bajo build y .dart_tool ya estaban bien
ignorados por el gitignore existente y no se tocan.

Pendiente que este gesto no cubre. Las cuentas de sonda del panel, Test1,
Leo16, Emanuel56 y las pv y pa declaradas en el cierre de F-USERS, siguen
como tarea de backend con estado, porque su borrado es operacion de panel y
no de arbol.

Numeros. Trackeados .txt de 18 a 8, indice con doce movimientos, pruebas
177 sin cambio, censo 0, 6 y 6 y analisis sin delta.

## Limpieza de cuentas de sonda cerrada con verificacion por consulta

Que se hizo. Las cuatro cuentas borradas en el panel en dos tandas,
Emanuel56, Leo16 y FredY en la primera y Prueba1 en la segunda, quedan
confirmadas como ausentes por consulta de solo lectura a la coleccion
users, junto con Test1 que ya no existia al momento de la consulta. FredY
se anadio a la lista durante la ejecucion porque nacio como cuenta de pase
visual del cambio de rol; se declara aqui para que la bitacora no mienta
por omision.

Defecto de instrumento propio corregido. La primera puerta de verificacion
usaba un regex de prefijos con bandera de mayusculas y minusculas que marco
Patry123 como sonda por empezar con Pa. Patry123 es cuenta legitima por
decision del autor, y la puerta pasa a comparar por igualdad exacta contra
la lista declarada, que es la unica forma de no cazar nombres inocentes.

Correccion de una afirmacion mia falsa. En el turno de la consulta declare
que vivia una cuenta con username vacio; la consulta decia username
megarcia para ese identificador y cero vacios. Retiro la afirmacion y dejo
constancia de que el error fue de lectura mia, no del instrumento.

Observacion no accionable. El toast del panel de PocketBase dice que se
seleccionaron cero registros mientras hay checkboxes marcados; es defecto
del admin UI de PocketBase y no de la aplicacion. Se registra como
observacion externa y no como deuda propia.

Estado. La tarea de limpieza de cuentas declarada en el cierre de F-USERS
queda cerrada con este gesto; la limpieza de residuos de arbol cerro antes
en 2788644. El panel queda con quince cuentas, todas con username visible
y rol asignado.
