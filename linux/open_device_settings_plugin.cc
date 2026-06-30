#include "include/open_device_settings/open_device_settings_plugin.h"

#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>
#include <sys/utsname.h>

#include <cstring>

#include "open_device_settings_plugin_private.h"

#define OPEN_DEVICE_SETTINGS_PLUGIN(obj) \
  (G_TYPE_CHECK_INSTANCE_CAST((obj), open_device_settings_plugin_get_type(), \
                              OpenDeviceSettingsPlugin))

struct _OpenDeviceSettingsPlugin {
  GObject parent_instance;
};

G_DEFINE_TYPE(OpenDeviceSettingsPlugin, open_device_settings_plugin, g_object_get_type())

static gboolean launch_command(const gchar* command) {
  GError* error = nullptr;
  gboolean result = g_spawn_command_line_async(command, &error);
  if (!result) {
    g_warning("[open_device_settings] Failed to launch command '%s': %s", command,
              error ? error->message : "unknown error");
    g_clear_error(&error);
  }
  return result;
}

static gchar* build_gnome_control_center_command(const gchar* panel) {
  return g_strdup_printf("gnome-control-center %s", panel);
}

static const gchar* panel_to_gnome_section(const gchar* panel_name) {
  if (strcmp(panel_name, "wifi") == 0 || strcmp(panel_name, "ethernet") == 0 ||
      strcmp(panel_name, "network") == 0 || strcmp(panel_name, "mobileData") == 0 ||
      strcmp(panel_name, "hotspot") == 0 || strcmp(panel_name, "vpn") == 0 ||
      strcmp(panel_name, "airplaneMode") == 0 || strcmp(panel_name, "dataUsage") == 0 ||
      strcmp(panel_name, "dns") == 0) {
    return "network";
  }
  if (strcmp(panel_name, "bluetooth") == 0 || strcmp(panel_name, "bluetoothDevices") == 0) {
    return "bluetooth";
  }
  if (strcmp(panel_name, "display") == 0 || strcmp(panel_name, "brightness") == 0 ||
      strcmp(panel_name, "screenResolution") == 0 || strcmp(panel_name, "screenTimeout") == 0 ||
      strcmp(panel_name, "fontSize") == 0 || strcmp(panel_name, "textSize") == 0 ||
      strcmp(panel_name, "darkMode") == 0) {
    return "display";
  }
  if (strcmp(panel_name, "nightMode") == 0 || strcmp(panel_name, "colorCorrection") == 0 ||
      strcmp(panel_name, "accessibility") == 0 || strcmp(panel_name, "captionSettings") == 0) {
    return "universal-access";
  }
  if (strcmp(panel_name, "wallpaper") == 0) {
    return "background";
  }
  if (strcmp(panel_name, "sound") == 0 || strcmp(panel_name, "volume") == 0 ||
      strcmp(panel_name, "ringtone") == 0 || strcmp(panel_name, "alarms") == 0) {
    return "sound";
  }
  if (strcmp(panel_name, "notification") == 0 || strcmp(panel_name, "doNotDisturb") == 0 ||
      strcmp(panel_name, "notificationListenerSettings") == 0 ||
      strcmp(panel_name, "appNotificationChannel") == 0) {
    return "notifications";
  }
  if (strcmp(panel_name, "apps") == 0 || strcmp(panel_name, "defaultApps") == 0 ||
      strcmp(panel_name, "appPermissions") == 0 || strcmp(panel_name, "appNotifications") == 0) {
    return "applications";
  }
  if (strcmp(panel_name, "storage") == 0) {
    return "disks";
  }
  if (strcmp(panel_name, "security") == 0 || strcmp(panel_name, "privacy") == 0 ||
      strcmp(panel_name, "location") == 0 || strcmp(panel_name, "camera") == 0 ||
      strcmp(panel_name, "microphone") == 0 || strcmp(panel_name, "permissions") == 0 ||
      strcmp(panel_name, "trustedCredentials") == 0 || strcmp(panel_name, "overlayPermission") == 0) {
    return "privacy";
  }
  if (strcmp(panel_name, "screenLock") == 0 || strcmp(panel_name, "fingerprint") == 0 ||
      strcmp(panel_name, "faceRecognition") == 0) {
    return "privacy";
  }
  if (strcmp(panel_name, "battery") == 0 || strcmp(panel_name, "powerSaver") == 0 ||
      strcmp(panel_name, "batteryUsage") == 0 || strcmp(panel_name, "sleep") == 0 ||
      strcmp(panel_name, "powerManagement") == 0 || strcmp(panel_name, "ignoreBatteryOptimization") == 0 ||
      strcmp(panel_name, "writeSystemSettings") == 0) {
    return "power";
  }
  if (strcmp(panel_name, "accounts") == 0 || strcmp(panel_name, "sync") == 0 ||
      strcmp(panel_name, "cloudBackup") == 0 || strcmp(panel_name, "googleAccount") == 0 ||
      strcmp(panel_name, "appleAccount") == 0) {
    return "online-accounts";
  }
  if (strcmp(panel_name, "about") == 0) {
    return "details";
  }
  if (strcmp(panel_name, "language") == 0 || strcmp(panel_name, "region") == 0) {
    return "region";
  }
  if (strcmp(panel_name, "keyboard") == 0 || strcmp(panel_name, "keyboardShortcuts") == 0) {
    return "keyboard";
  }
  if (strcmp(panel_name, "dateTime") == 0) {
    return "datetime";
  }
  if (strcmp(panel_name, "developerOptions") == 0 || strcmp(panel_name, "softwareUpdate") == 0 ||
      strcmp(panel_name, "reset") == 0 || strcmp(panel_name, "backup") == 0 ||
      strcmp(panel_name, "search") == 0 || strcmp(panel_name, "printer") == 0 ||
      strcmp(panel_name, "usb") == 0 || strcmp(panel_name, "touchpad") == 0 ||
      strcmp(panel_name, "mouse") == 0 || strcmp(panel_name, "multipleDisplays") == 0 ||
      strcmp(panel_name, "manageAllFiles") == 0 || strcmp(panel_name, "installUnknownApps") == 0 ||
      strcmp(panel_name, "usageAccess") == 0) {
    return "";
  }
  return nullptr;
}

