import 'package:flutter/material.dart';

import '../models/tarea.dart';
import '../services/conectividad_service.dart';
import '../services/tarea_service.dart';
import '../widgets/banner_conexion.dart';

/// Pantalla 3: formulario para crear una tarea.
class TareaFormScreen extends StatefulWidget {
  const TareaFormScreen({
    super.key,
    required this.servicio,
    required this.conectividad,
  });

  final TareaService servicio;
  final ConectividadService conectividad;

  @override
  State<TareaFormScreen> createState() => _TareaFormScreenState();
}

class _TareaFormScreenState extends State<TareaFormScreen> {
  final _form = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  DateTime _fecha = DateTime.now().add(const Duration(days: 1));
  bool _guardando = false;

  @override
  void dispose() {
    _titulo.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: DateTime(hoy.year - 1),
      lastDate: DateTime(hoy.year + 3),
      helpText: 'Fecha límite',
    );
    if (elegida != null) setState(() => _fecha = elegida);
  }

  Future<void> _guardar() async {
    // Validación en el cliente: título vacío -> mensaje claro bajo el campo.
    if (!_form.currentState!.validate()) return;
    setState(() => _guardando = true);
    final enLinea = await widget.conectividad.hayConexion();
    try {
      widget.servicio.crear(titulo: _titulo.text, fechaLimite: _fecha);
    } on ArgumentError catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${e.message}')));
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(enLinea
          ? 'Tarea guardada.'
          : 'Tarea guardada en el teléfono. Se sincronizará al recuperar la conexión.'),
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva tarea')),
      body: Column(
        children: [
          BannerConexion(conectividad: widget.conectividad),
          Expanded(
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _titulo,
                    autofocus: true,
                    maxLength: Tarea.maxTitulo,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Título de la tarea',
                      hintText: 'Ej.: Informe de laboratorio de física',
                      border: OutlineInputBorder(),
                    ),
                    validator: Tarea.validarTitulo,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _elegirFecha,
                    borderRadius: BorderRadius.circular(4),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha límite',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_month),
                      ),
                      child: Text(formatearFecha(_fecha)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Estado',
                      border: OutlineInputBorder(),
                    ),
                    child: Text('Pendiente'),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: _guardando ? null : _guardar,
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar tarea'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String formatearFecha(DateTime f) {
  const meses = [
    'ene', 'feb', 'mar', 'abr', 'may', 'jun',
    'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
  ];
  return '${f.day} ${meses[f.month - 1]} ${f.year}';
}
