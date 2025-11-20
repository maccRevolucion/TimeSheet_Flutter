import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:timesheet_clean/data/models/employee_model.dart';
import 'package:timesheet_clean/data/models/api_response.dart';

part 'api_service.g.dart';

@RestApi(baseUrl: "http://172.16.1.2:8000/api/web/")
abstract class ApiService {
  factory ApiService(Dio dio, {String baseUrl}) = _ApiService;

  @POST("attendances")
  @FormUrlEncoded()
  Future<ApiResponse> postAttendance(
      @Field("id_empleado") int idEmployee,
      );

  @GET("employees")
  Future<ApiResponseEmployee> getEmployees(
      @Query("pages") int page,
      );

  @GET("search/employee/{employee_name}/cedis/{id_cedis}")
  Future<ApiResponseEmployee> searchEmployeeByName(
      @Path("employee_name") String name,
      @Path("id_cedis") int cedisId,
      );
}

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