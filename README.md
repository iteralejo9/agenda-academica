# Agenda académica en la nube

Aplicación móvil en **Flutter** para gestionar tareas académicas guardadas en **Cloud Firestore**, con inicio de sesión de **Firebase Authentication**, reglas de seguridad por usuario y funcionamiento sin conexión.

Actividad formativa #1: Introducción a los servicios en la nube y gestión de bases de datos en la nube para aplicaciones móviles.

## Funcionalidades

| # | Requisito | Dónde está |
|---|-----------|------------|
| 1 | Iniciar sesión con dos cuentas de prueba | `lib/screens/login_screen.dart`, `lib/services/auth_service.dart` |
| 2 | Crear una tarea | `lib/screens/tarea_form_screen.dart` → `TareaService.crear` |
| 3 | Consultar las tareas del usuario autenticado (tiempo real) | `TareaService.tareasDelUsuario` |
| 4 | Cambiar una tarea a «completa» | Checkbox en el listado → `TareaService.cambiarEstado` |
| 5 | Eliminar con confirmación | Diálogo en `tareas_screen.dart` → `TareaService.eliminar` |
| 6 | Restringir el acceso a tareas de otros usuarios | `firestore.rules` (en el servidor) |
| 7 | Mensajes de carga, error y ausencia de datos | `StreamBuilder` de `tareas_screen.dart` |
| + | Aviso de desconexión, guardado offline y sincronización | `banner_conexion.dart`, caché de Firestore en `main.dart` |
| + | Prueba de acceso a una tarea ajena | Menú ⋮ → «Probar acceso a tarea ajena» |

## Modelo de datos

Colección `tareas`, un documento por tarea:

```
tareas/{tareaId}
  ownerId       string     uid del propietario (Firebase Auth)
  titulo        string     1 a 120 caracteres
  estado        string     "pendiente" | "completa"
  fechaLimite   timestamp  fecha de entrega
  creadoEn      timestamp  serverTimestamp()
  actualizadoEn timestamp  serverTimestamp()
```

El **identificador** es el id del documento (`tareaId`), que se genera en el dispositivo con `collection.doc()`. Por eso una tarea creada sin conexión ya tiene id.

## Estructura

```
lib/
  main.dart                     inicialización de Firebase + caché offline
  models/tarea.dart             modelo, validación del título
  services/auth_service.dart    inicio/cierre de sesión
  services/tarea_service.dart   CRUD en Firestore
  services/conectividad_service.dart  detección de red (modo avión)
  screens/login_screen.dart     pantalla 1
  screens/tareas_screen.dart    pantalla 2
  screens/tarea_form_screen.dart pantalla 3
  widgets/banner_conexion.dart  aviso de desconexión
firestore.rules                 reglas de seguridad
test/tarea_test.dart            pruebas del modelo
test/banner_conexion_test.dart  prueba del aviso de desconexión
docs/                           respuestas y registro de pruebas
```

## Cómo ejecutarlo

Requisitos: Flutter 3.50 o superior, Android Studio con un emulador o un teléfono Android, y una cuenta de Google.

1. **Descargar dependencias** (probado con Flutter 3.50.4, Android SDK 36, `minSdk = 23`):
   ```bash
   flutter pub get
   ```

2. **Crear el proyecto en Firebase** (https://console.firebase.google.com):
   - *Authentication* → *Método de acceso* → habilitar **Correo electrónico/contraseña**.
   - *Authentication* → *Usuarios* → agregar las dos cuentas de prueba:
     `estudiante.a@agenda.test` y `estudiante.b@agenda.test` (con la contraseña que elijan; no la suban al repositorio).
   - *Firestore Database* → crear base de datos en **modo producción**.

3. **Conectar la app con Firebase**:
   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure      # genera lib/firebase_options.dart
   ```

4. **Publicar las reglas de seguridad**:
   ```bash
   firebase use --add          # elegir el proyecto
   firebase deploy --only firestore:rules
   ```
   (O copiar el contenido de `firestore.rules` en *Firestore → Reglas* y pulsar *Publicar*.)

5. **Ejecutar**:
   ```bash
   flutter test
   flutter run
   ```

### Si el emulador va lento

- En `~/.android/avd/<nombre>.avd/config.ini`: `hw.gpu.enabled=yes`, `hw.gpu.mode=host`, `hw.ramSize=3G` y pantalla de 720x1600 (densidad 280).
- Dejar el emulador abierto y usar *hot reload* (tecla `r` en `flutter run`) en vez de volver a compilar.
- Para ver la fluidez real, usar un teléfono con `flutter run --release`: el modo debug siempre es más lento.
- Cerrar juegos y programas pesados mientras se prueba.

## Seguridad

- Los permisos se aplican con **reglas de Firestore** en el servidor; la app además filtra por `ownerId`, pero eso solo es comodidad, no protección.
- Las reglas validan también el dato: título vacío o de más de 120 caracteres, estado distinto de `pendiente`/`completa` o cambio de propietario se rechazan.
- `lib/firebase_options.dart` y `google-services.json` están en `.gitignore`. No hay contraseñas en el código.

## Sin conexión

- `persistenceEnabled: true` mantiene una copia local de las tareas.
- En modo avión las tareas se pueden crear, completar y eliminar; aparecen con el icono ☁↑ (pendiente de sincronizar).
- Al volver la red Firestore envía las escrituras pendientes y el icono desaparece.
- La sesión de Firebase Auth queda guardada, así que al cerrar y abrir la app se recuperan las tareas aunque no haya internet.

Ver `docs/pruebas.md` para el plan de pruebas y `docs/respuestas.md` para el análisis y la reflexión.
