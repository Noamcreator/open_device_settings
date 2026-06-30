#ifndef FLUTTER_PLUGIN_OPEN_DEVICE_SETTINGS_PLUGIN_H_
#define FLUTTER_PLUGIN_OPEN_DEVICE_SETTINGS_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>
#include <string>

namespace open_device_settings {

class OpenDeviceSettingsPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  OpenDeviceSettingsPlugin();

  virtual ~OpenDeviceSettingsPlugin();

  // Bloque la copie du plugin
  OpenDeviceSettingsPlugin(const OpenDeviceSettingsPlugin&) = delete;
  OpenDeviceSettingsPlugin& operator=(const OpenDeviceSettingsPlugin&) = delete;

  // Déplacé en PUBLIC pour que les tests unitaires puissent y accéder
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);

 private:
  // Méthodes utilitaires internes
  bool OpenWindowsSetting(const std::string& panel_name);
  std::string GetUriForPanel(const std::string& panel_name);
};

}  // namespace open_device_settings

#endif  // FLUTTER_PLUGIN_OPEN_DEVICE_SETTINGS_PLUGIN_H_