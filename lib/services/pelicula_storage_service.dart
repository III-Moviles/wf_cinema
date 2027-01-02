import 'package:firebase_core/firebase_core.dart';

import 'pelicula_service.dart';
import 'storage_service.dart';

class PeliculaStorageService {
  final StorageService _storageService = StorageService();
  final PeliculaService _peliculaService = PeliculaService();

  /// Sube un video y actualiza su URL en Realtime Database.
  /// Evita subir nuevamente un video que ya tiene URL registrada.
  Future<String> subirVideoYActualizarPelicula({
    required String peliculaId,
    required String rutaAsset,
    required String nombreArchivo,
  }) async {
    try {
      // Comprobar si ya existe una URL registrada.
      final urlExistente = await _peliculaService.obtenerVideoUrl(
        id: peliculaId,
      );

      if (urlExistente != null) {
        return urlExistente;
      }

      // Subir el archivo a Firebase Storage.
      final videoUrl = await _storageService.subirVideoDesdeAssets(
        rutaAsset: rutaAsset,
        nombreArchivo: nombreArchivo,
      );

      // Actualizar la película en Realtime Database.
      await _peliculaService.actualizarVideoUrl(
        id: peliculaId,
        videoUrl: videoUrl,
      );

      return videoUrl;
    } on FirebaseException catch (e) {
      throw Exception('Error de Firebase: ${e.message}');
    } catch (e) {
      throw Exception('No se pudo completar la integración: $e');
    }
  }
}
