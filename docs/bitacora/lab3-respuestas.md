Laboratorio 3 — Respuestas de comprobación

1. Docker

1.1. ¿Qué diferencia hay entre una imagen y un contenedor? Usa como ejemplo lo que hiciste en los ejercicios G2 y G4.

Una imagen es una plantilla que contiene todo lo necesario para ejecutar una aplicación, mientras que un contenedor es una instancia creada a partir de esa imagen.

En el ejercicio G2 utilicé la imagen `hello-world` para crear un contenedor que mostraba un mensaje y terminaba. En G4 trabajé con un contenedor de Linux al que podía acceder mediante una terminal y ejecutar comandos.

La principal diferencia es que la imagen sirve como base y no se modifica al ejecutar el programa, mientras que el contenedor tiene su propio entorno de ejecución y puede realizar cambios en su sistema de archivos.

1.2. En el Ejercicio G5 el archivo nota.txt desapareció y en el G6 no. Explica por qué.

En el ejercicio G5 el archivo `nota.txt` se creó dentro del sistema de archivos de un contenedor. Al eliminar ese contenedor y crear uno nuevo, el archivo desapareció porque los cambios no formaban parte de la imagen original.

En el ejercicio G6 utilizamos un volumen de Docker, que permite almacenar información fuera del sistema de archivos propio del contenedor.

Por eso, aunque elimináramos el contenedor, el archivo seguía disponible al utilizar nuevamente el mismo volumen. Esta característica es fundamental para almacenar los datos de Oracle sin perderlos cuando necesitamos recrear su contenedor.

1.3. ¿Qué diferencia hay entre docker ps y docker ps -a, y qué significa STATUS = Exited (0)?

El comando docker ps muestra únicamente los contenedores que están ejecutándose en ese momento.

En cambio, docker ps -a muestra todos los contenedores, incluidos los que se encuentran detenidos.

Cuando aparece Exited (0), significa que el proceso principal del contenedor terminó y devolvió el código de salida 0, que normalmente indica una finalización correcta.

Por ejemplo, es normal encontrar ese estado después de ejecutar `hello-world`, porque su trabajo consiste en mostrar un mensaje y finalizar.

1.4. En -p 8181:8181, ¿qué número corresponde a tu equipo y cuál al contenedor? ¿Qué pasaría con -p 80:8080 en el ejercicio de nginx?

En Docker, la publicación de puertos sigue el formato "-p PUERTO_HOST:PUERTO_CONTENEDOR".

En -p 8181:8181, el primer número corresponde al puerto de mi equipo y el segundo al puerto dentro del contenedor.

Si utilizara -p 80:8080, las conexiones recibidas en el puerto 80 de mi equipo se dirigirían al puerto 8080 del contenedor, donde estaría escuchando nginx.

Esto permitiría acceder al servicio desde el navegador utilizando el puerto 80 del equipo, siempre que dicho puerto estuviera disponible.

1.5. ¿Por qué un contenedor de Oracle se queda en marcha y el de hello-world termina solo?

El contenedor de `hello-world` ejecuta un programa que muestra un mensaje y termina. Cuando finaliza su proceso principal, Docker detiene el contenedor.

Oracle funciona de manera diferente porque es un servidor de bases de datos. Necesita mantener sus procesos activos para recibir conexiones, ejecutar consultas y administrar la información.

Por eso, nuestro contenedor `oralab-26ai` permanece ejecutándose y Docker informa que se encuentra en estado `healthy`.

1.6. ¿Qué es el digest de una imagen y por qué lo registramos si ya sabemos que usamos :latest?

El digest es una identificación criptográfica que permite reconocer exactamente el contenido de una imagen de Docker.

La etiqueta `latest` no garantiza que siempre descarguemos la misma versión, porque puede actualizarse cuando el proveedor publique una imagen nueva.

Esto permite identificar de forma precisa la imagen utilizada y facilita que otro compañero pueda reproducir nuestro entorno con la misma versión.

