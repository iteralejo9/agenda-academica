import 'package:flutter/material.dart';

import '../services/conectividad_service.dart';

/// Franja que avisa cuando el dispositivo no tiene conexión.
class BannerConexion extends StatefulWidget {
  const BannerConexion({super.key, required this.conectividad, this.mensaje});

  final ConectividadService conectividad;
  final String? mensaje;

  @override
  State<BannerConexion> createState() => _BannerConexionState();
}

class _BannerConexionState extends State<BannerConexion> {
  // Se crea una sola vez: si se pidiera en build(), cada redibujado abriría
  // otra suscripción a la red.
  late final Stream<bool> _enLinea = widget.conectividad.enLinea;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _enLinea,
      initialData: true,
      builder: (context, snap) {
        final enLinea = snap.data ?? true;
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: enLinea
              ? const SizedBox.shrink()
              : Material(
                  key: const ValueKey('offline'),
                  color: Colors.orange.shade100,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        Icon(Icons.cloud_off, color: Colors.orange.shade900),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.mensaje ??
                                'Sin conexión. Puedes seguir trabajando: los cambios se guardan en el teléfono y se sincronizarán al volver internet.',
                            style: TextStyle(color: Colors.orange.shade900),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
