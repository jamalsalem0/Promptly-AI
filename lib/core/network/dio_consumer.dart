import 'package:dio/dio.dart';
import '../errors/exceptions.dart';
import 'api_constants.dart';

class DioConsumer {
  final Dio dio;

  DioConsumer({required this.dio}) {
    dio.options.baseUrl = ApiConstants.baseUrl;
    dio.options.receiveTimeout = const Duration(seconds: 60); 
    dio.options.connectTimeout = const Duration(seconds: 60);
    
    dio.options.headers = {
      'Content-Type': 'application/json',
    };

    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
      ),
    );
  }

  Future<dynamic> post(String path, {Object? data}) async {
    try {
      // 🟢 ضفنا الـ API Key هنا في الـ Query Parameters بدل الـ Headers
      final response = await dio.post(
        path, 
        data: data,
        queryParameters: {
          'key': ApiConstants.apiKey,
        },
      );
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e); 
    }
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await dio.get(
        path, 
        queryParameters: {
          ...?queryParameters,
          'key': ApiConstants.apiKey,
        },
      );
      return response.data;
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  void _handleDioError(DioException error) {
    String errorMessage = "حدث خطأ غير متوقع، يرجى المحاولة لاحقاً.";

    if (error.response != null) {
      try {
        errorMessage = error.response?.data['error']['message'] ?? "خطأ من خوادم جوجل";
      } catch (e) {
        errorMessage = "حدث خطأ في معالجة البيانات من الخادم.";
      }
    } else {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          errorMessage = "انتهى وقت الاتصال، تأكد من جودة الإنترنت.";
          break;
        case DioExceptionType.connectionError:
          errorMessage = "لا يوجد اتصال بالإنترنت.";
          break;
        default:
          errorMessage = "مشكلة في الاتصال بالخادم.";
      }
    }

    throw ServerException(message: errorMessage);
  }
}