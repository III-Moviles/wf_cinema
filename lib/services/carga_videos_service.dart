import 'pelicula_storage_service.dart';

class CargaVideosService {
  final PeliculaStorageService _peliculaStorageService =
      PeliculaStorageService();

  Future<List<String>> cargarVideosIniciales() async {
    final resultados = <String>[];

    final videos = [
      {
        'id': '-P9pBcAU9CKIqdxhlsen',
        'titulo': 'Spider-Man',
        'ruta': 'assets/videos/spiderman.mp4',
        'archivo': 'spiderman.mp4',
      },
      {
        'id': '-P9pBcCWrIKsSi9d7lZc',
        'titulo': 'Rápidos y Furiosos',
        'ruta': 'assets/videos/rfx.mp4',
        'archivo': 'rfx.mp4',
      },
      {
        'id': '-P9pBcEN4ROJ-vZxFJTB',
        'titulo': 'Avengers: Doomsday',
        'ruta': 'assets/videos/doomsday.mp4',
        'archivo': 'doomsday.mp4',
      },
    ];

    for (final video in videos) {
      final url = await _peliculaStorageService.subirVideoYActualizarPelicula(
        peliculaId: video['id']!,
        rutaAsset: video['ruta']!,
        nombreArchivo: video['archivo']!,
      );

      resultados.add('${video['titulo']}: $url');
    }

    return resultados;
  }
}
