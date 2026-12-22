import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../data/api_settings_repository.dart';
import '../domain/models/shop_settings.dart';
import '../domain/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return ApiSettingsRepository(ref.watch(dioProvider));
});

final shopSettingsProvider = FutureProvider<ShopSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).getSettings();
});
