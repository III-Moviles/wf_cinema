import 'pelicula_service.dart';

class DatosIniciales {
  final PeliculaService _peliculaService = PeliculaService();

  Future<void> cargarPeliculas() async {
    final peliculas = await _peliculaService.obtenerPeliculas();

    // Evitar registrar las películas nuevamente.
    if (peliculas.isNotEmpty) {
      return;
    }

    await _peliculaService.guardarPelicula(
      titulo: 'Spider-Man: Into the Spider-Verse',
      categoria: 'Animación',
      sinopsis: 'Miles Morales descubre sus poderes y conoce a otros Spider-Man de diferentes universos.',
      anio: 2018,
    );

    await _peliculaService.guardarPelicula(
      titulo: 'Rápidos y Furiosos',
      categoria: 'Acción',
      sinopsis: 'Una historia de velocidad, carreras y amistad.',
      anio: 2001,
    );

    await _peliculaService.guardarPelicula(
      titulo: 'Avengers: Doomsday',
      categoria: 'Acción',
      sinopsis: 'Los héroes se preparan para enfrentar una nueva amenaza.',
      anio: 2026,
    );
  }
}
