import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'api_exceptions.dart';

/// Normalises every network failure into an [ApiException]. Deliberately
/// avoids `dart:io` (e.g. `SocketException`), which doesn't exist on the
/// Flutter Web build shipped in the Docker image.
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;

  static const Duration _timeout = Duration(seconds: 15);

  Future<dynamic> get(String path) async {
    final Uri uri = Uri.parse('${ApiConstants.baseUrl}$path');

    final http.Response response;
    try {
      response = await _http.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const RequestTimeoutException();
    } on http.ClientException {
      throw const NetworkException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(response.statusCode);
    }

    try {
      return jsonDecode(response.body);
    } on FormatException {
      // Fake Store returns an empty body for unknown ids — treat as bad data.
      throw const DataParsingException();
    }
  }
}
