import 'package:flutter/foundation.dart';

class EncuestaProvider with ChangeNotifier {
  String? _espacio;
  String? _tiempoCuidados;
  String? _actividad;
  String? _experiencia;
  String? _tamanoPreferido;

  bool _cargando = false;
  String? _error;

  String? get espacio => _espacio;
  String? get tiempoCuidados => _tiempoCuidados;
  String? get actividad => _actividad;
  String? get experiencia => _experiencia;
  String? get tamanoPreferido => _tamanoPreferido;

  bool get cargando => _cargando;
  String? get error => _error;

  int get preguntasRespondidas {
    int total = 0;
    if (_espacio != null) total++;
    if (_tiempoCuidados != null) total++;
    if (_actividad != null) total++;
    if (_experiencia != null) total++;
    if (_tamanoPreferido != null) total++;
    return total;
  }

  bool get encuestaCompleta => preguntasRespondidas == 5;

  void setEspacio(String valor) {
    _espacio = valor;
    notifyListeners();
  }

  void setTiempoCuidados(String valor) {
    _tiempoCuidados = valor;
    notifyListeners();
  }

  void setActividad(String valor) {
    _actividad = valor;
    notifyListeners();
  }

  void setExperiencia(String valor) {
    _experiencia = valor;
    notifyListeners();
  }

  void setTamanoPreferido(String valor) {
    _tamanoPreferido = valor;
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

  void limpiarEncuesta() {
    _espacio = null;
    _tiempoCuidados = null;
    _actividad = null;
    _experiencia = null;
    _tamanoPreferido = null;
    _error = null;
    notifyListeners();
  }

  void limpiar() {
    _espacio = null;
    _tiempoCuidados = null;
    _actividad = null;
    _experiencia = null;
    _tamanoPreferido = null;
    notifyListeners();
  }

  Map<String, dynamic> toMap() {
    return {
      'espacio': espacio,
      'tiempoCuidados': tiempoCuidados,
      'actividad': actividad,
      'experiencia': experiencia,
      'tamano': tamanoPreferido,
    };
  }

  void cargarDesdeMap(Map<String, dynamic> data) {
    _espacio = data['espacio'] as String?;
    _tiempoCuidados = data['tiempoCuidados'] as String?;
    _actividad = data['actividad'] as String?;
    _experiencia = data['experiencia'] as String?;
    _tamanoPreferido = data['tamanoPreferido'] as String?;
    notifyListeners();
  }

  void cargarDesdeMapa(Map<String, dynamic>? datos) {
    if (datos == null) {
      limpiar();
      return;
    }
    _espacio = datos['espacio'] as String?;
    _tiempoCuidados = datos['tiempoCuidados'] as String?;
    _actividad = datos['actividad'] as String?;
    _experiencia = datos['experiencia'] as String?;
    _tamanoPreferido = datos['tamanoPreferido'] as String?;
    notifyListeners();
  }
}
