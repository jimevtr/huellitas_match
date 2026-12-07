import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class FavoritosProvider with ChangeNotifier {
  final Set<String> _idsFavoritos = {};
  bool _cargando = false;
  String? _error;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot>? _favsSub;

  FavoritosProvider() {
    if (Firebase.apps.isNotEmpty) {
      _authSub =
          FirebaseAuth.instance.authStateChanges().listen(_escucharUsuario);
    }
  }

  Set<String> get idsFavoritos => _idsFavoritos;
  bool get cargando => _cargando;
  String? get error => _error;

  bool esFavorito(String id) {
    return _idsFavoritos.contains(id);
  }

  void _escucharUsuario(User? user) {
    _favsSub?.cancel();
    _idsFavoritos.clear();
    _error = null;
    notifyListeners();

    if (user == null || Firebase.apps.isEmpty) return;

    _cargando = true;
    notifyListeners();

    _favsSub = FirebaseFirestore.instance
        .collection('usuarios')
        .doc(user.uid)
        .collection('favoritos')
        .snapshots()
        .listen(
      (snapshot) {
        _idsFavoritos
          ..clear()
          ..addAll(snapshot.docs.map((doc) => doc.id));
        _cargando = false;
        _error = null;
        notifyListeners();
      },
      onError: (_) {
        _cargando = false;
        _error = 'No se pudieron cargar los favoritos.';
        notifyListeners();
      },
    );
  }

  Future<void> agregarFavorito(String id) async {
    if (_idsFavoritos.contains(id)) return;
    _idsFavoritos.add(id);
    notifyListeners();

    final docRef = _docFavorito(id);
    if (docRef == null) return;

    try {
      await docRef.set({
        'mascotaId': id,
        'agregadoEn': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      _idsFavoritos.remove(id);
      _error = 'No se pudo guardar el favorito.';
      notifyListeners();
    }
  }

  Future<void> quitarFavorito(String id) async {
    if (!_idsFavoritos.contains(id)) return;
    _idsFavoritos.remove(id);
    notifyListeners();

    final docRef = _docFavorito(id);
    if (docRef == null) return;

    try {
      await docRef.delete();
    } catch (_) {
      _idsFavoritos.add(id);
      _error = 'No se pudo quitar el favorito.';
      notifyListeners();
    }
  }

  Future<void> toggleFavorito(String id) async {
    if (_idsFavoritos.contains(id)) {
      await quitarFavorito(id);
    } else {
      await agregarFavorito(id);
    }
  }

  DocumentReference? _docFavorito(String mascotaId) {
    if (Firebase.apps.isEmpty) return null;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;

    return FirebaseFirestore.instance
        .collection('usuarios')
        .doc(uid)
        .collection('favoritos')
        .doc(mascotaId);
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
    _favsSub?.cancel();
    _idsFavoritos.clear();
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _favsSub?.cancel();
    super.dispose();
  }
}