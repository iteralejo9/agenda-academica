import 'package:connectivity_plus/connectivity_plus.dart';

/// Informa si el dispositivo tiene alguna red disponible (wifi, datos, etc.).
/// Sirve para avisar al usuario cuando activa el modo avión.
class ConectividadService {
  ConectividadService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  /// Emite el estado actual y luego cada cambio.
  Stream<bool> get enLinea => _estados().distinct();

  Stream<bool> _estados() async* {
    yield _hayRed(await _connectivity.checkConnectivity());
    yield* _connectivity.onConnectivityChanged.map(_hayRed);
  }

  Future<bool> hayConexion() async =>
      _hayRed(await _connectivity.checkConnectivity());

  bool _hayRed(List<ConnectivityResult> resultados) =>
      resultados.any((r) => r != ConnectivityResult.none);
}
