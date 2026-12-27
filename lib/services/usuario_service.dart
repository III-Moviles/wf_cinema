
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class UsuarioService {
  final DatabaseReference _usuariosRef =
      FirebaseDatabase.instance.ref('usuarios');

  Future<void> guardarUsuario(User usuario) async {
    final referencia = _usuariosRef.child(usuario.uid);

    await referencia.set({
      'uid': usuario.uid,
      'nombre': usuario.displayName ?? '',
      'correo': usuario.email ?? '',
      'foto': usuario.photoURL ?? '',
      'fechaRegistro': ServerValue.timestamp,
      'ultimoAcceso': ServerValue.timestamp,
    });
  }

  Future<Map<String, dynamic>?> obtenerUsuario(String uid) async {
    final snapshot = await _usuariosRef.child(uid).get();

    if (!snapshot.exists) {
      return null;
    }

    return Map<String, dynamic>.from(
      snapshot.value as Map,
    );
  }

  Future<void> actualizarUltimoAcceso(String uid) async {
    await _usuariosRef.child(uid).update({
      'ultimoAcceso': ServerValue.timestamp,
    });
  }
}
