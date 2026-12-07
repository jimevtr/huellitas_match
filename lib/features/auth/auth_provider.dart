import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  FirebaseAuth? get _auth =>
      Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null;
  FirebaseFirestore? get _firestore =>
      Firebase.apps.isNotEmpty ? FirebaseFirestore.instance : null;

  bool _cargando = false;
  String? _error;
  bool _esAdmin = false;
  bool _encuestaCompletada = false;
  Map<String, dynamic>? _respuestasEncuesta;

  bool get cargando => _cargando;
  String? get error => _error;
  String? get uid => _auth?.currentUser?.uid;
  String? get correo => _auth?.currentUser?.email;
  bool get estaAutenticado => _auth?.currentUser != null;
  bool get disponible => _auth != null;
  bool get esAdmin => _esAdmin;
  bool get encuestaCompletada => _encuestaCompletada;
  Map<String, dynamic>? get respuestasEncuesta => _respuestasEncuesta;

  void limpiarError() {
    _error = null;
    notifyListeners();
  }

  Future<void> cargarPerfilActual() async {
    final currentUid = uid;
    final firestore = _firestore;
    if (currentUid == null || firestore == null) {
      _esAdmin = false;
      _encuestaCompletada = false;
      _respuestasEncuesta = null;
      return;
    }

    // 1. Verificar si es admin (por Custom Claim del token o por colección 'admins')
    bool adminDetectado = false;
    try {
      final tokenResult = await _auth?.currentUser?.getIdTokenResult();
      if (tokenResult?.claims?['admin'] == true) {
        adminDetectado = true;
      } else {
        final adminDoc = await firestore.collection('admins').doc(currentUid).get();
        adminDetectado = adminDoc.exists;
      }
    } catch (_) {
      adminDetectado = false;
    }
    _esAdmin = adminDetectado;

    try {
      final userDoc = await firestore.collection('usuarios').doc(currentUid).get();
      final data = userDoc.data();
      _encuestaCompletada = data?['encuestaCompletada'] == true;
      final rawRespuestas = data?['respuestasEncuesta'];
      _respuestasEncuesta = rawRespuestas is Map
          ? Map<String, dynamic>.from(rawRespuestas)
          : null;
    } catch (_) {
      _encuestaCompletada = false;
      _respuestasEncuesta = null;
    }

    notifyListeners();
  }

  Future<void> marcarEncuestaCompletada({
    Map<String, dynamic>? respuestas,
  }) async {
    _encuestaCompletada = true;
    if (respuestas != null) {
      _respuestasEncuesta = respuestas;
    }
    notifyListeners();

    final currentUid = uid;
    final firestore = _firestore;
    if (currentUid != null && firestore != null) {
      await firestore.collection('usuarios').doc(currentUid).set({
        'correo': correo,
        'encuestaCompletada': true,
        if (respuestas != null) 'respuestasEncuesta': respuestas,
        'actualizadoEn': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }

  Future<bool> iniciarSesion(String correo, String password) async {
    final auth = _auth;
    if (auth == null) {
      _error = 'Firebase no está inicializado en esta plataforma.';
      notifyListeners();
      return false;
    }

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final credencial = await auth.signInWithEmailAndPassword(
        email: correo,
        password: password,
      );
      if (credencial.user != null) {
        await cargarPerfilActual();
      }
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        _error = 'Correo o contraseña incorrectos.';
      } else if (e.code == 'invalid-email') {
        _error = 'El formato del correo no es válido.';
      } else {
        _error = 'Error al iniciar sesión (${e.code}).';
      }
      return false;
    } catch (_) {
      _error = 'No se pudo iniciar sesión. Intenta de nuevo.';
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<bool> registrar(
    String correo,
    String password, {
    String? nombre,
  }) async {
    final auth = _auth;
    if (auth == null) {
      _error = 'Firebase no está inicializado en esta plataforma.';
      notifyListeners();
      return false;
    }

    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final credencial = await auth.createUserWithEmailAndPassword(
        email: correo,
        password: password,
      );
      _esAdmin = false;
      _encuestaCompletada = false;
      _respuestasEncuesta = null;

      if (credencial.user != null && _firestore != null) {
        await _firestore!.collection('usuarios').doc(credencial.user!.uid).set({
          'nombre': nombre ?? '',
          'correo': correo,
          'encuestaCompletada': false,
        });
      }
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        _error = 'Ese correo ya está registrado.';
      } else if (e.code == 'weak-password') {
        _error = 'La contraseña es muy débil (mínimo 6 caracteres).';
      } else {
        _error = 'Error al registrar cuenta (${e.code}).';
      }
      return false;
    } catch (_) {
      _error = 'No se pudo crear la cuenta. Intenta de nuevo.';
      return false;
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> cerrarSesion() async {
    await _auth?.signOut();
    _esAdmin = false;
    _encuestaCompletada = false;
    _respuestasEncuesta = null;
    _error = null;
    notifyListeners();
  }
}
