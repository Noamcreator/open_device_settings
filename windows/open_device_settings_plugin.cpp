#include "open_device_settings_plugin.h"

#include <windows.h>
#include <shellapi.h>

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <string>
#include <map>

namespace open_device_settings {

// static
void OpenDeviceSettingsPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), "open_device_settings",
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<OpenDeviceSettingsPlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

OpenDeviceSettingsPlugin::OpenDeviceSettingsPlugin() {}

OpenDeviceSettingsPlugin::~OpenDeviceSettingsPlugin() {}

void OpenDeviceSettingsPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  
  if (method_call.method_name() == "openSettings") {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    std::string panel_name = "";
    
    if (arguments) {
      auto panel_it = arguments->find(flutter::EncodableValue("panel"));
      if (panel_it != arguments->end() && std::holds_alternative<std::string>(panel_it->second)) {
        panel_name = std::get<std::string>(panel_it->second);
      }
    }

    if (panel_name.empty()) {
      result->Error("INVALID_ARGUMENT", "panel is required");
      return;
    }

    bool success = OpenWindowsSetting(panel_name);
    result->Success(flutter::EncodableValue(success));

  } else if (method_call.method_name() == "isSupported") {
    const auto* arguments = std::get_if<flutter::EncodableMap>(method_call.arguments());
    std::string panel_name = "";
    
    if (arguments) {
      auto panel_it = arguments->find(flutter::EncodableValue("panel"));
      if (panel_it != arguments->end() && std::holds_alternative<std::string>(panel_it->second)) {
        panel_name = std::get<std::string>(panel_it->second);
      }
    }

    // Si le panel renvoie une URI valide, il est supporté sur Windows
    bool supported = !GetUriForPanel(panel_name).empty();
    result->Success(flutter::EncodableValue(supported));

  } else if (method_call.method_name() == "openSystemSettings") {
    // Ouvre la page d'accueil des paramètres Windows
    INT_PTR res = reinterpret_cast<INT_PTR>(ShellExecuteW(
        nullptr, L"open", L"ms-settings:", nullptr, nullptr, SW_SHOWNORMAL));
    result->Success(flutter::EncodableValue(res > 32));
  } else {
    result->NotImplemented();
  }
}

bool OpenDeviceSettingsPlugin::OpenWindowsSetting(const std::string& panel_name) {
  std::string uri_str = GetUriForPanel(panel_name);
  if (uri_str.empty()) {
    // Si l'option n'est pas mappée, on ouvre les paramètres globaux par défaut
    uri_str = "ms-settings:";
  }

  // Convertir la string UTF-8 en wstring (UTF-16) demandée par Windows
  int size_needed = MultiByteToWideChar(CP_UTF8, 0, uri_str.c_str(), (int)uri_str.size(), nullptr, 0);
  std::wstring w_uri_str(size_needed, 0);
  MultiByteToWideChar(CP_UTF8, 0, uri_str.c_str(), (int)uri_str.size(), &w_uri_str[0], size_needed);

  // Exécute la commande système pour ouvrir l'URI ms-settings
  INT_PTR result = reinterpret_cast<INT_PTR>(ShellExecuteW(
      nullptr, L"open", w_uri_str.c_str(), nullptr, nullptr, SW_SHOWNORMAL));
  
  // Sous Windows, une valeur de retour supérieure à 32 indique un succès
  return result > 32;
}

std::string OpenDeviceSettingsPlugin::GetUriForPanel(const std::string& panel_name) {
  // Mapping complet des options Dart vers les protocoles natifs Windows (ms-settings:)
  static const std::map<std::string, std::string> uri_map = {
      // Network
      {"wifi", "ms-settings:network-wifi"},
      {"ethernet", "ms-settings:network-ethernet"},
      {"bluetooth", "ms-settings:bluetooth"},
      {"mobileData", "ms-settings:network-cellular"},
      {"vpn", "ms-settings:network-vpn"},
      {"airplaneMode", "ms-settings:network-airplanemode"},
      {"network", "ms-settings:network"},
      {"dataUsage", "ms-settings:network-datausage"},
      {"dns", "ms-settings:network-ethernet"}, // Géré dans Ethernet/WiFi sous Win10/11

      // Display
      {"display", "ms-settings:display"},
      {"brightness", "ms-settings:display"},
      {"nightMode", "ms-settings:nightlight"},
      {"wallpaper", "ms-settings:personalization-background"},
      {"screenResolution", "ms-settings:display"},
      {"screenTimeout", "ms-settings:powersleep"},
      {"fontSize", "ms-settings:easeofaccess-display"},
      {"textSize", "ms-settings:easeofaccess-display"},
      {"darkMode", "ms-settings:personalization-colors"},
      {"colorCorrection", "ms-settings:easeofaccess-colorfilter"},

      // Sound
      {"sound", "ms-settings:sound"},
      {"volume", "ms-settings:sound-devices"},
      {"notification", "ms-settings:notifications"},
      {"doNotDisturb", "ms-settings:quiethours"}, // Focus assist / Ne pas déranger

      // Apps
      {"apps", "ms-settings:appsfeatures"},
      {"storage", "ms-settings:storagesense"},
      {"defaultApps", "ms-settings:defaultapps"},

      // Security & Privacy
      {"security", "ms-settings:windowsdefender"},
      {"privacy", "ms-settings:privacy"},
      {"location", "ms-settings:privacy-location"},
      {"screenLock", "ms-settings:signinoptions"},
      {"fingerprint", "ms-settings:signinoptions-launchfingerprint"},
      {"faceRecognition", "ms-settings:signinoptions-launchface"},

      // Battery
      {"battery", "ms-settings:batterysaver"},
      {"powerSaver", "ms-settings:batterysaver-settings"},
      {"sleep", "ms-settings:powersleep"},

      // Accounts
      {"accounts", "ms-settings:yourinfo"},
      {"sync", "ms-settings:sync"},
      {"cloudBackup", "ms-settings:backup"},

      // System
      {"about", "ms-settings:about"},
      {"system", "ms-settings:"},
      {"language", "ms-settings:regionlanguage"},
      {"keyboard", "ms-settings:devices-keyboard"},
      {"dateTime", "ms-settings:dateandtime"},
      {"region", "ms-settings:regionlanguage-regionalformat"},
      {"accessibility", "ms-settings:easeofaccess-display"},
      {"softwareUpdate", "ms-settings:windowsupdate"},
      {"reset", "ms-settings:recovery"},
      {"backup", "ms-settings:backup"},
      {"search", "ms-settings:search"},

      // Hardware
      {"camera", "ms-settings:privacy-webcam"},
      {"microphone", "ms-settings:privacy-microphone"},
      {"printer", "ms-settings:printers"},
      {"bluetoothDevices", "ms-settings:bluetooth"},
      {"touchpad", "ms-settings:devices-touchpad"},
      {"mouse", "ms-settings:devices-mouse"},
      {"keyboardShortcuts", "ms-settings:keyboard"},
      {"multipleDisplays", "ms-settings:display"},

      // Family
      {"parentalControls", "ms-settings:family-group"}
  };

  auto it = uri_map.find(panel_name);
  if (it != uri_map.end()) {
    return it->second;
  }
  return ""; // Retourne une string vide si l'option n'existe pas sous Windows
}

}  // namespace open_device_settings