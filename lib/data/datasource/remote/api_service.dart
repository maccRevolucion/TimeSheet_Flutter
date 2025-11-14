import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:timesheet_clean/data/models/employee_model.dart';
import 'package:timesheet_clean/data/models/api_response.dart';

part 'api_service.g.dart';

/// ApiService - Equivalente a tu ApiService.kt de Retrofit
///
/// IMPORTANTE: Después de crear este archivo, ejecuta:
/// flutter pub run build_runner build --delete-conflicting-outputs
@RestApi(baseUrl: "http://172.16.5.6:8000/api/web/")
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  /// POST Asistencia
  /// Equivalente a: suspend fun postAsistencia(@Field("id_empleado") idEmployee: Int)
  @POST("attendances")
  @FormUrlEncoded()
  Future<ApiResponse> postAttendance(
      @Field("id_empleado") int idEmployee,
      );

  /// GET Empleados con paginación
  /// Equivalente a: suspend fun getEmployees(@Query("pages") page: Int)
  @GET("employees")
  Future<ApiResponseEmployee> getEmployees(
      @Query("pages") int page,
      );

  /// GET Búsqueda de empleados
  /// Equivalente a: suspend fun searchEmployeeByName(...)
  @GET("search/employee/{employee_name}/cedis/{id_cedis}")
  Future<ApiResponseEmployee> searchEmployeeByName(
      @Path("employee_name") String name,
      @Path("id_cedis") int cedisId,
      );
}

/// Configuración de Dio (equivalente a tu OkHttpClient)
class DioClient {
  static Dio createDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Interceptor para logs (como OkHttp Logging Interceptor)
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        logPrint: (object) => print('🌐 API: $object'),
      ),
    );

    // Interceptor para manejo de errores
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          print('❌ Error de red: ${error.message}');
          if (error.response != null) {
            print('📄 Status: ${error.response?.statusCode}');
            print('📄 Data: ${error.response?.data}');
          }
          return handler.next(error);
        },
      ),
    );

    return dio;
  }
}