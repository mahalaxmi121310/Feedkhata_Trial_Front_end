import 'package:dio/dio.dart';

import '../../../core/network/api_envelope.dart';
import '../domain/dashboard_repository.dart';
import '../domain/models/dashboard_data.dart';

class ApiDashboardRepository implements DashboardRepository {
  ApiDashboardRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<DashboardData> getDashboard() async {
    final env = await _api.get('/dashboard');
    return DashboardData.fromJson(env.asMap());
  }
}