1.7. ¿Qué comando borraría realmente los datos de Oracle? ¿Por qué docker rm oralab-26ai no lo hace?

Para eliminar los datos persistentes de nuestro entorno Oracle habría que eliminar el volumen "oralab-26ai-data", por ejemplo mediante "docker volume rm oralab-26ai-data", una vez que ningún contenedor lo esté utilizando.

El comando "docker rm oralab-26ai" elimina el contenedor, pero no elimina automáticamente el volumen con nombre en el que guardamos los archivos de la base de datos.

Esto significa que podemos recrear el contenedor y volver a conectar el mismo volumen para conservar la información.

Es importante no eliminar ese volumen por accidente, porque contiene las bases de datos y los esquemas creados durante el laboratorio.


2. Git, organización y evidencia

2.8. ¿Por qué este laboratorio se hace dentro del repositorio oracle-database-lab, con Issue, branch y Pull Request, en vez de en una carpeta aparte?

Porque el objetivo no es solamente instalar Oracle, sino documentar un entorno reproducible y trabajar siguiendo un flujo profesional de control de versiones.

El Issue #5 permite identificar la tarea y sus requisitos. La rama `chore/5-install-oracle-environment` mantiene los cambios separados de `main`, y los commits registran el avance de cada parte.

Finalmente, el Pull Request permite que otro compañero revise los archivos y las evidencias antes de incorporar los cambios a la rama principal.

Si realizáramos todo en una carpeta independiente, perderíamos parte de esa trazabilidad y dificultaríamos la revisión del trabajo.

2.9. ¿Qué diferencia hay entre source 00-config.sh y bash 00-config.sh? ¿Por qué usamos source?

Cuando utilizamos "bash 00-config.sh", Bash ejecuta el archivo en un proceso independiente. Las variables definidas dentro de ese proceso no permanecen disponibles en nuestra terminal cuando termina.

En cambio, "source 00-config.sh" ejecuta las instrucciones dentro de la sesión actual, por lo que las variables quedan disponibles para los comandos posteriores.

Por eso utilizamos "source scripts/deployment/env/00-config.sh" para cargar constantes como CONT_NAME, VOL_NAME, SERVICE_PDB y EVID.

De esta forma evitamos repetir manualmente los mismos valores en todos los comandos.

2.10. Explica cada parte del nombre 20260915T091230Z_02-docker.script.log.

El nombre sigue una convención que permite identificar cuándo se generó una evidencia y a qué actividad corresponde.

- 20260915: fecha, 15 de septiembre de 2026.
- T091230: hora, 09:12:30.
- Z: indica que la hora está expresada en UTC.
- 02: número de la evidencia dentro del laboratorio.
- docker: actividad que se está documentando.
- .script.log: archivo de texto que contiene la salida registrada de la ejecución.

2.11. ¿Para qué sirve .gitattributes y qué error evita?

El archivo .gitattributes permite establecer reglas sobre cómo Git debe tratar determinados archivos del repositorio.

En este laboratorio lo utilizamos para normalizar los finales de línea de los archivos .sh, .sql y .md, manteniendo el formato LF.

Esto es importante porque Windows y Linux pueden utilizar convenciones diferentes para los saltos de línea.

Sin esta configuración, un script creado o modificado desde Windows podría conservar caracteres CRLF y provocar errores de ejecución en Linux, como los relacionados con `\r`.

Además, evita que Git muestre cambios innecesarios cuando únicamente se modifica el formato de los saltos de línea.

2.12. ¿Por qué en este Pull Request elegimos Create a merge commit en lugar de Squash and merge?

Elegimos Create a merge commit porque queremos conservar el historial individual de los commits realizados durante cada parte del laboratorio.

Cada commit representa una etapa concreta, como la instalación de Docker, la creación del contenedor, las migraciones o la configuración de ORDS.

Con Squash and merge, todos esos commits se combinarían en uno solo y perderíamos la organización detallada del trabajo en el historial principal.

En cambio, Create a merge commit permite integrar los cambios conservando los commits originales, lo que facilita revisar el proceso y localizar posibles errores.

