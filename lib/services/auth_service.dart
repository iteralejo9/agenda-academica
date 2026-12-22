import 'package:firebase_auth/firebase_auth.dart';

/// Autenticación con correo y contraseña (Firebase Authentication).
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> get cambiosDeSesion => _auth.authStateChanges();

  User? get usuarioActual => _auth.currentUser;

  Future<void> iniciarSesion(String correo, String contrasena) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: correo.trim(),
        password: contrasena,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthError(_mensaje(e.code));
    }
  }

  Future<void> cerrarSesion() => _auth.signOut();

  String _mensaje(String codigo) {
    switch (codigo) {
      case 'invalid-email':
        return 'El correo no tiene un formato válido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'user-disabled':
        return 'Esta cuenta está deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
      case 'network-request-failed':
        return 'Sin conexión. Para iniciar sesión por primera vez necesitas internet.';
      default:
        return 'No se pudo iniciar sesión ($codigo).';
    }
  }
}

class AuthError implements Exception {
  AuthError(this.mensaje);
  final String mensaje;
  @override
  String toString() => mensaje;
}
