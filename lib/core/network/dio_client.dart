import 'package:dio/dio.dart';

import '../config/api_config.dart';

Dio buildDio() => Dio(
  BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    queryParameters: {'apikey': ApiConfig.apiKey},
  ),
);
