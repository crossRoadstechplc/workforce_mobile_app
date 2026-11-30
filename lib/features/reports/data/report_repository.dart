import 'package:dio/dio.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import 'report_models.dart';

class ReportRepository {
  ReportRepository(this._dio);
  final Dio _dio;

  Future<EmployeeReportPage> list({int page = 1, int pageSize = 50}) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.employeeReports,
        queryParameters: {'page': page, 'pageSize': pageSize},
      );
      final data = r.data?['data'] as Map<String, dynamic>? ?? const {};
      final items = (data['items'] as List<dynamic>? ?? const [])
          .map((e) => EmployeeReportSummary.fromJson(e as Map<String, dynamic>))
          .toList();
      return EmployeeReportPage(items: items, unviewedCount: (data['unviewedCount'] as num?)?.toInt() ?? 0);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Opening a report marks it viewed on the server.
  Future<EmployeeReportDetail> get(String id) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>('${ApiEndpoints.employeeReports}/$id');
      return EmployeeReportDetail.fromJson(r.data!['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
