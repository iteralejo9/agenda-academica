# Registro de pruebas y evidencias

> Ejecuten cada prueba en el emulador o teléfono, tomen una captura y anoten el **resultado real**. Si una prueba falla, escriban la causa y la corrección.

| # | Prueba | Pasos | Resultado esperado | Resultado real | ¿Pasó? | Evidencia |
|---|--------|-------|--------------------|----------------|--------|-----------|
| 1 | Crear una tarea con la cuenta A | Entrar con `estudiante.a` → Nueva tarea → título y fecha → Guardar | Se guarda y aparece en su listado; el documento se ve en la consola de Firestore con `ownerId` = uid de A | | | `capturas/01.png` |
| 2 | Consultar desde la cuenta B | Cerrar sesión → entrar con `estudiante.b`. Luego menú ⋮ → «Probar acceso a tarea ajena» y pegar el ID de una tarea de A (se copia manteniendo pulsada la tarea en la cuenta A) | El listado de B no muestra las tareas de A y la lectura directa responde «Acceso DENEGADO (permission-denied)» | | | `capturas/02.png` |
| 3 | Enviar un título vacío | Nueva tarea → dejar el título vacío (o solo espacios) → Guardar | No se guarda; aparece «El título es obligatorio. Escribe la actividad.» bajo el campo | | | `capturas/03.png` |
| 4 | Activar modo avión | Activar modo avión con la app abierta → crear una tarea → marcar otra como completa | Aparece la franja naranja «Sin conexión…»; la app no se cierra; la tarea nueva aparece con el icono ☁↑ | | | `capturas/04.png` |
| 5 | Recuperar la conexión | Desactivar modo avión | La franja desaparece; el icono ☁↑ se quita; la tarea aparece en la consola de Firestore | | | `capturas/05.png` |
| 6 | Cerrar y abrir la aplicación | Cerrar la app por completo (también probar en modo avión) → abrirla | Entra con la sesión guardada y muestra las tareas persistidas | | | `capturas/06.png` |
| 7 | Prueba en el simulador de reglas | Consola de Firestore → Reglas → *Zona de pruebas*: `get /tareas/{idDeA}` autenticado como uid de B | Resultado: **Denegado** | | | `capturas/07.png` |
| 8 | Pruebas unitarias | `flutter test` | 7 pruebas superadas | | | `capturas/08.png` |

## Fallos posibles y correcciones

| Síntoma | Causa probable | Corrección |
|---------|----------------|------------|
| El listado muestra «permission-denied» con la cuenta propia | Reglas no publicadas, o la consulta no filtra por `ownerId` | `firebase deploy --only firestore:rules`; mantener `.where('ownerId', isEqualTo: uid)` |
| La tarea creada offline nunca se sincroniza y aparece un SnackBar de error | Las reglas rechazaron el dato al llegar al servidor (p. ej., campo no permitido) | Revisar que el mapa enviado solo tenga los campos de `datosValidos` |
| No se puede iniciar sesión en modo avión | La primera autenticación necesita red | Iniciar sesión con internet; después la sesión queda guardada |
| La franja de desconexión no aparece | Falta permiso de red o el emulador no simula el modo avión | Probar en un teléfono físico o desactivar wifi/datos del emulador |
| La app no compila: falta `firebase_options.dart` | No se ejecutó `flutterfire configure` | Ejecutarlo (el archivo está en `.gitignore`) |
