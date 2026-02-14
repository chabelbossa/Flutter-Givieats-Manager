import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../config/constants.dart';
import '../config/env.dart';
import '../config/translations.dart';
import '../models/user.dart';
import 'storage_service.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException(this.message, {this.statusCode, this.data});

  @override
  String toString() => message;
}

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  late final Dio _dio;
  final StorageService _storage = StorageService();
  User? _currentUser;
  String? _restaurantId;
  bool _initialized = false;
  bool _isRefreshing = false;
  Future<bool>? _refreshFuture;
  int _consecutiveAuthFailures = 0;
  static const int _maxAuthRetries = 2;

  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  String? get restaurantId => _restaurantId;

  Dio get dio => _dio;

  Future<void> init() async {
    if (_initialized) return;

    _dio = Dio(BaseOptions(
      baseUrl: Env.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: ApiConstants.apiTimeout,
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/ld+json',
        'Connection': 'keep-alive',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.getToken();
        if (token != null && token.isNotEmpty) {
          final isAuthPath = options.path.contains('/auth') ||
              options.path.contains('/token/refresh') ||
              options.path.contains('/forgot-password') ||
              options.path.contains('/demande-demo');
          if (!isAuthPath) {
            try {
              if (JwtDecoder.isExpired(token)) {
                final refreshed = await _safeRefreshToken();
                if (refreshed) {
                  final freshToken = await _storage.getToken();
                  options.headers['Authorization'] = 'Bearer $freshToken';
                } else {
                  options.headers['Authorization'] = 'Bearer $token';
                }
              } else {
                final exp = JwtDecoder.getExpirationDate(token);
                final remaining = exp.difference(DateTime.now());
                if (remaining < ApiConstants.tokenRefreshThreshold) {
                  final refreshed = await _safeRefreshToken();
                  if (refreshed) {
                    final freshToken = await _storage.getToken();
                    options.headers['Authorization'] = 'Bearer $freshToken';
                  } else {
                    options.headers['Authorization'] = 'Bearer $token';
                  }
                } else {
                  options.headers['Authorization'] = 'Bearer $token';
                }
              }
            } catch (_) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          final originalRequest = error.requestOptions;
          final isAuthPath = originalRequest.path.contains('/auth') ||
              originalRequest.path.contains('/token/refresh');

          if (!isAuthPath && _consecutiveAuthFailures < _maxAuthRetries) {
            _consecutiveAuthFailures++;
            final refreshed = await _safeRefreshToken();
            if (refreshed) {
              final token = await _storage.getToken();
              originalRequest.headers['Authorization'] = 'Bearer $token';
              try {
                final response = await _dio.fetch(originalRequest);
                _consecutiveAuthFailures = 0;
                return handler.resolve(response);
              } catch (retryError) {
                if (retryError is DioException) {
                  return handler.next(retryError);
                }
                return handler.next(error);
              }
            }
          }
        }
        if (error.response?.statusCode != 401) {
          _consecutiveAuthFailures = 0;
        }
        return handler.next(error);
      },
    ));

    _restaurantId = await _storage.getRestaurantId();
    await _loadCurrentUser();
    _initialized = true;
  }

  Future<bool> login(String email, String password) async {
    try {
      _consecutiveAuthFailures = 0;
      final response = await _dio.post(
        ApiConstants.loginEndpoint,
        data: {'email': email, 'password': password},
      );

      final token = response.data['token'] ?? response.data['access_token'];
      final refreshToken = response.data['refresh_token'];

      if (token != null) {
        await _storage.saveToken(token);
        if (refreshToken != null) {
          await _storage.saveRefreshToken(refreshToken);
        }
        _extractUserFromToken(token);
        await _fetchUserProfile();
        return true;
      }
      return false;
    } on DioException catch (e) {
      throw ApiException(_handleError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<void> _fetchUserProfile() async {
    try {
      final response = await _dio.get(ApiConstants.meEndpoint);
      final data = response.data;
      if (data != null) {
        _currentUser = User.fromJson(data is Map<String, dynamic> ? data : {});
        String? extractedId;

        final restaurants =
            data['agenceRestaurants'] ?? data['restaurants'] ?? [];
        if (restaurants is List && restaurants.isNotEmpty) {
          final firstRestaurant = restaurants.first;
          final restId = firstRestaurant is Map
              ? (firstRestaurant['id']?.toString() ??
                  firstRestaurant['@id']?.toString())
              : firstRestaurant.toString();
          if (restId != null) {
            extractedId = restId
                .replaceAll('/api/details-restaurants/', '')
                .replaceAll('/api/agence-restaurants/', '');
          }
        }

        if (extractedId == null || extractedId.isEmpty) {
          final compte = data['compte'];
          if (compte is Map) {
            final idRest = compte['idRestaurant'] ?? compte['id_restaurant'];
            if (idRest != null) {
              extractedId = idRest.toString();
            }
          }
        }

        if (extractedId == null || extractedId.isEmpty) {
          try {
            final listResponse =
                await _dio.get(ApiConstants.listingRestaurants);
            final listData = listResponse.data;
            List? members;
            if (listData is List) {
              members = listData;
            } else if (listData is Map) {
              members = listData['hydra:member'] ?? listData['member'] ?? [];
            }
            if (members != null && members.isNotEmpty) {
              final first = members.first;
              if (first is Map) {
                var rid = first['id']?.toString();
                if (rid == null || rid.isEmpty) {
                  final atId = first['@id']?.toString() ?? '';
                  final match =
                      RegExp(r'/details-restaurants/(\d+)').firstMatch(atId);
                  if (match != null) rid = match.group(1);
                  if (rid == null || rid.isEmpty) {
                    final personnels = first['personnels'];
                    if (personnels is List && personnels.isNotEmpty) {
                      final pAtId = personnels.first['@id']?.toString() ?? '';
                      final pMatch = RegExp(r'/details-restaurants/(\d+)')
                          .firstMatch(pAtId);
                      if (pMatch != null) rid = pMatch.group(1);
                    }
                  }
                }
                if (rid != null && rid.isNotEmpty) extractedId = rid;
              }
            }
          } catch (_) {}
        }

        if (extractedId != null && extractedId.isNotEmpty) {
          _restaurantId = extractedId;
          await _storage.saveRestaurantId(_restaurantId!);
        }
      }
    } catch (_) {}
  }

  Future<void> logout() async {
    _consecutiveAuthFailures = 0;
    await _storage.clearAuth();
    _currentUser = null;
    _restaurantId = null;
  }

  Future<bool> _safeRefreshToken() {
    if (_isRefreshing && _refreshFuture != null) {
      return _refreshFuture!;
    }
    _refreshFuture = _refreshToken();
    return _refreshFuture!;
  }

  Future<bool> _refreshToken() async {
    _isRefreshing = true;
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return false;

      final response = await _dio.post(
        ApiConstants.tokenRefreshEndpoint,
        data: {'refresh_token': refreshToken},
        options: Options(
          headers: {'Content-Type': 'application/json'},
          extra: {'skipAuth': true},
        ),
      );

      final newToken = response.data['token'] ?? response.data['access_token'];
      final newRefresh = response.data['refresh_token'];

      if (newToken != null) {
        await _storage.saveToken(newToken);
        if (newRefresh != null) {
          await _storage.saveRefreshToken(newRefresh);
        }
        _extractUserFromToken(newToken);
        _consecutiveAuthFailures = 0;
        return true;
      }
      return false;
    } catch (_) {
      return false;
    } finally {
      _isRefreshing = false;
      _refreshFuture = null;
    }
  }

  void _extractUserFromToken(String token) {
    try {
      final decoded = JwtDecoder.decode(token);
      _currentUser = User(
        id: decoded['id']?.toString(),
        prenom: decoded['prenom'] ?? decoded['firstName'] ?? '',
        nom: decoded['nom'] ?? decoded['lastName'] ?? '',
        email: decoded['email'] ?? decoded['username'] ?? '',
        role: decoded['role'] ??
            (decoded['roles'] is List
                ? (decoded['roles'] as List).first?.toString()
                : null) ??
            'employe',
      );
    } catch (_) {}
  }

  Future<void> _loadCurrentUser() async {
    final token = await _storage.getToken();
    if (token != null && token.isNotEmpty) {
      try {
        if (!JwtDecoder.isExpired(token)) {
          _extractUserFromToken(token);
          await _fetchUserProfile();
        } else {
          final refreshed = await _refreshToken();
          if (refreshed) {
            await _fetchUserProfile();
          }
        }
      } catch (_) {
        final refreshed = await _refreshToken();
        if (refreshed) {
          await _fetchUserProfile();
        }
      }
    }
  }

  void setRestaurantId(String id) {
    _restaurantId = id;
    _storage.saveRestaurantId(id);
  }

  Future<Response> get(String path,
      {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw ApiException(_handleError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<Response> post(String path, {dynamic data, Options? options}) async {
    try {
      return await _dio.post(path, data: data, options: options);
    } on DioException catch (e) {
      throw ApiException(_handleError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<Response> patch(String path, {dynamic data, Options? options}) async {
    try {
      final mergedOptions = options ?? Options();
      mergedOptions.headers = {
        ...?mergedOptions.headers,
        'Content-Type': 'application/merge-patch+json',
      };
      return await _dio.patch(path, data: data, options: mergedOptions);
    } on DioException catch (e) {
      throw ApiException(_handleError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<Response> put(String path, {dynamic data}) async {
    try {
      return await _dio.put(path, data: data);
    } on DioException catch (e) {
      throw ApiException(_handleError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<Response> delete(String path) async {
    try {
      return await _dio.delete(path);
    } on DioException catch (e) {
      throw ApiException(_handleError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<Response> uploadFile(String path, String filePath,
      {String fieldName = 'file', Map<String, dynamic>? extraFields}) async {
    try {
      final map = <String, dynamic>{
        fieldName: await MultipartFile.fromFile(filePath),
      };
      if (extraFields != null) map.addAll(extraFields);
      final formData = FormData.fromMap(map);
      return await _dio.post(path,
          data: formData,
          options: Options(
            headers: {'Content-Type': 'multipart/form-data'},
          ));
    } on DioException catch (e) {
      throw ApiException(_handleError(e), statusCode: e.response?.statusCode);
    }
  }

  Future<Response> uploadPatch(String path, String filePath,
      {String fieldName = 'file'}) async {
    try {
      final formData = FormData.fromMap({
        fieldName: await MultipartFile.fromFile(filePath),
      });
      return await _dio.post(path,
          data: formData,
          options: Options(
            headers: {'Content-Type': 'multipart/form-data'},
          ));
    } on DioException catch (e) {
      throw ApiException(_handleError(e), statusCode: e.response?.statusCode);
    }
  }

  String _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AppTranslations.get('error_connection_timeout');
      case DioExceptionType.connectionError:
        return AppTranslations.get('error_server_unreachable');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;
        String? message;
        if (data is Map) {
          message = data['message']?.toString() ??
              data['detail']?.toString() ??
              data['hydra:description']?.toString();
        }
        if (statusCode == 401)
          return message ?? AppTranslations.get('error_invalid_credentials');
        if (statusCode == 403)
          return message ?? AppTranslations.get('error_access_denied');
        if (statusCode == 404)
          return message ?? AppTranslations.get('error_not_found');
        if (statusCode == 422)
          return message ?? AppTranslations.get('error_invalid_data');
        if (statusCode == 500)
          return message ?? AppTranslations.get('error_server');
        return message ?? '${AppTranslations.get('error_code')} $statusCode';
      default:
        return AppTranslations.get('error_generic');
    }
  }

  List<T> parseCollection<T>(
      dynamic data, T Function(Map<String, dynamic>) fromJson) {
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => fromJson(e))
          .toList();
    }
    if (data is Map) {
      final members = data['hydra:member'] ?? data['member'] ?? data['data'];
      if (members is List) {
        return members
            .whereType<Map<String, dynamic>>()
            .map((e) => fromJson(e))
            .toList();
      }
    }
    return [];
  }

  int? parseTotalItems(dynamic data) {
    if (data is Map) {
      return data['hydra:totalItems'] ?? data['totalItems'];
    }
    return null;
  }
}
