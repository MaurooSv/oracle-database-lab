8.1.1. Respaldo

1. ¿Por qué la copia de la Parte B es consistente? ¿Qué pasaría si se tomara con la base abierta?

La copia es consistente porque se ejecutó SHUTDOWN IMMEDIATE antes de copiar el volumen. Oracle cerró los archivos de manera ordenada y completó el checkpoint, por lo que la copia no requiere aplicar redo para recuperar transacciones incompletas. Si copiáramos los archivos directamente con la base abierta, podrían quedar en distintos estados y necesitaríamos un procedimiento de copia en caliente y recuperación adecuado.

Evidencia: `20261206T004224Z_00-backup-lab3.script.log` y `backups/20261206T004224Z_lab3-final/manifiesto.txt`.

2. ¿Para qué sirven manifiesto.txt y SHA256SUMS? ¿Qué comprueba restaurar-estado.sh antes de tocar nada?

`manifiesto.txt` identifica la copia, su fecha, el contenedor, el volumen, la imagen y el commit relacionado. `SHA256SUMS` contiene las huellas SHA-256 de los archivos para comprobar que no han cambiado o sufrido daños. Antes de modificar el entorno, `restaurar-estado.sh` verifica la integridad de la copia mediante `sha256sum --check` y solicita confirmación para sobrescribir el volumen.

Evidencia: `backups/20261206T004224Z_lab3-final/manifiesto.txt`, `SHA256SUMS` y `scripts/ops/restaurar-estado.sh`.

3. Define RPO y RTO con los datos de tu propia copia.

RPO es la cantidad máxima de datos que podemos permitirnos perder. Nuestra copia consistente representa el estado del Lab 3 del 6 de diciembre de 2026; si restauráramos esa copia, perderíamos las modificaciones posteriores a ella que no estuvieran respaldadas.

RTO es el tiempo necesario para recuperar el servicio tras un incidente. Tenemos preparado `restaurar-estado.sh`, pero todavía no hemos medido su duración mediante una restauración completa. El PDF indica que esa medición se realizará en el Laboratorio 5.

Evidencia: `backups/20261206T004224Z_lab3-final/manifiesto.txt` y `scripts/ops/restaurar-estado.sh`.

8.1.2. Diagnóstico y correcciones

4. ¿Dónde creó Oracle los datafiles de V000 y por qué? ¿Qué parámetro habría evitado el problema?

Oracle creó los cinco datafiles de negocio en `/opt/oracle/product/26ai/dbhomeFree/dbs/`, porque V000 utilizaba nombres de archivo relativos y `db_create_file_dest` no estaba configurado. En nuestra imagen esa carpeta estaba enlazada al volumen, por lo que los archivos persistían, pero se encontraban en una ubicación no estándar. Configurar `DB_CREATE_FILE_DEST` habría permitido utilizar un destino gestionado por Oracle.

Evidencia: `20261206T005838Z_01-diagnostico.script.log`.

5. ¿Por qué ALTER TABLESPACE ... RENAME DATAFILE no basta para mover un archivo?

Porque `RENAME DATAFILE` solo actualiza la ruta registrada en el control file; no copia físicamente el archivo. Por eso utilizamos el procedimiento offline: poner el tablespace fuera de línea, copiar el datafile, actualizar su ruta y volver a poner el tablespace en línea.

Evidencia: `03-reubicar-datafiles.sh` y la evidencia `03-reubicar-datafiles.script.log`.

6. ¿Por qué no se edita V000 y se crea V003? ¿Por qué invalidar una contraseña es mejor que borrarla del archivo?

V000 ya se había aplicado, por lo que modificarla rompería el historial de migraciones. La corrección debe registrarse mediante una nueva migración, V003. Además, borrar una contraseña del archivo actual no la elimina de los commits anteriores. V003 utiliza `NO AUTHENTICATION` para impedir el inicio de sesión con las credenciales expuestas, conservando los esquemas y sus objetos.

Evidencia: `database/migrations/V003__cuentas_esquema_sin_password.sql` y la evidencia `04-V003__cuentas_esquema_sin_password.spool.log`.

7. ¿Qué demuestra la prueba de persistencia y por qué se ejecuta después de reubicar?

