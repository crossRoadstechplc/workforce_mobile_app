import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/api/api_client.dart';
import '../../auth/application/session_controller.dart';
import '../data/report_models.dart';
import '../data/report_repository.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(dioProvider)),
);

final reportListControllerProvider =
    AsyncNotifierProvider<ReportListController, EmployeeReportPage>(ReportListController.new);

class ReportListController extends AsyncNotifier<EmployeeReportPage> {
  static const _empty = EmployeeReportPage(items: [], unviewedCount: 0);

  @override
  Future<EmployeeReportPage> build() async {
    final userId = ref.watch(sessionControllerProvider.select((s) => s.user?.id));
    if (userId == null) return _empty;
    return ref.read(reportRepositoryProvider).list();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(() => ref.read(reportRepositoryProvider).list());
  }
}

final reportDetailProvider = FutureProvider.autoDispose.family<EmployeeReportDetail, String>((ref, id) async {
  final detail = await ref.watch(reportRepositoryProvider).get(id);
  // The server stamps viewedAt on first open; refresh the list so the "New" badge clears.
  if (detail.summary.viewedAt != null) {
    Future.microtask(() => ref.invalidate(reportListControllerProvider));
  }
  return detail;
});
