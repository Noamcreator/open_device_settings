//
//  Generated file. Do not edit.
//

// clang-format off

#include "generated_plugin_registrant.h"

#include <open_device_settings/open_device_settings_plugin.h>

void fl_register_plugins(FlPluginRegistry* registry) {
  g_autoptr(FlPluginRegistrar) open_device_settings_registrar =
      fl_plugin_registry_get_registrar_for_plugin(registry, "OpenDeviceSettingsPlugin");
  open_device_settings_plugin_register_with_registrar(open_device_settings_registrar);
}
