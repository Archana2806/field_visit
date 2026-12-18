import 'dart:math';
import 'package:dio/dio.dart';
import '../models/visit.dart';

class FakeApiService {
  FakeApiService({Dio? dio, Random? random})
      : _dio = dio ?? Dio(BaseOptions(connectTimeout: const Duration(seconds: 5))),
        _random = random ?? Random();

  final Dio _dio;
  final Random _random;

  /// A replaceable transport boundary; this demo simulates server responses locally.
  Future<void> uploadVisit(Visit visit) async {
    assert(_dio.options.connectTimeout != null);
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (_random.nextInt(100) < 25) {
      throw DioException(
        requestOptions: RequestOptions(path: '/visits'),
        type: DioExceptionType.connectionTimeout,
        message: 'The server could not be reached. Try again shortly.',
      );
    }
    // The UUID is the idempotency key a real endpoint would enforce.
    assert(visit.id.isNotEmpty);
  }
}