Demuestra que los datos y la estructura de Oracle sobreviven a la eliminación y recreación del contenedor cuando se reutiliza el volumen persistente. Se ejecuta después de reubicar los datafiles para comprobar que todos están almacenados correctamente y que las tablas de negocio continúan disponibles.

Evidencia: `20261206T012132Z_03-prueba-persistencia.script.log`.

8.1.3. Instancia y arranque

8. Con tus evidencias: tres datos que pertenecen a la instancia y tres que pertenecen a la base de datos.**

Tres datos de la instancia son:
- INSTANCE_NAME: FREE.
- HOST_NAME: bcfa96483b9e.
- STARTUP_TIME: 2026-12-06 01:21:55, registrado antes del experimento de reinicio de la Parte E.

Tres datos de la base de datos son:
- DBID: 1518998245.
- NAME: FREE.
- CREATED: 2026-10-18.

La instancia comprende la memoria y los procesos que permiten trabajar con Oracle. La base de datos está formada por los archivos persistentes. Al reiniciar la instancia cambia STARTUP_TIME, pero no el DBID ni la fecha de creación de la base.

Evidencia: `20261206T022729Z_05-instancia-y-base.spool.log`.

9. ¿Qué lee Oracle en NOMOUNT, en MOUNT y en OPEN? Relaciónalo con ORA-01507 y ORA-01219.

En NOMOUNT, Oracle lee el SPFILE, reserva la SGA e inicia los procesos de background. Todavía no ha abierto los control files, por eso consultar V$DATABASE produce ORA-01507.

En MOUNT, Oracle abre los control files y conoce la estructura de la base, incluidos sus datafiles. Sin embargo, todavía no ha abierto los archivos necesarios para acceder al diccionario de datos, por lo que consultar DBA_TABLES produce ORA-01219.

En OPEN, Oracle abre los datafiles y redo logs, dejando la base disponible para las operaciones normales. En nuestro experimento terminó en OPEN y ACTIVE, con FREEPDB1 en READ WRITE.

Evidencia: `20261206T025059Z_06-arranque-por-etapas.script.log`, errores ORA-01507 y ORA-01219.

10. ¿Por qué FREEPDB1 se abre sola tras ALTER DATABASE OPEN? ¿Qué harías si no lo hiciera?

FREEPDB1 se abre automáticamente porque tiene guardado su estado mediante ALTER PLUGGABLE DATABASE FREEPDB1 SAVE STATE. Esto permite que Oracle recuerde que debe abrir esa PDB cuando se inicia la base de datos.

Si no se abriera, consultaría V$PDBS para comprobar su estado y ejecutaría ALTER PLUGGABLE DATABASE FREEPDB1 OPEN. Después utilizaría ALTER PLUGGABLE DATABASE FREEPDB1 SAVE STATE para conservar ese comportamiento en futuros reinicios.

Evidencia: `20261206T025059Z_06-arranque-por-etapas.script.log`, donde FREEPDB1 aparece en READ WRITE y DBA_PDB_SAVED_STATES muestra OPEN.

11. Clasifica ORA-00800 y ORA-20013 del alert log: ¿alerta real o ruido conocido? Justifícalo.

El profesor clasifica ambos como avisos conocidos en este entorno de laboratorio.

ORA-00800 con Set Priority Failed aparece cuando Oracle intenta aumentar la prioridad de procesos como VKTM o LGWR y el contenedor no dispone de la capacidad CAP_SYS_NICE. En nuestra ejecución aparecieron ambos avisos, pero la base terminó abriéndose correctamente.

ORA-20013, relacionado con DBMS_QOPATCH, puede aparecer cuando Oracle no consigue consultar el inventario de parches dentro del contenedor. El PDF lo considera otro aviso conocido que no impide el funcionamiento normal.

En nuestra evidencia del arranque observamos ORA-00800, pero no ORA-20013. No debemos tratar todos los errores ORA como inofensivos: cualquier otro debe investigarse y estos avisos conocidos deben clasificarse y documentarse.

Evidencia: `20261206T025425Z_06-alert-log.script.log`, con los avisos ORA-00800 y la apertura correcta de FREEPDB1.

8.1.4. Parámetros

12. Diferencia entre V$PARAMETER y V$SPPARAMETER con el ejemplo de db_files de tu evidencia.

