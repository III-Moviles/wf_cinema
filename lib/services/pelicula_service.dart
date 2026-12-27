import 'package:firebase_database/firebase_database.dart';

class PeliculaService {
  final DatabaseReference _peliculasRef = FirebaseDatabase.instance.ref(
    'peliculas',
  );

  // Registrar una película.
  Future<void> guardarPelicula({
    required String titulo,
    required String categoria,
    required String sinopsis,
    required int anio,
    String imagenUrl = '',
    String videoUrl = '',
  }) async {
    final nuevaPelicula = _peliculasRef.push();

    await nuevaPelicula.set({
      'titulo': titulo,
      'categoria': categoria,
      'sinopsis': sinopsis,
      'anio': anio,
      'imagenUrl': imagenUrl,
      'videoUrl': videoUrl,
      'fechaRegistro': ServerValue.timestamp,
    });
  }

  // Obtener todas las películas.
  Future<List<Map<String, dynamic>>> obtenerPeliculas() async {
    final snapshot = await _peliculasRef.get();
    return _convertirPeliculas(snapshot);
  }

  // Escuchar cambios en tiempo real.
  Stream<List<Map<String, dynamic>>> escucharPeliculas() {
    return _peliculasRef.onValue.map((event) {
      return _convertirPeliculas(event.snapshot);
    });
  }

  // Convertir los datos de Firebase en una lista.
  List<Map<String, dynamic>> _convertirPeliculas(DataSnapshot snapshot) {
    if (!snapshot.exists) {
      return [];
    }

    return snapshot.children.map((pelicula) {
      final datos = Map<String, dynamic>.from(pelicula.value as Map);

      return {'id': pelicula.key, ...datos};
    }).toList();
  }
}
