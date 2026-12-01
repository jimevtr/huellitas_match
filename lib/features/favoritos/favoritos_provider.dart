import 'package:flutter/foundation.dart';

class FavoritosProvider with ChangeNotifier {
  final Set<String> _idsFavoritos = {};
  bool _cargando = false;
  String? _error;

  Set<String> get idsFavoritos => _idsFavoritos;
  bool get cargando => _cargando;
  String? get error => _error;

  bool esFavorito(String id) {
    return _idsFavoritos.contains(id);
  }

  void agregarFavorito(String id) {
    _idsFavoritos.add(id);
    notifyListeners();
  }

  void quitarFavorito(String id) {
    _idsFavoritos.remove(id);
    notifyListeners();
  }

  void toggleFavorito(String id) {
    if (_idsFavoritos.contains(id)) {
      _idsFavoritos.remove(id);
    } else {
      _idsFavoritos.add(id);
    }
    notifyListeners();
  }

  void setCargando(bool valor) {
    _cargando = valor;
    notifyListeners();
  }

  void setError(String? mensaje) {
    _error = mensaje;
    notifyListeners();
  }

  void limpiarFavoritos() {
    _idsFavoritos.clear();
    _error = null;
    notifyListeners();
  }
}