V$PARAMETER muestra los valores efectivos que utiliza actualmente la instancia. V$SPPARAMETER muestra los valores almacenados en el SPFILE para los arranques.

En nuestro experimento, db_files tenía el valor 200 en memoria. Al ejecutar ALTER SYSTEM SET db_files = 300 SCOPE = SPFILE, el valor de memoria permaneció en 200, pero el SPFILE mostró 300 como valor pendiente.

Después ejecutamos ALTER SYSTEM RESET db_files SCOPE = SPFILE y eliminamos ese valor explícito, conservando el valor efectivo 200.

Evidencia: `20261206T030041Z_07-parametros-cambios.script.log`.

13. ¿Qué hace SCOPE=BOTH y cuál es el SCOPE por defecto con SPFILE?

SCOPE=BOTH modifica inmediatamente el valor del parámetro en memoria y también lo guarda en el SPFILE. De esta manera, el cambio permanece después de reiniciar Oracle, siempre que el parámetro permita modificaciones dinámicas.

Cuando Oracle ha arrancado utilizando un SPFILE, SCOPE=BOTH es el alcance predeterminado de ALTER SYSTEM SET si no se especifica otro.

En nuestro experimento, open_cursors pasó a 500 tanto en memoria como en el SPFILE. Posteriormente lo restauramos a 300.

Evidencia: `20261206T030041Z_07-parametros-cambios.script.log`, apartado 2.

14. ¿Por qué PROCESSES rechaza el cambio en memoria aunque V$PARAMETER lo marque IMMEDIATE?

PROCESSES establece el número máximo de procesos que puede gestionar Oracle y afecta a estructuras internas reservadas durante el arranque de la instancia.

Aunque nuestra versión muestra ISSYS_MODIFIABLE = IMMEDIATE, el cambio en memoria fue rechazado con ORA-02097 y ORA-02095.

Por tanto, debemos tratar PROCESSES como un parámetro estático: modificarlo mediante SCOPE=SPFILE y reiniciar Oracle durante una ventana de mantenimiento.

Evidencia: `20261206T025811Z_07-parametros-lectura.spool.log` y `20261206T030041Z_07-parametros-cambios.script.log`.

15. ¿Para qué sirve versionar el PFILE? Explica configuration drift.

Versionar un PFILE permite conservar una representación legible de la configuración de Oracle y comparar sus cambios mediante Git.

Configuration drift, o deriva de configuración, ocurre cuando la configuración efectiva de un entorno cambia respecto a la configuración documentada o esperada, sin que exista un cambio registrado y controlado.

En el laboratorio exportamos un PFILE desde el SPFILE y otro desde la memoria. El primero contiene 32 líneas y el segundo 122, lo que permite observar diferencias entre los parámetros configurados explícitamente y los valores efectivos o derivados.

Evidencia: `20261206T030253Z_07-pfile.script.log`, `evidencia/config/initFREE_lab4.ora` y `evidencia/config/initFREE_lab4_memoria.ora`.

8.1.5. Memoria y procesos

16. ¿Qué modelo de gestión de memoria usa tu instancia? Justifícalo con tres parámetros.

Nuestra instancia utiliza ASMM, Automatic Shared Memory Management.

Lo justificamos con tres parámetros:
- memory_target = 0: no está activada la gestión automática conjunta mediante ese parámetro.
- sga_target = 1536M: Oracle administra automáticamente la distribución de memoria dentro de la SGA.
- pga_aggregate_target = 512M: la PGA se administra por separado mediante su propio objetivo.

Además, db_cache_size = 0 permite que ASMM decida el tamaño del Buffer Cache.

Evidencia: `20261206T033412Z_08-memoria.spool.log`, apartado 1.

17. Explica las cifras de tu experimento de caché: lecturas lógicas, físicas y tasa de acierto.

La tabla ACA_ESTUDIANTES contenía 20.000 filas y ocupaba 244 bloques según DBA_TABLES.

Después de vaciar el Buffer Cache, la primera ejecución devolvió 17.600 estudiantes activos, con 357 lecturas lógicas y 263 lecturas físicas.

La segunda ejecución devolvió los mismos 17.600 estudiantes activos, con 247 lecturas lógicas y 0 físicas.

Las lecturas lógicas representan accesos a bloques de datos a través de la memoria de Oracle, mientras que las físicas implican obtener bloques desde el almacenamiento.

