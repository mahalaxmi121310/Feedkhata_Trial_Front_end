import 'models/shop_settings.dart';

abstract class SettingsRepository {
  Future<ShopSettings> getSettings();

  Future<ShopSettings> updateSettings(ShopSettings settings);
}