static gboolean launch_system_settings() {
  g_autofree gchar* gnome_path = g_find_program_in_path("gnome-control-center");
  if (gnome_path != nullptr) {
    return launch_command("gnome-control-center");
  }
  g_autofree gchar* xdg_path = g_find_program_in_path("xdg-open");
  if (xdg_path != nullptr) {
    return launch_command("xdg-open \"settings://\"");
  }
  return FALSE;
}

static gboolean open_device_settings_by_name(const gchar* panel_name) {
  const gchar* section = panel_to_gnome_section(panel_name);
  if (section == nullptr) {
    return launch_system_settings();
  }

  if (section[0] == '\0') {
    return launch_system_settings();
  }

  g_autofree gchar* gnome_path = g_find_program_in_path("gnome-control-center");
  if (gnome_path != nullptr) {
    g_autofree gchar* command = build_gnome_control_center_command(section);
    return launch_command(command);
  }

  return launch_system_settings();
}

static void open_device_settings_plugin_handle_method_call(
    OpenDeviceSettingsPlugin* self,
    FlMethodCall* method_call) {
  g_autoptr(FlMethodResponse) response = nullptr;
  const gchar* method = fl_method_call_get_name(method_call);

  if (strcmp(method, "getPlatformVersion") == 0) {
    response = get_platform_version();
  } else if (strcmp(method, "openSettings") == 0) {
    FlValue* args = fl_method_call_get_args(method_call);
    if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
      response = FL_METHOD_RESPONSE(
          fl_method_error_response_new("INVALID_ARGUMENT",
                                     "Expected argument map for openSettings",
                                     nullptr));
    } else {
      FlValue* panel_value = fl_value_lookup_string(args, "panel");
      if (panel_value == nullptr || fl_value_get_type(panel_value) != FL_VALUE_TYPE_STRING) {
        response = FL_METHOD_RESPONSE(
            fl_method_error_response_new("INVALID_ARGUMENT",
                                       "panel is required",
                                       nullptr));
      } else {
        const gchar* panel_name = fl_value_get_string(panel_value);
        gboolean success = open_device_settings_by_name(panel_name);
        g_autoptr(FlValue) result = fl_value_new_bool(success);
        response = FL_METHOD_RESPONSE(fl_method_success_response_new(result));
      }
    }
  } else if (strcmp(method, "isSupported") == 0) {
    FlValue* args = fl_method_call_get_args(method_call);
    if (fl_value_get_type(args) != FL_VALUE_TYPE_MAP) {
      response = FL_METHOD_RESPONSE(
          fl_method_error_response_new("INVALID_ARGUMENT",
                                     "Expected argument map for isSupported",
                                     nullptr));
    } else {
      FlValue* panel_value = fl_value_lookup_string(args, "panel");
      if (panel_value == nullptr || fl_value_get_type(panel_value) != FL_VALUE_TYPE_STRING) {
        response = FL_METHOD_RESPONSE(
            fl_method_error_response_new("INVALID_ARGUMENT",
                                       "panel is required",
                                       nullptr));
      } else {
        const gchar* panel_name = fl_value_get_string(panel_value);
        const gchar* section = panel_to_gnome_section(panel_name);
        gboolean supported = section != nullptr;
        g_autoptr(FlValue) result = fl_value_new_bool(supported);
        response = FL_METHOD_RESPONSE(fl_method_success_response_new(result));
      }
    }
  } else if (strcmp(method, "openSystemSettings") == 0) {
    gboolean success = launch_system_settings();
    g_autoptr(FlValue) result = fl_value_new_bool(success);
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(result));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
}

FlMethodResponse* get_platform_version() {
  struct utsname uname_data = {};
  uname(&uname_data);
  g_autofree gchar* version = g_strdup_printf("Linux %s", uname_data.version);
  g_autoptr(FlValue) result = fl_value_new_string(version);
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

static void open_device_settings_plugin_dispose(GObject* object) {
  G_OBJECT_CLASS(open_device_settings_plugin_parent_class)->dispose(object);
}

static void open_device_settings_plugin_class_init(OpenDeviceSettingsPluginClass* klass) {
  G_OBJECT_CLASS(klass)->dispose = open_device_settings_plugin_dispose;
}

static void open_device_settings_plugin_init(OpenDeviceSettingsPlugin* self) {}

static void method_call_cb(FlMethodChannel* channel, FlMethodCall* method_call,
                           gpointer user_data) {
  OpenDeviceSettingsPlugin* plugin = OPEN_DEVICE_SETTINGS_PLUGIN(user_data);
  open_device_settings_plugin_handle_method_call(plugin, method_call);
}

void open_device_settings_plugin_register_with_registrar(FlPluginRegistrar* registrar) {
  OpenDeviceSettingsPlugin* plugin = OPEN_DEVICE_SETTINGS_PLUGIN(
      g_object_new(open_device_settings_plugin_get_type(), nullptr));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel =
      fl_method_channel_new(fl_plugin_registrar_get_messenger(registrar),
                            "open_device_settings",
                            FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(channel, method_call_cb,
                                            g_object_ref(plugin),
                                            g_object_unref);

  g_object_unref(plugin);
}
