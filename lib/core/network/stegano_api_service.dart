import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

import '../config/app_config.dart';
import '../storage/secure_token_storage.dart';

class BackendException implements Exception {
  BackendException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'BackendException($statusCode): $message';
}

class AuthToken {
  AuthToken({required this.accessToken, required this.tokenType});

  final String accessToken;
  final String tokenType;

  factory AuthToken.fromJson(Map<String, dynamic> json) {
    return AuthToken(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
    );
  }
}

class EncodeResult {
  EncodeResult({
    required this.message,
    required this.imageUrl,
    required this.historyId,
  });

  final String message;
  final String imageUrl;
  final String historyId;

  factory EncodeResult.fromJson(Map<String, dynamic> json) {
    return EncodeResult(
      message: json['message'] as String,
      imageUrl: json['image_url'] as String,
      historyId: json['history_id'] as String,
    );
  }
}

class DecodeResult {
  DecodeResult({
    required this.message,
    required this.hiddenText,
    required this.historyId,
  });

  final String message;
  final String hiddenText;
  final String historyId;

  factory DecodeResult.fromJson(Map<String, dynamic> json) {
    return DecodeResult(
      message: json['message'] as String,
      hiddenText: json['hidden_text'] as String,
      historyId: json['history_id'] as String,
    );
  }
}

class SteganoApiService {
  SteganoApiService()
    : _dio = Dio(BaseOptions(baseUrl: AppConfig.apiV1BaseUrl)) {
    _dio.options.connectTimeout = const Duration(seconds: 15);
    _dio.options.receiveTimeout = const Duration(seconds: 30);

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureTokenStorage.readAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(_mapDioError(error));
        },
      ),
    );
  }

  final Dio _dio;

  Future<AuthToken> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'username': email, 'password': password},
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );

    final token = AuthToken.fromJson(response.data!);
    await SecureTokenStorage.saveAccessToken(token.accessToken);
    return token;
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    await _dio.post<Map<String, dynamic>>(
      '/auth/register',
      data: {'email': email, 'password': password},
    );
  }

  Future<EncodeResult> encodeImage({
    required PlatformFile file,
    required String text,
  }) async {
    final fileName = file.name.isNotEmpty ? file.name : 'image.png';
    final multipart = file.bytes != null
        ? MultipartFile.fromBytes(file.bytes!, filename: fileName)
        : await MultipartFile.fromFile(file.path!, filename: fileName);

    final data = FormData.fromMap({'file': multipart, 'text': text});

    final response = await _dio.post<Map<String, dynamic>>(
      '/stegano/encode',
      data: data,
    );

    return EncodeResult.fromJson(response.data!);
  }

  Future<DecodeResult> decodeImage({required PlatformFile file}) async {
    final fileName = file.name.isNotEmpty ? file.name : 'image.png';
    final multipart = file.bytes != null
        ? MultipartFile.fromBytes(file.bytes!, filename: fileName)
        : await MultipartFile.fromFile(file.path!, filename: fileName);

    final data = FormData.fromMap({'file': multipart});

    final response = await _dio.post<Map<String, dynamic>>(
      '/stegano/decode',
      data: data,
    );

    return DecodeResult.fromJson(response.data!);
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _dio.get<Map<String, dynamic>>('/auth/me');
    return response.data!;
  }

  Future<Map<String, dynamic>> getHistory({int page = 1, int size = 20}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/history/',
      queryParameters: {'page': page, 'size': size},
    );
    return response.data!;
  }

  Future<void> downloadImage({
    required String imageUrl,
    required String savePath,
  }) async {
    final resolvedUrl = resolveImageUrl(imageUrl);
    await _dio.download(resolvedUrl, savePath);
  }

  Future<List<int>> fetchImageBytes(String imageUrl) async {
    final resolvedUrl = resolveImageUrl(imageUrl);
    final response = await _dio.get<List<int>>(
      resolvedUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    return response.data!;
  }

  String resolveImageUrl(String imageUrl) {
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return imageUrl;
    }
    return '${AppConfig.backendBaseUrl}$imageUrl';
  }



  DioException _mapDioError(DioException error) {
    final data = error.response?.data;
    String message = error.message ?? 'Request failed';

    if (data is Map<String, dynamic> && data['detail'] is String) {
      message = data['detail'] as String;
    }

    final lowerMessage = message.toLowerCase();
    final baseUrl = AppConfig.backendBaseUrl.toLowerCase();
    final usingLocalhost =
        baseUrl.contains('127.0.0.1') || baseUrl.contains('localhost');
    final isConnectionProblem =
        error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout;

    if (isConnectionProblem && usingLocalhost) {
      message =
          'Cannot connect to backend at ${AppConfig.backendBaseUrl}. '
          'If you are on Android emulator, use http://10.0.2.2:8000 instead of localhost/127.0.0.1.';
    } else if (isConnectionProblem &&
        lowerMessage.contains('connection refused')) {
      message =
          'Connection refused by backend. Ensure backend is running and accessible at ${AppConfig.backendBaseUrl}.';
    }

    return DioException(
      requestOptions: error.requestOptions,
      response: error.response,
      type: error.type,
      error: BackendException(message, statusCode: error.response?.statusCode),
      message: message,
      stackTrace: error.stackTrace,
    );
  }
}
