import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../auth/application/session_controller.dart';
import '../data/company_asset_models.dart';
import '../data/company_asset_repository.dart';

final companyAssetRepositoryProvider = Provider<CompanyAssetRepository>(
  (ref) => CompanyAssetRepository(ref.watch(dioProvider)),
);

class CompanyAssetState {
  const CompanyAssetState({this.items = const [], this.pendingCount = 0});

  final List<CompanyAsset> items;
  final int pendingCount;
}

class CompanyAssetController extends AsyncNotifier<CompanyAssetState> {
  final _inFlight = <String>{};

  @override
  Future<CompanyAssetState> build() async {
    final userId = ref.watch(sessionControllerProvider.select((session) => session.user?.id));
    if (userId == null) return const CompanyAssetState();
    return _load();
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_load);
  }

  Future<void> accept(String id) async {
    if (!_inFlight.add(id)) return;
    try {
      await ref.read(companyAssetRepositoryProvider).accept(id);
      await refresh();
    } finally {
      _inFlight.remove(id);
    }
  }

  Future<void> decline(String id, String note) async {
    if (!_inFlight.add(id)) return;
    try {
      await ref.read(companyAssetRepositoryProvider).decline(id, note);
      await refresh();
    } finally {
      _inFlight.remove(id);
    }
  }

  Future<CompanyAssetState> _load() async {
    final result = await ref.read(companyAssetRepositoryProvider).list();
    return CompanyAssetState(items: result.items, pendingCount: result.pendingCount);
  }
}

final companyAssetControllerProvider = AsyncNotifierProvider<CompanyAssetController, CompanyAssetState>(
  CompanyAssetController.new,
);