3. Seguridad

3.13. Describe las cuatro capas de la estrategia de contraseñas (Parte D) y qué pasaría si te saltas la primera.

La estrategia utilizada en el laboratorio tiene cuatro capas.

La primera consiste en configurar .gitignore para excluir config/.env y evitar que Git incluya el archivo que contiene las contraseñas reales.

La segunda consiste en crear config/.env.example, una plantilla que documenta las variables necesarias, pero solamente contiene valores ficticios.

La tercera consiste en guardar las contraseñas reales dentro de config/.env, que permanece exclusivamente en mi equipo.

La cuarta consiste en cargar esas variables durante la ejecución de los scripts, evitando escribir directamente las contraseñas en los comandos o archivos versionados.

Si omitiera la primera capa, existiría el riesgo de añadir accidentalmente config/.env a un commit y publicar las credenciales de administración de Oracle.

3.14. ¿Por qué no escribimos la contraseña directamente en el comando docker run, aunque el script no se suba a Git?

Porque una contraseña escrita directamente en un comando puede quedar almacenada en el historial de la terminal o aparecer en registros y mecanismos de inspección de procesos.

Aunque el script no se publique en GitHub, seguiría existiendo el riesgo de exponer la credencial dentro del equipo.

Por eso utilizamos variables cargadas desde config/.env, en lugar de escribir los valores reales en el código.

Esta medida reduce la exposición, aunque las variables de entorno también deben tratarse como información sensible y no deben mostrarse ni registrarse innecesariamente.

3.15. Si descubres tu contraseña en un commit ya publicado, ¿basta con borrarla en un commit nuevo? ¿Qué debes hacer?

No. Eliminar una contraseña mediante un commit nuevo no garantiza que desaparezca, porque continúa disponible en los commits anteriores del historial.

Lo primero que haría sería considerar esa contraseña comprometida y cambiarla inmediatamente.

Después informaría al docente o a los responsables del repositorio para coordinar la eliminación segura del secreto del historial de Git y revisar si existen otras copias.

También comprobaría que la nueva contraseña no vuelva a aparecer en los archivos, registros o commits.

---

4. Oracle y herramientas

4.16. ¿Por qué no usamos SPOOL ni @archivo.sql con sqlplus dentro del contenedor, y qué hicimos en su lugar?

Porque el SQL*Plus que utilizamos estaba instalado dentro del contenedor de Oracle, mientras que nuestros scripts y carpetas de evidencia estaban en Ubuntu, fuera del contenedor.

Por tanto, SQL*Plus no podía acceder directamente a las rutas de nuestro repositorio como si fueran archivos internos del contenedor.

Para solucionarlo, enviamos el contenido de los archivos SQL mediante la entrada estándar de docker exec -i, utilizando la redirección < o una tubería.

Después empleamos tee desde Ubuntu para guardar los resultados en la carpeta de evidencias del repositorio.

Posteriormente, cuando utilizamos SQLcl instalado directamente en Ubuntu, sí pudimos utilizar SPOOL para generar evidencias en el sistema de archivos local.

4.17. ¿Qué hace WHENEVER SQLERROR EXIT SQL.SQLCODE al inicio de V000 y V001, y qué pasaría sin esa línea?

La instrucción WHENEVER SQLERROR EXIT SQL.SQLCODE indica a SQL*Plus que debe detener la ejecución y finalizar con un código de error cuando se produzca un error SQL o PL/SQL no controlado.

Esto es importante porque las migraciones deben ejecutarse correctamente y en el orden establecido.

Sin esa instrucción, SQL*Plus podría continuar después de un error, dejando la base de datos parcialmente configurada y dando la impresión de que todo se ejecutó correctamente.

En nuestro laboratorio permitió preparar las migraciones V000 y V001 para que los fallos SQL interrumpieran el proceso.

4.18. ¿Qué es una migración y por qué V000 y V001 no se deben editar una vez aplicadas?

Una migración es un archivo que contiene cambios estructurales o de configuración de una base de datos y que se ejecuta siguiendo un orden determinado.

