import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/services.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Sube un video desde los assets a Firebase Storage.
  Future<String> subirVideoDesdeAssets({
    required String rutaAsset,
    required String nombreArchivo,
  }) async {
    try {
      // Leer el archivo local.
      final ByteData archivo = await rootBundle.load(rutaAsset);

      final bytes = archivo.buffer.asUint8List(
        archivo.offsetInBytes,
        archivo.lengthInBytes,
      );

      // Crear la referencia en Firebase Storage.
      final referencia = _storage.ref().child('peliculas').child(nombreArchivo);

      // Subir el video.
      await referencia.putData(
        bytes,
        SettableMetadata(contentType: 'video/mp4'),
      );

      // Obtener la URL de descarga.
      final url = await referencia.getDownloadURL();

      return url;
    } on FirebaseException catch (e) {
      throw Exception('Error de Firebase Storage: ${e.message}');
    } catch (e) {
      throw Exception('No se pudo subir el video: $e');
    }
  }

  /// Obtener la URL de un video existente.
  Future<String> obtenerUrlVideo(String nombreArchivo) async {
    try {
      final referencia = _storage.ref().child('peliculas').child(nombreArchivo);

      return await referencia.getDownloadURL();
    } on FirebaseException catch (e) {
      throw Exception('No se pudo obtener la URL: ${e.message}');
    }
  }
}
