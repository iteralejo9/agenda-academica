# Registro de pruebas y evidencias

> Pruebas ejecutadas el 28 de diciembre de 2026 en el emulador (Android 16, versión release) con las dos cuentas de prueba. También se comprobó completar una tarea y eliminarla, cancelando primero y confirmando después.

| # | Prueba | Pasos | Resultado esperado | Resultado real | ¿Pasó? | Evidencia |
|---|--------|-------|--------------------|----------------|--------|-----------|
| 1 | Crear una tarea con la cuenta A | Entrar con `estudiante.a` → Nueva tarea → título y fecha → Guardar | Se guarda y aparece en su listado; el documento se ve en la consola de Firestore con `ownerId` = uid de A | Se guardó; apareció en el listado y en Firestore | Sí | `capturas/01.png` |
| 2 | Consultar desde la cuenta B | Cerrar sesión → entrar con `estudiante.b`. Luego menú ⋮ → «Probar acceso a tarea ajena» y pegar el ID de una tarea de A (se copia manteniendo pulsada la tarea en la cuenta A) | El listado de B no muestra las tareas de A y la lectura directa responde «Acceso DENEGADO (permission-denied)» | El listado de B salió vacío y la lectura directa respondió «Acceso DENEGADO (permission-denied)» | Sí | `capturas/02.png` |
| 3 | Enviar un título vacío | Nueva tarea → dejar el título vacío (o solo espacios) → Guardar | No se guarda; aparece «El título es obligatorio. Escribe la actividad.» bajo el campo | No se guardó; apareció «El título es obligatorio. Escribe la actividad.» | Sí | `capturas/03.png` |
| 4 | Activar modo avión | Activar modo avión con la app abierta → crear una tarea → marcar otra como completa | Aparece la franja naranja «Sin conexión…»; la app no se cierra; la tarea nueva aparece con el icono ☁↑ | Franja naranja visible, la app no se cerró; la tarea nueva y la marcada como completa quedaron con ☁↑ y el servidor aún no las tenía | Sí | `capturas/04.png` |
| 5 | Recuperar la conexión | Desactivar modo avión | La franja desaparece; el icono ☁↑ se quita; la tarea aparece en la consola de Firestore | La franja y los iconos ☁↑ desaparecieron; ambos cambios quedaron en Firestore | Sí | `capturas/05.png` |
| 6 | Cerrar y abrir la aplicación | Cerrar la app por completo (también probar en modo avión) → abrirla | Entra con la sesión guardada y muestra las tareas persistidas | La sesión y las tareas se recuperaron, con internet y en modo avión | Sí | `capturas/06.png` |
| 7 | Prueba en el simulador de reglas | Consola de Firestore → Reglas → *Zona de pruebas*: `get /tareas/{idDeA}` autenticado como uid de B | Resultado: **Denegado** | No se usó la zona de pruebas de la consola. En su lugar, B consultó las tareas de A con la API REST de Firestore: `PERMISSION_DENIED` | Sí | — |
| 8 | Pruebas unitarias | `flutter test` | 7 pruebas superadas | 7 pruebas superadas | Sí | — |

## Fallo encontrado y corregido

- **Fallo:** el aviso de conexión se suscribía de nuevo a la red en cada redibujado.
- **Causa:** el `stream` se pedía dentro de `build()`.
- **Corrección:** se crea una sola vez en el estado del widget. `test/banner_conexion_test.dart` fallaba antes del cambio y ahora pasa.

## Fallos posibles y correcciones

| Síntoma | Causa probable | Corrección |
|---------|----------------|------------|
| El listado muestra «permission-denied» con la cuenta propia | Reglas no publicadas, o la consulta no filtra por `ownerId` | `firebase deploy --only firestore:rules`; mantener `.where('ownerId', isEqualTo: uid)` |
| La tarea creada offline nunca se sincroniza y aparece un SnackBar de error | Las reglas rechazaron el dato al llegar al servidor (p. ej., campo no permitido) | Revisar que el mapa enviado solo tenga los campos de `datosValidos` |
| No se puede iniciar sesión en modo avión | La primera autenticación necesita red | Iniciar sesión con internet; después la sesión queda guardada |
| La franja de desconexión no aparece | Falta permiso de red o el emulador no simula el modo avión | Probar en un teléfono físico o desactivar wifi/datos del emulador |
| La app no compila: falta `firebase_options.dart` | No se ejecutó `flutterfire configure` | Ejecutarlo (el archivo está en `.gitignore`) |
