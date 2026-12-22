import 'package:cloud_firestore/cloud_firestore.dart';

/// Estados posibles de una tarea.
enum EstadoTarea { pendiente, completa }

/// Modelo de una tarea académica.
///
/// Campos guardados en Firestore (colección `tareas`):
///  - id           -> identificador del documento (lo genera Firestore)
///  - ownerId      -> uid del usuario propietario (Firebase Auth)
///  - titulo       -> descripción de la actividad pendiente
///  - estado       -> "pendiente" | "completa"
///  - fechaLimite  -> Timestamp con la fecha de entrega
///  - creadoEn / actualizadoEn -> marcas de tiempo del servidor
class Tarea {
  const Tarea({
    required this.id,
    required this.ownerId,
    required this.titulo,
    required this.estado,
    required this.fechaLimite,
    this.pendienteDeSincronizar = false,
  });

  final String id;
  final String ownerId;
  final String titulo;
  final EstadoTarea estado;
  final DateTime fechaLimite;

  /// true cuando la tarea tiene cambios locales que aún no llegan al servidor
  /// (por ejemplo, se creó en modo avión).
  final bool pendienteDeSincronizar;

  bool get completa => estado == EstadoTarea.completa;

  static const int maxTitulo = 120;

  factory Tarea.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? <String, dynamic>{};
    final fecha = data['fechaLimite'];
    return Tarea(
      id: doc.id,
      ownerId: data['ownerId'] as String? ?? '',
      titulo: data['titulo'] as String? ?? '',
      estado: estadoDesdeTexto(data['estado'] as String?),
      fechaLimite: fecha is Timestamp ? fecha.toDate() : DateTime.now(),
      pendienteDeSincronizar: doc.metadata.hasPendingWrites,
    );
  }

  /// Datos que se envían a Firestore al crear la tarea.
  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'titulo': titulo.trim(),
        'estado': estado.name,
        'fechaLimite': Timestamp.fromDate(fechaLimite),
      };

  static EstadoTarea estadoDesdeTexto(String? valor) =>
      valor == EstadoTarea.completa.name
          ? EstadoTarea.completa
          : EstadoTarea.pendiente;

  /// Validación del título en el cliente. Las reglas de Firestore repiten
  /// esta validación en el servidor, porque el cliente puede ser manipulado.
  static String? validarTitulo(String? valor) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'El título es obligatorio. Escribe la actividad.';
    if (texto.length > maxTitulo) {
      return 'El título no puede superar $maxTitulo caracteres.';
    }
    return null;
  }
}

/// Resultado de una consulta de tareas, con información de conectividad.
class ResultadoTareas {
  const ResultadoTareas({required this.tareas, required this.desdeCache});

  final List<Tarea> tareas;

  /// true cuando los datos vienen de la caché local (sin conexión al servidor).
  final bool desdeCache;
}
