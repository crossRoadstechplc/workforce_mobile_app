import 'package:dio/dio.dart';

import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import 'weekly_task_models.dart';

class WeeklyTaskRepository {
  WeeklyTaskRepository(this._dio);
  final Dio _dio;

  Map<String, dynamic> _data(Response<Map<String, dynamic>> r) =>
      (r.data?['data'] as Map?)?.cast<String, dynamic>() ?? const {};

  List<WeeklyTask> _items(Map<String, dynamic> data) =>
      (data['items'] as List? ?? const []).map((e) => WeeklyTask.fromJson((e as Map).cast<String, dynamic>())).toList();

  /// Flat list (tasks and sub-tasks) of one week.
  Future<WeeklyTaskWeek> week(DateTime weekStart, {bool includeDeleted = false}) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.weeklyTasks,
        queryParameters: {'weekStart': TaskDates.key(weekStart), if (includeDeleted) 'includeDeleted': 'true'},
      );
      return WeeklyTaskWeek.fromJson(_data(r));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<WeeklyTaskSuggestions> suggestions() async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(ApiEndpoints.weeklyTaskCategories);
      final data = _data(r);
      List<String> strings(Object? v) => (v as List? ?? const []).map((e) => e.toString()).toList();
      return WeeklyTaskSuggestions(categories: strings(data['items']), assignees: strings(data['assignees']));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<WeeklyTask>> create(List<WeeklyTaskDraft> drafts) async {
    try {
      if (drafts.length == 1) {
        final r = await _dio.post<Map<String, dynamic>>(ApiEndpoints.weeklyTasks, data: drafts.first.toJson());
        return [WeeklyTask.fromJson(_data(r))];
      }
      final r = await _dio.post<Map<String, dynamic>>(
        ApiEndpoints.weeklyTasksBulk,
        data: {'tasks': drafts.map((d) => d.toJson()).toList()},
      );
      return _items(_data(r));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<WeeklyTask> update(String id, Map<String, dynamic> patch) async {
    try {
      final r = await _dio.patch<Map<String, dynamic>>('${ApiEndpoints.weeklyTasks}/$id', data: patch);
      return WeeklyTask.fromJson(_data(r));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<WeeklyTask> delete(String id) async {
    try {
      final r = await _dio.delete<Map<String, dynamic>>('${ApiEndpoints.weeklyTasks}/$id');
      return WeeklyTask.fromJson(_data(r));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<WeeklyTask> restore(String id) async {
    try {
      final r = await _dio.post<Map<String, dynamic>>('${ApiEndpoints.weeklyTasks}/$id/restore', data: const {});
      return WeeklyTask.fromJson(_data(r));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  // ---- Direct supervisor (my team) ----------------------------------------

  Future<List<TeamMemberWeek>> team(DateTime weekStart) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.weeklyTaskTeam,
        queryParameters: {'weekStart': TaskDates.key(weekStart)},
      );
      return (_data(r)['items'] as List? ?? const [])
          .map((e) => TeamMemberWeek.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<WeeklyTaskWeek> teamMember(String employeeId, DateTime weekStart) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        '${ApiEndpoints.weeklyTaskTeam}/$employeeId',
        queryParameters: {'weekStart': TaskDates.key(weekStart)},
      );
      return WeeklyTaskWeek.fromJson(_data(r));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<WeeklyTaskReview?> saveReview(
    String employeeId, {
    required DateTime weekStart,
    required WeeklyMeetingStatus status,
    String? generalNote,
    String? privateNote,
  }) async {
    try {
      final r = await _dio.put<Map<String, dynamic>>(
        '${ApiEndpoints.weeklyTaskTeam}/$employeeId/review',
        data: {
          'weekStart': TaskDates.key(weekStart),
          'status': status.api,
          'generalNote': generalNote?.trim() ?? '',
          'privateNote': privateNote?.trim() ?? '',
        },
      );
      return WeeklyTaskReview.fromJson(_data(r));
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<void> clearReview(String employeeId, DateTime weekStart) async {
    try {
      await _dio.delete<Map<String, dynamic>>(
        '${ApiEndpoints.weeklyTaskTeam}/$employeeId/review',
        queryParameters: {'weekStart': TaskDates.key(weekStart)},
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<WeeklyTaskLogEntry>> logs(DateTime weekStart) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        ApiEndpoints.weeklyTaskLogs,
        queryParameters: {'weekStart': TaskDates.key(weekStart), 'pageSize': 100},
      );
      return (_data(r)['items'] as List? ?? const [])
          .map((e) => WeeklyTaskLogEntry.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
