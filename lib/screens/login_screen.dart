import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/conectividad_service.dart';
import '../widgets/banner_conexion.dart';

/// Pantalla 1: inicio de sesión.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth, required this.conectividad});

  final AuthService auth;
  final ConectividadService conectividad;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _contrasena = TextEditingController();
  bool _cargando = false;
  bool _ocultar = true;
  String? _error;

  // Correos de las dos cuentas de prueba (las contraseñas NO se guardan en el
  // código; se crean en la consola de Firebase y se comparten fuera del repo).
  static const _cuentasDePrueba = [
    'estudiante.a@agenda.test',
    'estudiante.b@agenda.test',
  ];

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      await widget.auth.iniciarSesion(_correo.text, _contrasena.text);
    } on AuthError catch (e) {
      if (mounted) setState(() => _error = e.mensaje);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            BannerConexion(
              conectividad: widget.conectividad,
              mensaje: 'Sin conexión. Necesitas internet para iniciar sesión.',
            ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Icon(Icons.menu_book_rounded,
                            size: 72, color: tema.colorScheme.primary),
                        const SizedBox(height: 12),
                        Text('Agenda académica',
                            textAlign: TextAlign.center,
                            style: tema.textTheme.headlineMedium),
                        const SizedBox(height: 4),
                        Text('Tus tareas, en cualquier dispositivo',
                            textAlign: TextAlign.center,
                            style: tema.textTheme.bodyMedium),
                        const SizedBox(height: 32),
                        TextFormField(
                          controller: _correo,
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          decoration: const InputDecoration(
                            labelText: 'Correo',
                            prefixIcon: Icon(Icons.email_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) => (v == null || !v.contains('@'))
                              ? 'Escribe un correo válido.'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _contrasena,
                          obscureText: _ocultar,
                          decoration: InputDecoration(
                            labelText: 'Contraseña',
                            prefixIcon: const Icon(Icons.lock_outline),
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(_ocultar
                                  ? Icons.visibility
                                  : Icons.visibility_off),
                              onPressed: () =>
                                  setState(() => _ocultar = !_ocultar),
                            ),
                          ),
                          validator: (v) => (v == null || v.length < 6)
                              ? 'Mínimo 6 caracteres.'
                              : null,
                          onFieldSubmitted: (_) => _entrar(),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 16),
                          Text(_error!,
                              style: TextStyle(color: tema.colorScheme.error)),
                        ],
                        const SizedBox(height: 24),
                        FilledButton(
                          onPressed: _cargando ? null : _entrar,
                          child: _cargando
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Iniciar sesión'),
                        ),
                        const SizedBox(height: 24),
                        Text('Cuentas de prueba',
                            style: tema.textTheme.labelLarge),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final c in _cuentasDePrueba)
                              ActionChip(
                                avatar: const Icon(Icons.person, size: 18),
                                label: Text(c.split('@').first),
                                onPressed: () => _correo.text = c,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
