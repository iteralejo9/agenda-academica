import 'package:flutter/material.dart';

import '../services/conectividad_service.dart';

/// Franja que avisa cuando el dispositivo no tiene conexión.
class BannerConexion extends StatelessWidget {
  const BannerConexion({super.key, required this.conectividad, this.mensaje});

  final ConectividadService conectividad;
  final String? mensaje;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: conectividad.enLinea,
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
                            mensaje ??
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