La diferencia en lecturas lógicas entre ambas rondas puede deberse al trabajo adicional de la primera ejecución. Lo importante es que, una vez cargados los bloques en caché, la segunda consulta no necesitó lecturas físicas.

La tasa de acierto de la segunda ronda fue:

1 - (0 / 247) = 1 = 100 %.

Finalmente, V$BH mostró 245 bloques de ACA_ESTUDIANTES en caché. El profesor explica que la diferencia respecto a los 244 bloques de la tabla puede deberse a la cabecera del segmento.

Evidencia: `20261206T033550Z_08-experimento-cache.script.log`.

18. ¿Por qué no se suma el RSS de los procesos para saber la memoria de la instancia?

Porque RSS incluye páginas de memoria compartida, especialmente las correspondientes a la SGA, que pueden aparecer contabilizadas en varios procesos Oracle.

Si sumamos los valores RSS de todos los procesos de background, contaríamos varias veces parte de la misma memoria y obtendríamos una cifra superior al consumo real.

Para conocer la memoria utilizada debemos consultar V$SGA y V$PGASTAT o utilizar docker stats, como hicimos en las partes G y D.

Evidencia: `20261206T033412Z_08-memoria.spool.log` y `20261206T024231Z_05-instancia-so.script.log`.

19. Relaciona el SPID de LGWR de V$PROCESS con el PID de /proc. ¿Por qué docker top muestra otro número?

En nuestra consulta de Oracle, el proceso LGWR tenía SPID 5653.

Después ejecutamos 09-procesos-so.sh pasando ese identificador y encontramos el proceso db_lgwr_FREE con PID 5653 y RSS de 90 MB.

La coincidencia demuestra que V$PROCESS.SPID utiliza el identificador de proceso dentro del contenedor.

Docker top, en cambio, muestra el PID del anfitrión. Los números pueden ser distintos porque Docker utiliza espacios de nombres de procesos (PID namespaces).

Evidencia: `20261206T033733Z_09-procesos.spool.log` y `20261206T033839Z_09-procesos-so.script.log`.

20. ¿Qué hace PMON y qué hace SMON? Pon un ejemplo de cada uno.

PMON se ocupa de la limpieza de procesos y sesiones que terminan de forma anormal. Por ejemplo, si un usuario pierde la conexión mientras mantiene una transacción abierta, Oracle puede detectar el proceso huérfano, liberar recursos y realizar la limpieza necesaria.

SMON participa en la recuperación de la instancia. Por ejemplo, si Oracle se detiene inesperadamente, interviene en la recuperación necesaria durante el siguiente arranque utilizando la información de redo.

En nuestra instancia identificamos PMON con SPID 5609 y SMON con SPID 5657.

Evidencia: `20261206T033733Z_09-procesos.spool.log`.

8.1.6. Seguridad y trabajo profesional

21. ¿Por qué C##OPS_RO y no SYSTEM para observar? ¿Qué no puede hacer C##OPS_RO?

Utilizamos C##OPS_RO para aplicar el principio de mínimo privilegio: una cuenta de monitorización necesita consultar información, pero no disponer de todos los privilegios de una cuenta administrativa.

C##OPS_RO es un usuario común al que concedimos CREATE SESSION, SET CONTAINER y SELECT_CATALOG_ROLE. Puede conectarse y consultar vistas del catálogo y de la instancia, pero no tiene privilegios generales para modificar la configuración de Oracle, administrar usuarios o alterar los datos de negocio.

Esto reduce el riesgo de realizar operaciones administrativas por accidente durante una tarea de observación.

Evidencia: `20261206T022016Z_02-cuenta-observabilidad.script.log` y `scripts/lab4/02-cuenta-observabilidad.sql`.

22. ¿Qué dos vías de exposición de contraseñas corrige este laboratorio respecto al Lab 3?

La primera era la presencia de contraseñas reales de los usuarios ADMIN_* dentro de V000, que quedó registrada en el historial de Git. La corregimos mediante V003, convirtiendo esos usuarios en propietarios de esquema sin autenticación.

La segunda era el uso de la contraseña de SYS en la línea de comandos de 08-aplicar-migraciones.sh, donde podía quedar expuesta en la lista de procesos o el historial de la terminal.

