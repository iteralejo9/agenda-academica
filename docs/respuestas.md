# Análisis y reflexión

## 1. Analizar y elegir la solución

### ¿Qué ventajas ofrece la nube frente al almacenamiento solo local?
- **Las tareas no se pierden al cambiar o perder el teléfono**: están en un servidor, no en un solo dispositivo.
- **Acceso desde varios dispositivos** con la misma cuenta y cambios en tiempo real.
- **Respaldo y disponibilidad** gestionados por el proveedor (replicación, copias).
- **Seguridad centralizada**: autenticación y reglas de acceso en el servidor.
- **Escala sin administrar servidores**: se paga por uso y el plan gratuito alcanza para el proyecto.
- Con la caché de Firestore se conserva la ventaja del almacenamiento local: la app funciona sin conexión.

### ¿Qué servicios necesita la aplicación?
| Servicio | Para qué |
|----------|----------|
| Firebase Authentication (correo/contraseña) | Identificar a cada estudiante (uid) |
| Cloud Firestore | Guardar las tareas en la nube y escucharlas en tiempo real |
| Persistencia offline de Firestore | Leer y guardar sin internet y sincronizar después |
| Reglas de seguridad de Firestore | Que cada usuario solo acceda a sus tareas y validar los datos |
| (Opcional) Crashlytics / Analytics | Detectar errores y medir uso antes de publicar |

### ¿SQL o NoSQL?
Elegimos **NoSQL (Cloud Firestore, documentos)**:
- **Modelo de datos**: una tarea es un registro simple sin relaciones complejas (sin JOIN). Cabe en un documento de la colección `tareas` y se consulta por `ownerId`.
- **Seguridad**: las reglas de Firestore permiten comparar `resource.data.ownerId` con `request.auth.uid` documento por documento, que equivale a la seguridad a nivel de fila (RLS) de Supabase/PostgreSQL.
- **Conectividad**: el SDK de Firestore trae caché local, cola de escrituras offline y sincronización automática. Con Supabase (SQL) eso habría que programarlo a mano.
- SQL convendría si hubiera muchas relaciones (materias, grupos, docentes, notas) o reportes con agregaciones complejas.

### ¿Qué responsabilidades conservamos al usar estos servicios? (modelo de responsabilidad compartida)
Google se encarga de la infraestructura, la disponibilidad y el cifrado en tránsito y en reposo. Nosotros respondemos por:
- Escribir y probar **reglas de seguridad** correctas (por defecto el modo prueba deja todo abierto).
- **Gestionar cuentas y credenciales**: no subir claves ni contraseñas al repositorio y controlar quién administra el proyecto.
- **Validar los datos** que entran.
- **Controlar costos**: lecturas y escrituras innecesarias, alertas de presupuesto.
- **Privacidad** de los datos de los estudiantes y cumplimiento legal (p. ej., ley de protección de datos personales).
- Copias de seguridad o exportaciones, si se requieren, y el mantenimiento y las actualizaciones de la app y sus dependencias.

## 5. Reflexionar

### ¿En qué se diferencian autenticación y autorización?
- **Autenticación**: comprobar *quién es* el usuario. Aquí lo hace Firebase Auth con correo y contraseña y entrega un `uid`.
- **Autorización**: decidir *qué puede hacer* ese usuario. Aquí lo hacen las reglas de Firestore: solo puede leer o modificar documentos cuyo `ownerId` sea su `uid`.
- Ejemplo: la cuenta B está autenticada, pero no está autorizada a leer las tareas de A.

### ¿Qué ocurriría si dos dispositivos modificaran la misma tarea?
- Firestore aplica **«la última escritura gana»** campo por campo: la escritura que llega última al servidor sobrescribe a la anterior, y ambos dispositivos reciben el valor final en tiempo real.
- Si un teléfono estaba offline, sus cambios se envían al reconectarse y pueden pisar un cambio más reciente hecho en otro dispositivo.
- Como usamos `update()` solo sobre el campo `estado`, un cambio de estado no borra un cambio de título hecho en otro dispositivo.
- Mejoras posibles: **transacciones** (`runTransaction`) para cambios que dependen del valor anterior, comparar `actualizadoEn` antes de escribir o avisar al usuario del conflicto.

### ¿Qué acciones podrían generar lecturas o escrituras innecesarias?
- Crear el `stream` de la consulta dentro de `build()`: cada redibujado abriría una nueva consulta (lo evitamos creándolo en `initState`).
- Escuchar toda la colección en vez de filtrar por `ownerId`, o no paginar cuando hay muchas tareas (`limit`).
- Usar `get()` repetidos o «tirar para refrescar» cuando ya hay un listener en tiempo real.
- Escribir en cada pulsación de tecla (guardar el título mientras se escribe) en vez de al pulsar *Guardar*.
- Actualizar el documento aunque no haya cambiado (p. ej., volver a marcar «completa» una tarea ya completa).
- Desactivar la caché offline: obliga a descargar todo otra vez al abrir la app.
- Cada documento devuelto por un listener cuenta como lectura; al reconectarse tras más de 30 minutos offline se vuelven a cobrar las lecturas.

### ¿Qué mejoraríamos antes de publicar la aplicación?
- Registro de usuarios, recuperación de contraseña y verificación de correo; inicio de sesión con Google.
- Editar el título y la fecha de una tarea; recordatorios con notificaciones (FCM o notificaciones locales).
- Paginación, índices compuestos y orden en el servidor.
- **Firebase App Check** para que solo nuestra app use el backend, y pruebas automáticas de las reglas con el *Emulator Suite*.
- Borrar la caché local al cerrar sesión (`clearPersistence`) en dispositivos compartidos.
- Crashlytics, Analytics y Performance Monitoring; alertas de presupuesto.
- Pruebas de widgets e integración, accesibilidad, modo oscuro e íconos y pantalla de inicio propios.
- Política de privacidad, firma de la app y publicación en Google Play (pruebas internas → cerradas → producción) con un plan de actualizaciones.
