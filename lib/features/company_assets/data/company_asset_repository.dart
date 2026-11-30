import 'package:dio/dio.dart';

import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import 'company_asset_models.dart';

class CompanyAssetRepository {
  CompanyAssetRepository(this._dio);

  final Dio _dio;

  Future<({List<CompanyAsset> items, int pendingCount})> list() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(ApiEndpoints.companyAssets);
      final data = response.data?['data'] as Map<String, dynamic>? ?? const {};
      final list = data['items'] as List<dynamic>? ?? const [];
      return (
        items: list.map((item) => CompanyAsset.fromJson(item as Map<String, dynamic>)).toList(),
        pendingCount: data['pendingCount'] as int? ?? 0,
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }

  Future<CompanyAsset> accept(String id) async {
    return _respond(id, 'accept');
  }

  Future<CompanyAsset> decline(String id, String note) async {
    return _respond(id, 'decline', note: note);
  }

  Future<CompanyAsset> _respond(String id, String action, {String? note}) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '${ApiEndpoints.companyAssets}/$id/$action',
        data: {if (note != null && note.trim().isNotEmpty) 'note': note.trim()},
      );
      return CompanyAsset.fromJson(response.data!['data'] as Map<String, dynamic>);
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
