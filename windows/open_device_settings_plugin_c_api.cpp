#include "include/open_device_settings/open_device_settings_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "open_device_settings_plugin.h"

void OpenDeviceSettingsPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  open_device_settings::OpenDeviceSettingsPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