La versión corregida utiliza autenticación del sistema operativo mediante `/ as sysdba`, evitando pasar esa contraseña como argumento.

Evidencia: `database/migrations/V003__cuentas_esquema_sin_password.sql`, `scripts/deployment/env/08-aplicar-migraciones.sh` y `04-V003__cuentas_esquema_sin_password.spool.log`.

Preguntas tipo examen — P1 a P12

P1. Copia consistente de la base de datos

Respuestas correctas: A y D.

- A: Una copia realizada después de SHUTDOWN IMMEDIATE es consistente porque Oracle ha cerrado correctamente la base y no requiere recuperación con redo.
- D: Al restaurar una copia en frío consistente de todos los archivos necesarios, la base puede abrirse directamente mediante STARTUP.

P2. Reubicación de un datafile

Respuesta correcta: B.

En una edición sin soporte para MOVE DATAFILE online, el procedimiento correcto consiste en poner el tablespace OFFLINE, copiar físicamente el archivo, actualizar su ruta mediante RENAME DATAFILE y devolver el tablespace a ONLINE.

P3. Diferencia entre instancia y base de datos

Respuestas correctas: A y C.

- A: STARTUP_TIME pertenece a V$INSTANCE y cambia cada vez que se inicia la instancia.
- C: CREATED pertenece a V$DATABASE y representa la fecha de creación de la base de datos, no la fecha de arranque.

P4. Operaciones permitidas en NOMOUNT

Respuestas correctas: A y C.

- A: V$PARAMETER puede consultarse en NOMOUNT porque los parámetros de la instancia ya están cargados en memoria.
- C: CREATE CONTROLFILE puede ejecutarse en NOMOUNT porque permite crear o recrear el archivo de control antes de montar la base.

P5. Etapa necesaria para activar ARCHIVELOG

Respuesta correcta: B.

ALTER DATABASE ARCHIVELOG debe ejecutarse con la base en estado MOUNT, antes de abrirla, porque cambiar el modo de archivado requiere que la base esté montada pero no abierta.

P6. ALTER SYSTEM SET sin SCOPE

Respuesta correcta: B.

Si Oracle ha arrancado con SPFILE y se modifica un parámetro dinámico como OPEN_CURSORS sin indicar SCOPE, el alcance predeterminado es BOTH, por lo que se actualiza tanto la memoria como el SPFILE.

P7. Modificar PROCESSES desde una PDB

Respuesta correcta: C.

La sentencia falla con ORA-65040 porque PROCESSES es un parámetro de instancia que no puede modificarse desde FREEPDB1; debe administrarse desde CDB$ROOT.

P8. Recuperación de un SPFILE incorrecto

Respuestas correctas: A y C.

- A: STARTUP PFILE='/ruta/init_bueno.ora' permite iniciar la instancia utilizando un archivo de parámetros válido en lugar del SPFILE defectuoso.
- C: CREATE SPFILE FROM PFILE='/ruta/init_bueno.ora' permite reconstruir el SPFILE a partir de una configuración válida.

P9. MEMORY_TARGET, SGA_TARGET y DB_CACHE_SIZE

Respuesta correcta: B.

Con MEMORY_TARGET = 0 y SGA_TARGET = 2G, Oracle utiliza ASMM para gestionar la SGA. DB_CACHE_SIZE = 512M establece un mínimo para el Buffer Cache, que Oracle puede aumentar automáticamente, pero no reducir por debajo de ese valor.

P10. Estructuras de memoria PGA

Respuestas correctas: A y D.

- A: El área de ordenación utilizada por una consulta ORDER BY puede formar parte de la PGA de un proceso servidor.
- D: La memoria de sesión de un servidor dedicado se mantiene dentro de la PGA, que es privada de ese proceso.

P11. Proceso responsable de completar un COMMIT

Respuesta correcta: C.

LGWR escribe los registros redo necesarios en los redo logs online y debe completar la escritura correspondiente antes de que un COMMIT síncrono confirme su finalización.

P12. Procesos obligatorios de Oracle

Respuestas correctas: B y D.

- B: PMON se encarga de la limpieza de procesos y sesiones que terminan anormalmente.
- D: SMON participa en la recuperación de la instancia y en otras tareas de mantenimiento interno de Oracle.
