# WF Cinema 🎬

**Aplicación de streaming desarrollada con Flutter y Firebase.**

WF Cinema es una aplicación que permite a los usuarios registrarse, iniciar sesión, explorar un catálogo de películas y reproducir contenido multimedia alojado en Firebase Storage. También incorpora un módulo de administración para gestionar la carga de videos, con acceso restringido a usuarios administradores.

🌐 **Aplicación publicada:** https://iii-moviles.github.io/wf_cinema/

📦 **Repositorio:** https://github.com/III-Moviles/wf_cinema

---

## 1. Características principales

### Usuarios
- Registro de nuevas cuentas.
- Inicio y cierre de sesión.
- Autenticación mediante Firebase Authentication.
- Registro de información de usuarios en Firebase Realtime Database.

### Catálogo de películas
- Visualización de películas disponibles.
- Información de cada película: título, categoría, año y sinopsis.
- Búsqueda y exploración del catálogo.
- Reproducción de videos desde Firebase Storage.

### Administración
- Acceso al módulo de administración reservado para usuarios autorizados.
- Verificación del rol administrativo mediante Firebase Custom Claims.
- Carga de videos a Firebase Storage.
- Actualización de las direcciones de los videos en Realtime Database.

### Seguridad
- Autenticación de usuarios.
- Restricción de carga de videos a administradores.
- Reglas de Firebase Storage para limitar las cargas a archivos MP4 menores de 50 MB.
- Acceso de lectura a videos mediante usuarios autenticados desde el SDK de Firebase.

---

## 2. Tecnologías utilizadas

| Tecnología | Función |
|---|---|
| Flutter | Desarrollo de la aplicación |
| Dart | Lenguaje de programación |
| Firebase Authentication | Registro e inicio de sesión |
| Firebase Realtime Database | Almacenamiento de usuarios y películas |
| Firebase Storage | Almacenamiento de videos |
| Firebase Custom Claims | Identificación de administradores |
| Git y GitHub | Control de versiones |
| GitHub Actions | Automatización de publicación |
| GitHub Pages | Alojamiento de la aplicación web |

---

## 3. Arquitectura general

La aplicación utiliza Flutter como interfaz principal y Firebase como plataforma de servicios en la nube.

```text
             WF CINEMA
                 |
              FLUTTER
                 |
       +---------+---------+
       |         |         |
   AUTHENTICATION  REALTIME  STORAGE
       |         DATABASE    |
       |           |         |
    Usuarios    Películas   Videos
       |
   Control de acceso
       |
   Administrador
       |
   Carga de videos
```

---

## 4. Requisitos

Para ejecutar el proyecto localmente se necesita:

- Flutter SDK.
- Dart SDK.
- Visual Studio Code o un editor compatible.
- Node.js y npm (para herramientas de Firebase cuando sean necesarias).
- Una cuenta de Firebase.
- Un navegador compatible con Flutter Web.

---

## 5. Instalación y ejecución

Clonar el repositorio:

```bash
git clone https://github.com/III-Moviles/wf_cinema.git
```

Ingresar al directorio:

```bash
cd wf_cinema
```

Instalar dependencias:

```bash
flutter pub get
```

Ejecutar el análisis:

```bash
flutter analyze
```

Iniciar la aplicación en el navegador:

```bash
flutter run -d web-server --web-hostname 127.0.0.1 --web-port 8085
```

Abrir en el navegador:

```text
http://127.0.0.1:8085
```

---

## 6. Configuración de Firebase

Para utilizar el proyecto con una instancia propia de Firebase:

1. Crear un proyecto en Firebase Console.
2. Habilitar Firebase Authentication con el proveedor Email/Password.
3. Crear una instancia de Firebase Realtime Database.
4. Habilitar Firebase Storage.
5. Configurar la aplicación Flutter con FlutterFire CLI.
6. Generar la configuración correspondiente mediante `flutterfire configure`.
7. Revisar y publicar las reglas de seguridad de Realtime Database y Storage.
8. Configurar los permisos administrativos mediante Firebase Admin SDK en un entorno de confianza.

**Importante:** la asignación de Custom Claims administrativos debe realizarse desde un entorno seguro con Firebase Admin SDK, nunca desde el cliente Flutter.

---

## 7. Estructura del proyecto

```text
wf_cinema/
│
├── android/
├── ios/
├── web/
├── assets/
│   └── videos/
│
├── lib/
│   ├── main.dart
│   ├── services/
│   │   ├── usuario_service.dart
│   │   ├── pelicula_service.dart
│   │   ├── storage_service.dart
│   │   ├── pelicula_storage_service.dart
│   │   └── carga_videos_service.dart
│   │
│   └── firebase_options.dart
│
├── .github/
│   └── workflows/
│       └── deploy.yml
│
├── pubspec.yaml
└── README.md
```

---

## 8. Compilación para Web

Para generar la versión de producción:

```bash
flutter build web --release --base-href "/wf_cinema/"
```

La compilación se genera en:

```text
build/web/
```

El repositorio utiliza GitHub Actions para automatizar la compilación y publicación cuando se actualiza la rama `master`.

---

## 9. Publicación

La aplicación está disponible públicamente mediante GitHub Pages:

**https://iii-moviles.github.io/wf_cinema/**

Repositorio de código fuente:

**https://github.com/III-Moviles/wf_cinema**

---

## 10. Verificación del proyecto

Se ejecutó el análisis estático de Flutter:

```bash
flutter analyze
```

Resultado:

```text
No issues found!
```

También se comprobó la compilación de producción para Flutter Web.

---

## 11. Autoría académica

**Proyecto:** WF Cinema – Aplicación de Streaming.

**Institución:** Instituto Tecnológico Superior Quito Metropolitano.

**Asignatura:** Aplicaciones Móviles III.

**Docente:** Ing. Zurita Montaguano Vanessa Noemi.

**Integrante:** Wladimir Vega Herrera.

**Período académico:** Noviembre 2026 – Marzo 2027.

---

## Licencia

Proyecto desarrollado con fines académicos y educativos.
