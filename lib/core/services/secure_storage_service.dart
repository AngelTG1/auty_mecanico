import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  // Instancia única del almacenamiento seguro
  static const FlutterSecureStorage _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true, // 🔐 Almacenamiento cifrado en Android
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
      // 🔐 Mantiene los datos incluso tras reinicio del dispositivo
    ),
  );

  // --------------------------------------------------
  // 🔵 GUARDAR UN VALOR (siempre cifrado)
  // --------------------------------------------------
  static Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  // --------------------------------------------------
  // 🔵 LEER UN VALOR
  // --------------------------------------------------
  static Future<String?> read(String key) async {
    return await _storage.read(key: key);
  }

  // --------------------------------------------------
  // 🔵 BORRAR UNA LLAVE ESPECÍFICA
  // --------------------------------------------------
  static Future<void> delete(String key) async {
    await _storage.delete(key: key);
  }

  // --------------------------------------------------
  // 🔵 LIMPIAR TODO (logout)
  // --------------------------------------------------
  static Future<void> clear() async {
    await _storage.deleteAll();
  }
}
