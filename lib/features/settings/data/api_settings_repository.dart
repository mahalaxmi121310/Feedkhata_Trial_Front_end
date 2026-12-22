import 'package:dio/dio.dart';

import '../../../core/network/api_envelope.dart';
import '../domain/models/shop_settings.dart';
import '../domain/settings_repository.dart';

class ApiSettingsRepository implements SettingsRepository {
  ApiSettingsRepository(Dio dio) : _api = ApiClient(dio);

  final ApiClient _api;

  @override
  Future<ShopSettings> getSettings() async {
    final env = await _api.get('/settings');
    return ShopSettings.fromJson(env.asMap());
  }

  @override
  Future<ShopSettings> updateSettings(ShopSettings settings) async {
    final env = await _api.put('/settings', data: settings.toJson());
    return ShopSettings.fromJson(env.asMap());
  }
}
