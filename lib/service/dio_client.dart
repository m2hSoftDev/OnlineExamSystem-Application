import 'package:dio/dio.dart';

class JavaApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      // 10.0.2.2 is the special IP to reach your PC from an Android Emulator.
      // If using a real phone, use your PC's actual IP (e.g., 192.168.1.5).
      baseUrl: 'http://10.0.2.2:8080/api', 
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  static Dio get dio => _dio;
}