import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/tarea.dart';

/// Operaciones CRUD sobre la colección `tareas` de Cloud Firestore.
///
/// Funcionamiento sin conexión: Firestore guarda cada escritura primero en la
/// caché local y la envía al servidor cuando vuelve la red. El Future de una
/// escritura solo termina cuando el servidor la confirma, por eso NO se espera
/// con `await` (si no, la pantalla quedaría bloqueada en modo avión). Los
/// errores del servidor (por ejemplo, una regla que rechaza el dato) llegan
/// después y se publican en [errores] para mostrarlos al usuario.
class TareaService {
  TareaService({FirebaseFirestore? db, FirebaseAuth? auth})
      : _db = db ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final _errores = StreamController<String>.broadcast();

  static const String coleccion = 'tareas';

  CollectionReference<Map<String, dynamic>> get _tareas =>
      _db.collection(coleccion);

  /// Errores de sincronización que ocurren después de guardar localmente.
  Stream<String> get errores => _errores.stream;

  String get _uid {
    final usuario = _auth.currentUser;
    if (usuario == null) throw StateError('No hay usuario autenticado.');
    return usuario.uid;
  }

  /// READ: tareas del usuario autenticado, en tiempo real.
  /// El filtro por ownerId es obligatorio: las reglas rechazan cualquier
  /// consulta que pueda devolver tareas de otro usuario.
  Stream<ResultadoTareas> tareasDelUsuario() {
    return _tareas
        .where('ownerId', isEqualTo: _uid)
        .snapshots(includeMetadataChanges: true)
        .map((snap) {
      final lista = snap.docs.map(Tarea.fromDoc).toList()
        ..sort((a, b) {
          // Pendientes primero; luego por fecha límite más próxima.
          if (a.completa != b.completa) return a.completa ? 1 : -1;
          return a.fechaLimite.compareTo(b.fechaLimite);
        });
      return ResultadoTareas(
        tareas: lista,
        desdeCache: snap.metadata.isFromCache,
      );
    });
  }

  /// CREATE: guarda la tarea (funciona también sin conexión).
  /// Lanza [ArgumentError] si el título no es válido.
  void crear({required String titulo, required DateTime fechaLimite}) {
    final error = Tarea.validarTitulo(titulo);
    if (error != null) throw ArgumentError(error);

    final ref = _tareas.doc(); // el id se genera en el dispositivo
    final tarea = Tarea(
      id: ref.id,
      ownerId: _uid,
      titulo: titulo,
      estado: EstadoTarea.pendiente,
      fechaLimite: fechaLimite,
    );
    _enSegundoPlano(
      ref.set({
        ...tarea.toMap(),
        'creadoEn': FieldValue.serverTimestamp(),
        'actualizadoEn': FieldValue.serverTimestamp(),
      }),
      'No se pudo guardar "${tarea.titulo}"',
    );
  }

  /// UPDATE: cambia el estado (pendiente <-> completa).
  void cambiarEstado(Tarea tarea, EstadoTarea nuevo) {
    _enSegundoPlano(
      _tareas.doc(tarea.id).update({
        'estado': nuevo.name,
        'actualizadoEn': FieldValue.serverTimestamp(),
      }),
      'No se pudo actualizar "${tarea.titulo}"',
    );
  }

  /// DELETE: elimina la tarea (la confirmación se pide en la interfaz).
  void eliminar(Tarea tarea) {
    _enSegundoPlano(
      _tareas.doc(tarea.id).delete(),
      'No se pudo eliminar "${tarea.titulo}"',
    );
  }

  /// Prueba de seguridad: intenta leer una tarea por id directamente en el
  /// servidor. Si la tarea es de otro usuario, las reglas responden
  /// `permission-denied`. Devuelve un texto con el resultado.
  Future<String> probarLecturaDirecta(String idTarea) async {
    try {
      final doc = await _tareas
          .doc(idTarea.trim())
          .get(const GetOptions(source: Source.server));
      if (!doc.exists) return 'La tarea no existe (o ya fue eliminada).';
      return 'Lectura permitida: la tarea pertenece a tu cuenta.';
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        return 'Acceso DENEGADO por las reglas de seguridad (permission-denied).';
      }
      if (e.code == 'unavailable') {
        return 'Sin conexión: esta prueba necesita consultar el servidor.';
      }
      return 'Error: ${e.code}';
    }
  }

  void _enSegundoPlano(Future<void> escritura, String mensaje) {
    unawaited(escritura.catchError((Object e) {
      final codigo = e is FirebaseException ? e.code : e.toString();
      _errores.add('$mensaje: $codigo');
    }));
  }

  void dispose() => _errores.close();
}
