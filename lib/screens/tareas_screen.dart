import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/tarea.dart';
import '../services/auth_service.dart';
import '../services/conectividad_service.dart';
import '../services/tarea_service.dart';
import '../widgets/banner_conexion.dart';
import 'tarea_form_screen.dart';

/// Pantalla 2: listado de tareas del usuario autenticado.
class TareasScreen extends StatefulWidget {
  const TareasScreen({
    super.key,
    required this.usuario,
    required this.auth,
    required this.servicio,
    required this.conectividad,
  });

  final User usuario;
  final AuthService auth;
  final TareaService servicio;
  final ConectividadService conectividad;

  @override
  State<TareasScreen> createState() => _TareasScreenState();
}

class _TareasScreenState extends State<TareasScreen> {
  // El stream se crea una sola vez (no en build) para no abrir consultas
  // repetidas a Firestore en cada redibujado de la pantalla.
  late Stream<ResultadoTareas> _stream;
  late final StreamSubscription<String> _subErrores;

  @override
  void initState() {
    super.initState();
    _stream = widget.servicio.tareasDelUsuario();
    _subErrores = widget.servicio.errores.listen(_mostrarError);
  }

  @override
  void dispose() {
    _subErrores.cancel();
    super.dispose();
  }

  void _mostrarError(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(mensaje),
      backgroundColor: Theme.of(context).colorScheme.error,
    ));
  }

  void _reintentar() =>
      setState(() => _stream = widget.servicio.tareasDelUsuario());

  Future<void> _confirmarEliminar(Tarea tarea) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline),
        title: const Text('¿Eliminar tarea?'),
        content: Text('Se eliminará "${tarea.titulo}". Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar == true) {
      widget.servicio.eliminar(tarea);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tarea eliminada.')));
      }
    }
  }

  Future<void> _copiarId(Tarea tarea) async {
    await Clipboard.setData(ClipboardData(text: tarea.id));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ID copiado: ${tarea.id}')));
  }

  /// Prueba 2 del plan: desde la cuenta B, intentar leer una tarea de A.
  Future<void> _pruebaDeSeguridad() async {
    final controlador = TextEditingController();
    final id = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Probar acceso a una tarea'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'Pega el ID de una tarea de OTRA cuenta (mantén pulsada una tarea para copiar su ID). La app intentará leerla directamente en el servidor.'),
            const SizedBox(height: 12),
            TextField(
              controller: controlador,
              decoration: const InputDecoration(
                labelText: 'ID de la tarea',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controlador.text),
              child: const Text('Probar')),
        ],
      ),
    );
    controlador.dispose();
    if (id == null || id.trim().isEmpty || !mounted) return;
    final resultado = await widget.servicio.probarLecturaDirecta(id);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Resultado'),
        content: Text(resultado),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
        ],
      ),
    );
  }

  void _abrirFormulario() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => TareaFormScreen(
        servicio: widget.servicio,
        conectividad: widget.conectividad,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mis tareas'),
            Text(widget.usuario.email ?? '',
                style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'seguridad') _pruebaDeSeguridad();
              if (v == 'salir') widget.auth.cerrarSesion();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'seguridad',
                child: ListTile(
                  leading: Icon(Icons.shield_outlined),
                  title: Text('Probar acceso a tarea ajena'),
                ),
              ),
              PopupMenuItem(
                value: 'salir',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Cerrar sesión'),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirFormulario,
        icon: const Icon(Icons.add),
        label: const Text('Nueva tarea'),
      ),
      body: Column(
        children: [
          BannerConexion(conectividad: widget.conectividad),
          Expanded(
            child: StreamBuilder<ResultadoTareas>(
              stream: _stream,
              builder: (context, snap) {
                // Estado de ERROR
                if (snap.hasError) {
                  return _Mensaje(
                    icono: Icons.error_outline,
                    titulo: 'No se pudieron cargar las tareas',
                    detalle: '${snap.error}',
                    accion: FilledButton.tonal(
                      onPressed: _reintentar,
                      child: const Text('Reintentar'),
                    ),
                  );
                }
                // Estado de CARGA
                if (!snap.hasData) {
                  return const _Mensaje(
                    icono: Icons.hourglass_top,
                    titulo: 'Cargando tareas…',
                    cargando: true,
                  );
                }
                final resultado = snap.data!;
                // Estado SIN DATOS
                if (resultado.tareas.isEmpty) {
                  return const _Mensaje(
                    icono: Icons.inbox_outlined,
                    titulo: 'Aún no tienes tareas',
                    detalle: 'Pulsa "Nueva tarea" para registrar la primera.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: resultado.tareas.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => _TareaTile(
                    tarea: resultado.tareas[i],
                    onCambiarEstado: (completa) => widget.servicio.cambiarEstado(
                      resultado.tareas[i],
                      completa ? EstadoTarea.completa : EstadoTarea.pendiente,
                    ),
                    onEliminar: () => _confirmarEliminar(resultado.tareas[i]),
                    onCopiarId: () => _copiarId(resultado.tareas[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TareaTile extends StatelessWidget {
  const _TareaTile({
    required this.tarea,
    required this.onCambiarEstado,
    required this.onEliminar,
    required this.onCopiarId,
  });

  final Tarea tarea;
  final ValueChanged<bool> onCambiarEstado;
  final VoidCallback onEliminar;
  final VoidCallback onCopiarId;

  @override
  Widget build(BuildContext context) {
    final hoy = DateTime.now();
    final vencida = !tarea.completa &&
        tarea.fechaLimite.isBefore(DateTime(hoy.year, hoy.month, hoy.day));
    final color = Theme.of(context).colorScheme;
    return ListTile(
      onLongPress: onCopiarId,
      leading: Checkbox(
        value: tarea.completa,
        onChanged: (v) => onCambiarEstado(v ?? false),
      ),
      title: Text(
        tarea.titulo,
        style: TextStyle(
          decoration: tarea.completa ? TextDecoration.lineThrough : null,
          color: tarea.completa ? color.outline : null,
        ),
      ),
      subtitle: Row(
        children: [
          Icon(Icons.event, size: 14, color: vencida ? color.error : null),
          const SizedBox(width: 4),
          Text(
            '${formatearFecha(tarea.fechaLimite)} · ${tarea.completa ? 'Completa' : 'Pendiente'}',
            style: TextStyle(color: vencida ? color.error : null),
          ),
          if (tarea.pendienteDeSincronizar) ...[
            const SizedBox(width: 8),
            Tooltip(
              message: 'Guardada en el teléfono, pendiente de sincronizar',
              child: Icon(Icons.cloud_upload_outlined,
                  size: 16, color: Colors.orange.shade800),
            ),
          ],
        ],
      ),
      trailing: IconButton(
        tooltip: 'Eliminar',
        icon: const Icon(Icons.delete_outline),
        onPressed: onEliminar,
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({
    required this.icono,
    required this.titulo,
    this.detalle,
    this.accion,
    this.cargando = false,
  });

  final IconData icono;
  final String titulo;
  final String? detalle;
  final Widget? accion;
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            cargando
                ? const CircularProgressIndicator()
                : Icon(icono, size: 56, color: tema.colorScheme.outline),
            const SizedBox(height: 16),
            Text(titulo,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium),
            if (detalle != null) ...[
              const SizedBox(height: 8),
              Text(detalle!, textAlign: TextAlign.center),
            ],
            if (accion != null) ...[const SizedBox(height: 16), accion!],
          ],
        ),
      ),
    );
  }
}
