import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:trustcart/core/constants/api_constants.dart';
import 'package:trustcart/core/error/failure.dart';
import 'package:trustcart/core/network/api_error_handler.dart';
import 'package:trustcart/core/network/dio_client.dart';

/// Abstract network client contract.
///
/// Both local JSON sample data and real Dio HTTP calls implement this interface,
/// allowing seamless switching without changing repositories or UI.
abstract interface class ApiClient {
  Future<Map<String, dynamic>> get(String endpoint);
}

/// Reads structured JSON from a local asset file (e.g. `assets/data/catalog.json`).
///
/// Keeps sample data completely externalized from Dart code while
/// mimicking real API responses.
class LocalJsonApiClient implements ApiClient {
  LocalJsonApiClient({
    AssetBundle? bundle,
    this.assetPath = ApiConstants.sampleCatalogAssetPath,
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String assetPath;

  @override
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final rawJson = await _bundle.loadString(assetPath);
      final decoded = jsonDecode(rawJson);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw const Failure('Invalid JSON format: expected an object at root.');
    } on Failure {
      rethrow;
    } catch (error) {
      throw Failure('Failed to load sample data from $assetPath: $error');
    }
  }
}

/// Live Dio HTTP client backed by [ApiService] and [ApiErrorHandler].
class DioApiClient implements ApiClient {
  const DioApiClient();

  @override
  Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await ApiService.get(endpoint);
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is String) {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
      throw const Failure('Invalid API response: expected a JSON object.');
    } on Failure {
      rethrow;
    } catch (error) {
      throw Failure(ApiErrorHandler.getMessage(error));
    }
  }
}