En nuestro laboratorio, V000 creó los tablespaces y usuarios de los cinco entornos de negocio, mientras que V001 creó sus tablas, restricciones e índices.

No debemos modificar esas migraciones después de aplicarlas porque otras instalaciones podrían haber ejecutado ya las versiones originales.

Si cambiáramos su contenido, existirían diferencias entre bases de datos que supuestamente tienen el mismo historial.

Lo correcto es crear una nueva migración versionada para introducir cambios posteriores.

4.19. ¿Por qué en SQL Developer se usa el servicio FREEPDB1 y no FREE ni un SID?

Porque FREEPDB1 identifica la base de datos conectable, o PDB, que utilizamos como entorno de trabajo.

En cambio, FREE identifica el contenedor raíz de la arquitectura multitenant de Oracle, destinado principalmente a tareas de administración general.

Si utilizáramos el servicio equivocado, podríamos conectarnos a un contenedor distinto del que contiene nuestros esquemas de negocio.

Por eso configuramos SQL Developer con localhost, puerto 1521 y el nombre del servicio FREEPDB1, seleccionando explícitamente la opción Service name en lugar de SID.

4.20. ¿Qué aporta SQLcl frente a SQL*Plus, y por qué un DBA debe dominar ambas?

SQL*Plus es una herramienta tradicional de Oracle que permite ejecutar consultas, scripts y tareas administrativas desde una terminal.

SQLcl ofrece funcionalidades modernas, como autocompletado, historial de comandos, formatos de salida más cómodos y conexiones guardadas.

Durante el laboratorio utilizamos SQL*Plus dentro del contenedor para verificar la base y ejecutar migraciones. Después instalamos SQLcl en Ubuntu para realizar conexiones y guardar una sesión mediante SPOOL.

Considero importante dominar ambas porque SQL*Plus está ampliamente disponible en entornos Oracle y SQLcl facilita el trabajo diario y la automatización moderna.

5. Entorno de trabajo

5.21. ¿Por qué el curso pasa de Git Bash a Ubuntu en WSL 2? Da al menos dos problemas concretos de Git Bash que desaparecen en Ubuntu.

El curso utiliza Ubuntu en WSL 2 porque proporciona un entorno Linux mucho más parecido al que se emplea para administrar servidores y bases de datos en empresas.

Uno de los problemas que teníamos con Git Bash era la ejecución de contenedores interactivos mediante docker run -it, que podía producir errores relacionados con la terminal, como not a TTY.

Otro problema era la diferencia entre rutas y herramientas de Windows y Linux, que podía complicar la ejecución de scripts diseñados para un sistema Unix.

Con Ubuntu podemos utilizar directamente Bash, las herramientas estándar de Linux, los permisos de archivos y Docker integrado con WSL 2.

Esto hace que los comandos del laboratorio sean más consistentes y se parezcan a los que utilizaríamos en un servidor real.

5.22. ¿Por qué clonamos el repositorio en ~/oracle-database-lab y no trabajamos sobre la carpeta de Windows (/mnt/c/...)? ¿Y por qué recomendamos bash frente a zsh para los scripts del curso?

Clonamos el repositorio en "~/oracle-database-lab" porque esa ruta pertenece al sistema de archivos nativo de Ubuntu en WSL 2.

Trabajar allí mejora la compatibilidad con los permisos de Linux, los enlaces simbólicos y las herramientas utilizadas durante el laboratorio. También evita parte de la sobrecarga de acceso a archivos que puede existir al trabajar desde WSL sobre el disco de Windows mediante `/mnt/c/`.

En cuanto a la terminal, utilizamos Bash porque es la shell de referencia del laboratorio y todos los scripts están preparados para ejecutarse con ella.

Aunque zsh también es una shell válida, existen diferencias de sintaxis y comportamiento que podrían provocar resultados distintos.

Por eso mantener Bash como entorno común facilita seguir las instrucciones del profesor y reproducir los ejercicios sin modificaciones adicionales.
