import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  bool _cargando = false;
  String? _error;
  String? _uid;
  String? _correo;

  bool get cargando => _cargando;
  String? get error => _error;
  String? get uid => _uid;
  String? get correo => _correo;
  bool get estaAutenticado => _uid != null;

  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  Future<bool> iniciarSesion(String correo, String password) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      // TODO (Fase 2 - Firebase): Reemplazar por FirebaseAuth.instance.signInWithEmailAndPassword
      await Future.delayed(const Duration(seconds: 1));
      _uid = 'demo_uid_${correo.hashCode}';
      _correo = correo;
      return true;
    } catch (e) {
      _error = 'No se pudo iniciar sesión. Intenta de nuevo.';
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> registrar(String correo, String password) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      // TODO (Fase 2 - Firebase): Reemplazar por FirebaseAuth.instance.createUserWithEmailAndPassword
      await Future.delayed(const Duration(seconds: 1));
      _uid = 'demo_uid_${correo.hashCode}';
      _correo = correo;
      return true;
    } catch (e) {
      _error = 'No se pudo crear la cuenta. Intenta de nuevo.';
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> cerrarSesion() async {
    // TODO (Fase 2 - Firebase): Agregar await FirebaseAuth.instance.signOut();
    _uid = null;
    _correo = null;
    _error = null;
    notifyListeners();
  }
}