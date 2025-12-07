class ApiConstants {
  static const String baseUrl = 'https://auty-microservices-production.up.railway.app';

  // AUTH
  static const String auth = '$baseUrl/API/v1/u/auth';
  static const String mechanics = '$baseUrl/API/v1/u/mechanics';
  static const String users = '$baseUrl/API/v1/u/users';

  // LOCATION
  static const String location = '$baseUrl/API/v1/l/location';

  // COMMENTS
  static const String comments = '$baseUrl/API/v1/c';

  // USER SERVICE (imagenes)
  static const String userServiceBase =
      'https://fortunate-balance-production-8ac4.up.railway.app';
  static const String userServiceUsers = '$userServiceBase/users';
  static const String imagesBase = '$userServiceBase/uploads/profile';

  // ⭐ CHAT SERVICE - RUTA CORREGIDA (sin 's')
  static const String chat = '$baseUrl/API/v1/m/chat';

  // ⭐ EVALUATE SERVICE
  static const String evaluate = '$baseUrl/API/v1/e/evaluate';
  static const String questions = '$baseUrl/API/v1/e/questions';
}
