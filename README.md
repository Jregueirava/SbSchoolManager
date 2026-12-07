# SbSchoolManager
 
Sistema de gestión para una escuela de skate, compuesto por una **API REST** desarrollada con Spring Boot y una **aplicación multiplataforma** desarrollada con Flutter.
 
***
 
## Tabla de contenidos
 
- [Requisitos previos](#requisitos-previos)
- [Estructura del proyecto](#estructura-del-proyecto)
- [Clonar el repositorio](#clonar-el-repositorio)
- [Configurar variables de entorno](#configurar-variables-de-entorno)
- [Configurar y levantar la base de datos con Docker](#configurar-y-levantar-la-base-de-datos-con-docker)
- [Configurar el backend (Spring Boot)](#configurar-el-backend-spring-boot)
- [Ejecutar el backend](#ejecutar-el-backend)
- [Configurar y ejecutar el frontend (Flutter)](#configurar-y-ejecutar-el-frontend-flutter)
- [Arquitectura del frontend](#arquitectura-del-frontend)
- [Pantallas de la aplicación](#pantallas-de-la-aplicación)
- [Informe PDF de alquileres](#informe-pdf-de-alquileres)
- [Reglas de negocio de la aplicación](#reglas-de-negocio-de-la-aplicación)
- [Endpoints disponibles](#endpoints-disponibles)
- [Solución de problemas](#solución-de-problemas)
- [Tecnologías utilizadas](#tecnologías-utilizadas)
 
***
 
## Requisitos previos
 
Antes de comenzar, asegúrate de tener instalado en tu máquina:
 
| Herramienta | Versión recomendada |
|---|---|
| **Java JDK** | 25 |
| **Maven** | 3.9+ |
| **Docker Desktop** | Última estable |
| **Flutter SDK** | 3.x (incluye Dart) |
| **Git** | Última estable |
| **IntelliJ IDEA** | Última estable (backend) |
| **Visual Studio Code** | Última estable (frontend, con las extensiones *Flutter* y *Dart*) |
| **Android Studio** | Última estable (emulador Android y SDK) |
 
> **Nota:** Docker Desktop debe estar ejecutándose antes de levantar la base de datos.
 
***
 
## Estructura del proyecto
 
```
SbSchoolManager/
├── sbschoolmanager-api/        ← Backend Spring Boot
│   ├── src/
│   │   └── main/
│   │       ├── java/com/sbschoolmanager/
│   │       │   ├── controller/
│   │       │   ├── service/
│   │       │   ├── repository/
│   │       │   └── model/
│   │       └── resources/
│   │           ├── application.properties
│   │           └── application-local.properties   ← NO incluido en el repo
│   ├── docker-compose.yml                         ← NO incluido en el repo
│   ├── docker-compose.example.yml                 ← Plantilla de referencia
│   └── pom.xml
└── sbschoolmanager_app/        ← Frontend Flutter
    ├── android/ ios/ linux/ macos/ ...   ← Carpetas de plataforma (las genera Flutter)
    ├── lib/
    │   ├── config/             ← Configuración y catálogos fijos
    │   ├── core/               ← Código común (red, errores, utilidades, widgets base)
    │   ├── models/             ← Modelos de datos
    │   ├── screens/            ← Pantallas
    │   ├── services/           ← Comunicación con la API y generación del PDF
    │   ├── shared/             ← Widgets reutilizables
    │   └── main.dart
    ├── test/
    └── pubspec.yaml
```
 
***
 
## Clonar el repositorio
 
Abre una terminal y ejecuta:
 
```bash
git clone https://github.com/tu-usuario/SbSchoolManager.git
cd SbSchoolManager
```
 
> Sustituye `tu-usuario` por tu nombre de usuario real de GitHub.
 
***
 
## Configurar variables de entorno
 
Los archivos con credenciales **no están incluidos en el repositorio** por seguridad. Debes crearlos manualmente siguiendo los pasos a continuación.
 
### Archivos que debes crear tú (no están en el repo)
 
```
sbschoolmanager-api/docker-compose.yml
sbschoolmanager-api/src/main/resources/application-local.properties
```
 
> Estos archivos están listados en el `.gitignore` del proyecto para que nunca se suban accidentalmente.
 
***
 
## Configurar y levantar la base de datos con Docker
 
### Paso 1 — Crear el archivo `docker-compose.yml`
 
Dentro de la carpeta `sbschoolmanager-api/`, crea un archivo llamado `docker-compose.yml`.
 
Puedes usar el archivo de plantilla `docker-compose.example.yml` incluido en el repositorio como referencia:
 
```bash
cp docker-compose.example.yml docker-compose.yml
```
 
A continuación, edita `docker-compose.yml` con tus propios valores de configuración (nombre de base de datos, usuario y contraseña).
 
### Paso 2 — Levantar el contenedor
 
Desde la carpeta `sbschoolmanager-api/`, ejecuta:
 
```bash
docker compose up -d
```
 
El flag `-d` lo ejecuta en segundo plano. Para comprobar que el contenedor está activo:
 
```bash
docker ps
```
 
Deberías ver el contenedor de la base de datos con estado `Up`.
 
### Paso 3 — Detener el contenedor (cuando termines)
 
```bash
docker compose down
```
 
> **Importante:** Los datos persisten gracias al volumen de Docker. Al volver a ejecutar `docker compose up -d`, la base de datos conservará todos los registros anteriores.
 
***
 
## Configurar el backend (Spring Boot)
 
### Paso 1 — Crear `application-local.properties`
 
El proyecto usa un perfil `local` para el entorno de desarrollo. Crea el archivo en:
 
```
sbschoolmanager-api/src/main/resources/application-local.properties
```
 
El contenido debe coincidir con los valores que hayas definido en tu `docker-compose.yml`:
 
```properties
spring.datasource.url=jdbc:mysql://localhost:PUERTO/NOMBRE_BASE_DE_DATOS
spring.datasource.username=TU_USUARIO
spring.datasource.password=TU_CONTRASEÑA
spring.datasource.driver-class-name=com.mysql.cj.jdbc.Driver
 
spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=true
```
 
> Sustituye `PUERTO`, `NOMBRE_BASE_DE_DATOS`, `TU_USUARIO` y `TU_CONTRASEÑA` por los valores reales de tu entorno.
 
### Paso 2 — Revisar `application.properties`
 
El archivo principal ya está incluido en el repositorio y activa el perfil `local` automáticamente:
 
```properties
spring.application.name=sbschoolmanager-api
spring.profiles.active=local
```
 
***
 
## Ejecutar el backend
 
### — Desde IntelliJ IDEA
 
1. Abre IntelliJ IDEA y selecciona **File → Open** → carpeta `sbschoolmanager-api/`
2. Espera a que Maven descargue todas las dependencias
3. Localiza la clase principal `SbschoolmanagerApiApplication.java`
4. Haz clic en el botón **Run** (o pulsa `Shift + F10`)
 
### Verificar que arrancó correctamente
 
En los logs deberías ver:
 
```
Started SbschoolmanagerApiApplication in X.XXX seconds
Tomcat started on port 8080
```
 
La API estará disponible en: **`http://localhost:8080`**
 
> **Nota:** La base de datos Docker debe estar levantada **antes** de arrancar Spring Boot, de lo contrario obtendrás un error de conexión `Communications link failure`.
 
***
 
## Configurar y ejecutar el frontend (Flutter)
 
La aplicación Flutter es el cliente de la API: muestra pantallas, envía las peticiones al backend y presenta los datos. **Por sí sola no funciona: el backend y la base de datos deben estar en marcha antes de abrirla.**
 
### Paso 1 — Comprobar la instalación de Flutter
 
Abre una terminal y ejecuta:
 
```bash
flutter doctor
```
 
Este comando revisa que Flutter, Dart, Android Studio y el resto de herramientas estén bien instalados. Cada línea con un ✓ verde está correcta. Si aparece alguna ✗ roja, sigue las indicaciones que muestra el propio comando.
 
### Paso 2 — Abrir el proyecto en Visual Studio Code
 
1. Abre Visual Studio Code.
2. Instala las extensiones **Flutter** y **Dart** (pestaña *Extensions*, `Ctrl + Shift + X`).
3. Selecciona **File → Open Folder** y elige la carpeta `sbschoolmanager_app/`.
 
> Abre directamente la carpeta de la app (la que contiene `pubspec.yaml`), no la carpeta raíz del repositorio.
 
### Paso 3 — Descargar las dependencias
 
Desde la carpeta `sbschoolmanager_app/`, ejecuta:
 
```bash
flutter pub get
```
 
Esto lee el archivo `pubspec.yaml` y descarga los paquetes que usa la app (equivale a lo que hace Maven en el backend).
 
### Paso 4 — Configurar la dirección de la API
 
Todas las direcciones de la API están en un único sitio: la clase `ApiConfig` (carpeta `lib/config/`). Ahí se define la dirección base del servidor, y de ella cuelgan las rutas de cada entidad (por ejemplo `ApiConfig.profesores` o `ApiConfig.grupos`).
 
La dirección base depende de **dónde ejecutes la app**:
 
| Dónde ejecutas la app | Dirección base |
|---|---|
| Emulador de Android | `http://10.0.2.2:8080` |
| Simulador de iOS, escritorio (Windows/macOS/Linux) o navegador | `http://localhost:8080` |
| Móvil físico (misma red Wi-Fi que el ordenador) | `http://IP_DE_TU_ORDENADOR:8080` |
 
> **¿Por qué `10.0.2.2`?** Dentro del emulador de Android, `localhost` es el propio emulador, no tu ordenador. `10.0.2.2` es la dirección especial que apunta al ordenador que lo ejecuta.
 
### Paso 5 — Elegir dispositivo y ejecutar
 
1. Arranca un emulador desde Android Studio (**Device Manager**) o conecta un móvil con la depuración USB activada.
2. En VS Code, abajo a la derecha, pulsa el nombre del dispositivo y elige el que quieras usar.
3. Pulsa `F5` (o **Run → Start Debugging**).
 
También puedes hacerlo desde la terminal:
 
```bash
flutter devices      # lista los dispositivos disponibles
flutter run          # ejecuta la app en el dispositivo elegido
```
 
Mientras la app está en ejecución, pulsa `r` en la terminal para recargar los cambios al instante (*hot reload*) o `R` para reiniciarla (*hot restart*).
 
### Paso 6 — Comprobar que funciona
 
La app debe abrir la pantalla de inicio con los contadores (alumnos, profesores, clases) y el horario del día. Si se muestran en cero o aparece un mensaje de error de conexión, revisa la sección [Solución de problemas](#solución-de-problemas).
 
***
 
## Arquitectura del frontend
 
El código está organizado en capas. Cada carpeta tiene una única responsabilidad, de modo que cambiar una parte no obliga a tocar las demás.
 
```
lib/
├── config/
│   ├── api_config.dart            ← URLs de la API
│   ├── app_colors.dart            ← Paleta de colores (clase AppColors)
│   ├── dias_semana.dart           ← Catálogo: días de la semana
│   ├── duracion_clase.dart        ← Catálogo: duraciones de clase
│   ├── niveles_grupo.dart         ← Catálogo: niveles de grupo
│   ├── tipo_clase.dart            ← Catálogo: tipos de clase
│   └── tipo_material.dart         ← Catálogo: tipos de material
├── core/
│   ├── errors/
│   │   └── app_exception.dart     ← Excepciones propias
│   ├── network/
│   │   └── http_client.dart       ← Cliente HTTP común
│   ├── utils/
│   │   ├── alquilar_calculos.dart ← Cálculo de días y totales de un alquiler
│   │   └── fecha_formato.dart     ← Formato de fechas para pantalla
│   └── widgets/
│       ├── async_builder.dart         ← Widget que gestiona carga / error / datos
│       └── error_handler_mixin.dart   ← Gestión de errores en pantallas
├── models/                        ← Alumno, Profesor, Grupo, ClaseSkate, Horario, Material, Alquilar...
├── screens/
│   ├── alumnos/
│   ├── clases/
│   ├── grupos/
│   ├── horarios/
│   ├── materiales/
│   ├── profesores/
│   └── home_screen.dart
├── services/                      ← AlumnoService, ProfesorService, AlquilarService, PdfService...
├── shared/
│   └── widgets/                   ← stat_chip, menu_card, horario_hoy_card
└── main.dart
```
 
### Qué hace cada capa
 
| Capa | Responsabilidad |
|---|---|
| **config** | Datos fijos de configuración: direcciones de la API (`ApiConfig`), colores (`AppColors`) y los catálogos fijos (días de la semana, duraciones y tipos de clase, niveles de grupo y tipos de material). Si cambia una URL, un color o una opción de un desplegable, solo se modifica aquí. |
| **core** | Piezas comunes: el cliente HTTP, las excepciones propias, utilidades (`alquilar_calculos` y `fecha_formato`) y widgets base (`async_builder` y `error_handler_mixin`). |
| **models** | Clases Dart que representan los datos de la API (un `Alumno`, un `Profesor`...). Convierten el JSON recibido en objetos y viceversa. |
| **services** | Hacen las peticiones a la API (`obtenerTodos`, `crear`, `actualizar`, `eliminar`...) y devuelven modelos. Las pantallas nunca llaman a la API directamente. |
| **screens** | Lo que ve el usuario. Piden los datos a un *service* y los dibujan. |
| **shared/widgets** | Componentes visuales reutilizados en varias pantallas. |
 
### Flujo de una operación (ejemplo: listar profesores)
 
1. La pantalla `ProfesorListScreen` llama a `ProfesorService.obtenerTodos()`.
2. El servicio pide la URL a `ApiConfig.profesores` y hace la petición con el cliente HTTP.
3. La API responde con JSON.
4. El servicio convierte cada elemento del JSON en un objeto `Profesor`.
5. La pantalla recibe la lista de `Profesor` y la dibuja.
 
### Modelos principales
 
Los nombres de los campos en Dart siguen la convención `lowerCamelCase`; el modelo se relaciona con las tablas de la base de datos.
 
| Modelo | Campos |
|---|---|
| `Alumno` | `codAlumno`, `nombre`, `apellido`, `dni`, `edad`, `datosPadres` (opcional) |
| `Profesor` | `codProfesor`, `nombre`, `apellido`, `dni`, `anosExperiencia` |
| `Grupo` | `codGrupo`, `alumno`, `nivel` |
| `ClaseSkate` | `codClaseSkate`, `profesor`, `tipoClase`, `tarifa` |
| `Horario` | `codHorario`, `claseSkate`, `dia`, `hora`, `fecha` |
| `Material` | `codMaterial`, `alumno`, `tipoMaterial`, `precio`, `tiempo` |
 
> Los campos de código (`codAlumno`, `codProfesor`...) son opcionales (`int?`): al crear un registro nuevo todavía no tienen valor, lo asigna la base de datos.
 
### Gestión de errores
 
- Las excepciones propias están en `core/errors/app_exception.dart`: `AppException` (con un `mensaje`), `NetworkException`, `ValidationException` y `ServerException`.
- `AsyncBuilder` (`core/widgets/async_builder.dart`) es un widget reutilizable para las pantallas que cargan datos de la API.
- El mixin `ErrorHandlerMixin` (`core/widgets/error_handler_mixin.dart`) ofrece a las pantallas el método `ejecutarConManejo`, que ejecuta una operación, captura sus errores y los muestra al usuario, además de la variable `guardando` para bloquear el botón mientras se guarda.
 
### Paquetes utilizados
 
| Paquete | Para qué se usa |
|---|---|
| `http` | Comunicación con la API REST |
| `pdf` | Construir el documento PDF del informe de alquileres |
| `printing` | Descargar las fuentes Roboto del PDF, previsualizarlo (`PdfPreview`) y compartirlo en web |
| `share_plus` | Compartir el PDF desde el menú del sistema en móvil y escritorio |
 
***
 
## Pantallas de la aplicación
 
| Pantalla | Qué permite hacer |
|---|---|
| **Inicio** (`HomeScreen`) | Muestra contadores de alumnos, profesores y clases, el horario de hoy y el menú de acceso a las demás secciones. |
| **Alumnos** (lista y formulario) | Listar, crear, editar y eliminar alumnos (con confirmación antes de borrar). Al crear un alumno se elige su nivel y se crea su grupo. |
| **Detalle de alumno** | Muestra sus grupos, sus clases contratadas y sus alquileres. Desde aquí se contrata una clase, se alquila material y se genera el informe de alquileres. |
| **Profesores** | Listar, crear y eliminar profesores (con confirmación antes de borrar). |
| **Clases** | Listar, crear, editar y eliminar clases de skate. |
| **Horarios** | Lista de horarios (día, fecha y hora) y horario semanal. |
| **Materiales** | Listar, crear, editar y eliminar materiales. |
| **Alquilar material** | Asocia un material a un alumno durante un periodo. |
| **Contratar clase** | Asocia un alumno a una clase. |
| **Informe de alquileres** (`InformeAlquilerScreen`) | Muestra los alquileres de un alumno con su total, y permite generar, previsualizar y compartir el informe en PDF (ver [Informe PDF de alquileres](#informe-pdf-de-alquileres)). |
 
***
 
## Informe PDF de alquileres
 
El informe se genera en dos piezas que trabajan juntas: un **servicio** que construye el PDF y una **pantalla** que lo muestra y lo comparte.
 
### `PdfService` (`lib/services/pdf_service.dart`)
 
- El método `generarInformeAlquilerBytes(alumno, alquileres)` construye el documento y devuelve los bytes del PDF (`Uint8List`). **No guarda ningún archivo en el dispositivo**: el PDF vive en memoria hasta que se previsualiza o se comparte.
- Usa las fuentes **Roboto** (regular y negrita) descargadas con `PdfGoogleFonts`, del paquete `printing`. Por eso **necesita conexión a Internet** la primera vez que se genera.
- El documento es un A4 con varias páginas si hace falta (`MultiPage`) y se divide en bloques, cada uno en su propio método privado:
 
| Bloque | Contenido |
|---|---|
| Cabecera | Nombre de la escuela y título "Informe de material alquilado" |
| Datos del alumno | Nombre, DNI y edad |
| Detalle de alquileres | Tabla con material, fecha de inicio, fecha de fin, días, precio por día y total |
| Resumen | Total a pagar de todos los alquileres |
| Pie de página | Fecha de generación y número de página ("Página X de Y") |
 
- Los importes y los días vienen de cada objeto `Alquilar` (`alquilar.dias` y `alquilar.total`), apoyados en `core/utils/alquilar_calculos.dart`. Las fechas se formatean con `FechaFormato.paraPantalla`.
 
### `InformeAlquilerScreen` (`lib/screens/materiales/`)
 
Pantalla a la que se llega desde el detalle del alumno.
 
1. Al abrirse pide los alquileres del alumno con `AlquilarService.obtenerPorAlumno`. Mientras carga muestra un indicador; si falla, un mensaje con el botón **Reintentar**; si no hay alquileres, un aviso de que el alumno no tiene ninguno.
2. Con datos, muestra una **tarjeta resumen** (alumno, número de alquileres y total) y la **lista de alquileres** con fechas, días, precio por día e importe.
3. La **barra inferior** ofrece dos botones:
   - **Generar PDF**: crea el PDF y abre la previsualización. Una vez generado, el botón pasa a llamarse **Ver PDF** y reutiliza el mismo documento.
   - **Enviar email**: genera el PDF si aún no existe y abre el menú de compartir del sistema con el archivo adjunto, un asunto y un texto ya rellenados. En la **web** descarga el PDF en su lugar.
4. La **previsualización** (`PdfPreview`) permite ver el documento, imprimirlo y compartirlo desde el icono de la barra superior.
 
> Esta pantalla abre el menú de compartir del sistema: desde él se elige la aplicación de correo (u otra). No envía el correo directamente.
 
***
 
## Reglas de negocio de la aplicación
 
### Alumnos
- El campo **datos de los padres** se bloquea cuando el alumno tiene 18 años o más.
- El **nivel** se elige en un desplegable y con él se crea el grupo del alumno.
- Antes de eliminar un alumno se pide confirmación (*Cancelar / Aceptar*).
 
### Clases
- El **tipo** de clase se elige entre `Ramp` y `Street`.
- La **duración** se elige entre 1 hora, 1 hora y media o 2 horas.
- La **tarifa se calcula automáticamente** según la duración:
 
| Duración | Tarifa |
|---|---|
| 1 hora | 10 € |
| 1 hora y media | 15 € |
| 2 horas | 20 € |
 
- Cada clase es una **sesión puntual de un fin de semana**. Si hay otra clase el fin de semana siguiente, se crea otra clase.
 
### Horarios
- Cada horario guarda la **fecha concreta** de la sesión (no se calcula a partir del día de la semana).
- La lista muestra la fecha en formato `dd/mm/aaaa` junto al día y la hora.
 
### Contratar clase
- No se eligen fechas manualmente: al elegir la clase se muestran sus horarios (día, fecha y hora) y la fecha de la contratación sale del horario de la clase.
- Un alumno solo puede contratar **una vez** cada clase.
 
### Material y alquileres
- El material se elige de un **catálogo fijo** y el precio por día se rellena automáticamente:
 
| Material | Precio por día |
|---|---|
| Casco | 8 € |
| Rodilleras | 5 € |
| Coderas | 5 € |
| Skateboard | 10 € |
| Pack (casco, rodilleras y coderas) | 15 € |
 
- El tiempo de alquiler se elige al crear el alquiler, no al crear el material.
- **No se puede eliminar** un material con un alquiler vigente. Solo se permite durante los **5 primeros minutos** después de crear el alquiler.
- El **informe PDF** calcula el total de cada alquiler como `días × precio del material`, y el total general es la suma de todos ellos.
 
***
 
## Endpoints disponibles
 
Una vez arrancado el backend, puedes probar los endpoints desde **Postman** o el navegador:
 
| Entidad | Base URL | Métodos |
|---|---|---|
| Alumnos | `http://localhost:8080/api/alumnos` | GET, POST, PUT, DELETE |
| Profesores | `http://localhost:8080/api/profesores` | GET, POST, PUT, DELETE |
| Clases de skate | `http://localhost:8080/api/clases` | GET, POST, PUT, DELETE |
| Grupos | `http://localhost:8080/api/grupos` | GET, POST, PUT, DELETE |
| Horarios | `http://localhost:8080/api/horarios` | GET, POST, PUT, DELETE |
| Materiales | `http://localhost:8080/api/materiales` | GET, POST, PUT, DELETE |
| Alquilar | `http://localhost:8080/api/alquilar` | POST, DELETE |
| Contratar | `http://localhost:8080/api/contratar` | POST, DELETE |
 
### Endpoints de búsqueda adicionales
 
```
GET /api/clases/profesor/{codProfesor}
GET /api/grupos/alumno/{codAlumno}
GET /api/horarios/clase/{codClase}
GET /api/materiales/alumno/{codAlumno}
```
 
***
 
## Solución de problemas
 
| Problema | Causa probable | Solución |
|---|---|---|
| La app no carga datos o muestra error de conexión | El backend o Docker no están en marcha | Levanta Docker (`docker compose up -d`) y arranca el backend antes de abrir la app. |
| En el emulador de Android no conecta | Se está usando `localhost` | Usa `http://10.0.2.2:8080` en `ApiConfig`. |
| En el móvil físico no conecta | El móvil y el ordenador no están en la misma red, o el firewall bloquea el puerto 8080 | Conéctalos a la misma Wi-Fi, usa la IP del ordenador y permite el puerto 8080 en el firewall. |
| En Android aparece un error de tráfico `http` no permitido | Android bloquea por defecto las conexiones sin cifrar (`http`) | En `android/app/src/main/AndroidManifest.xml`, dentro de la etiqueta `<application>`, añade `android:usesCleartextTraffic="true"` (solo para desarrollo). |
| En un build de Android release no hay conexión | Falta el permiso de Internet | Añade `<uses-permission android:name="android.permission.INTERNET"/>` en `AndroidManifest.xml`. |
| El PDF no se genera y aparece un error de fuentes | `PdfGoogleFonts` descarga Roboto de Internet y no hay conexión | Comprueba la conexión del dispositivo y vuelve a pulsar **Generar PDF**. |
| El desplegable de material está vacío al alquilar | No hay materiales creados | Crea primero materiales desde la sección **Materiales**. |
| Error `Communications link failure` en el backend | La base de datos Docker no está levantada | Ejecuta `docker compose up -d` antes de arrancar Spring Boot. |
| Cambios en Java que no se reflejan en Docker | La imagen del backend no se ha reconstruido | Ejecuta `./mvnw clean package -DskipTests` y luego `docker compose up -d --build`. |
 
***
 
## Tecnologías utilizadas
 
### Backend
- **Java 25**
- **Spring Boot 4.x** — framework principal
- **Spring Data JPA + Hibernate** — capa de persistencia
- **MySQL 8** — base de datos relacional
- **Docker + Docker Compose** — contenerización de la base de datos
- **HikariCP** — pool de conexiones
- **Maven** — gestión de dependencias
 
### Frontend
- **Flutter SDK 3.x**
- **Dart**
- **Paquete `http`** — comunicación con la API REST
- **Paquete `pdf`** — generación de informes en PDF
- **Paquete `printing`** — fuentes, previsualización e impresión del PDF
- **Paquete `share_plus`** — compartir el PDF desde el sistema
 
***
 
## ⚠️ Nota de seguridad
 
Las credenciales presentes en commits anteriores han sido
invalidadas y sustituidas por nuevas. Los archivos sensibles
están correctamente excluidos mediante `.gitignore` desde
el commit [fecha]. Para configurar el proyecto localmente,
consulta los archivos `.example` incluidos en el repositorio.
 
## Autor
 
Desarrollado por **JESÚS REGUEIRA VÁZQUEZ** como proyecto final del ciclo de Desarrollo de Aplicaciones Multiplataforma (DAM).
