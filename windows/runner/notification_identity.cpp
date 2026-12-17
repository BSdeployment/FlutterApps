#include "notification_identity.h"

#include <propkey.h>
#include <propvarutil.h>
#include <roapi.h>
#include <shlobj.h>
#include <shobjidl.h>
#include <windows.ui.notifications.h>
#include <wrl/client.h>
#include <wrl/wrappers/corewrappers.h>

#include <memory>
#include <string>

namespace {

using Microsoft::WRL::ComPtr;

// These values also identify the notifier in platform_activity_notifications.dart.
constexpr wchar_t kAppId[] = L"TimeManager.Workspace.ActivityTimers";
constexpr CLSID kActivator = {0x9bc37315,
                              0x3d05,
                              0x43f8,
                              {0x96, 0xdd, 0xa6, 0xa1, 0xea, 0xb3, 0xa6, 0x2e}};

HRESULT RegisterActivator(const std::filesystem::path& executable) {
  wchar_t clsid[39];
  if (StringFromGUID2(kActivator, clsid, ARRAYSIZE(clsid)) == 0) {
    return E_FAIL;
  }
  const std::wstring key =
      std::wstring(L"Software\\Classes\\CLSID\\") + clsid + L"\\LocalServer32";
  const std::wstring command = L"\"" + executable.wstring() + L"\"";
  return HRESULT_FROM_WIN32(RegSetKeyValueW(
      HKEY_CURRENT_USER, key.c_str(), nullptr, REG_SZ, command.c_str(),
      static_cast<DWORD>((command.size() + 1) * sizeof(wchar_t))));
}

HRESULT RegisterShortcut(const std::filesystem::path& executable) {
  PWSTR folder = nullptr;
  HRESULT result = SHGetKnownFolderPath(FOLDERID_Programs, 0, nullptr, &folder);
  if (FAILED(result)) return result;
  const std::unique_ptr<wchar_t, decltype(&CoTaskMemFree)> programs(
      folder, CoTaskMemFree);
  const auto shortcut = std::filesystem::path(programs.get()) / L"Time Manager.lnk";

  ComPtr<IShellLinkW> link;
  result = CoCreateInstance(CLSID_ShellLink, nullptr, CLSCTX_INPROC_SERVER,
                            IID_PPV_ARGS(&link));
  if (FAILED(result)) return result;

  ComPtr<IPersistFile> file;
  result = link.As(&file);
  if (FAILED(result)) return result;

  ComPtr<IPropertyStore> properties;
  result = link.As(&properties);
  if (FAILED(result)) return result;

  const DWORD attributes = GetFileAttributesW(shortcut.c_str());
  if (attributes != INVALID_FILE_ATTRIBUTES) {
    result = file->Load(shortcut.c_str(), STGM_READWRITE);
    if (FAILED(result)) return result;

    PROPVARIANT value;
    PropVariantInit(&value);
    result = properties->GetValue(PKEY_AppUserModel_ID, &value);
    const bool owned = SUCCEEDED(result) && value.vt == VT_LPWSTR &&
                       value.pwszVal != nullptr && wcscmp(value.pwszVal, kAppId) == 0;
    PropVariantClear(&value);
    if (!owned) return HRESULT_FROM_WIN32(ERROR_ALREADY_EXISTS);

    result = properties->GetValue(PKEY_AppUserModel_ToastActivatorCLSID, &value);
    const bool has_activator = SUCCEEDED(result) && value.vt == VT_CLSID &&
                               value.puuid != nullptr && *value.puuid == kActivator;
    PropVariantClear(&value);
    wchar_t current_target[32768] = {};
    if (has_activator &&
        SUCCEEDED(link->GetPath(current_target, ARRAYSIZE(current_target), nullptr,
                                SLGP_RAWPATH)) &&
        _wcsicmp(current_target, executable.c_str()) == 0) {
      return S_OK;
    }
  } else {
    const DWORD error = GetLastError();
    if (error != ERROR_FILE_NOT_FOUND) return HRESULT_FROM_WIN32(error);
  }

  result = link->SetPath(executable.c_str());
  if (FAILED(result)) return result;
  result = link->SetWorkingDirectory(executable.parent_path().c_str());
  if (FAILED(result)) return result;

  PROPVARIANT value;
  result = InitPropVariantFromString(kAppId, &value);
  if (FAILED(result)) return result;
  result = properties->SetValue(PKEY_AppUserModel_ID, value);
  PropVariantClear(&value);
  if (FAILED(result)) return result;

  result = InitPropVariantFromCLSID(kActivator, &value);
  if (FAILED(result)) return result;
  result = properties->SetValue(PKEY_AppUserModel_ToastActivatorCLSID, value);
  PropVariantClear(&value);
  if (FAILED(result)) return result;
  result = properties->Commit();
  if (FAILED(result)) return result;

  result = file->Save(shortcut.c_str(), TRUE);
  if (SUCCEEDED(result)) {
    const LONG change = attributes == INVALID_FILE_ATTRIBUTES ? SHCNE_CREATE
                                                              : SHCNE_UPDATEITEM;
    SHChangeNotify(change, SHCNF_PATHW | SHCNF_FLUSH, shortcut.c_str(), nullptr);
  }
  return result;
}

HRESULT QueryToastSender() {
  using namespace ABI::Windows::UI::Notifications;
  using Microsoft::WRL::Wrappers::HStringReference;

  ComPtr<IToastNotificationManagerStatics> manager;
  HRESULT result = RoGetActivationFactory(
      HStringReference(RuntimeClass_Windows_UI_Notifications_ToastNotificationManager).Get(),
      IID_PPV_ARGS(&manager));
  if (FAILED(result)) return result;

  ComPtr<IToastNotifier> notifier;
  result = manager->CreateToastNotifierWithId(HStringReference(kAppId).Get(),
                                             &notifier);
  if (FAILED(result)) return result;

  NotificationSetting setting{};
  return notifier->get_Setting(&setting);
}

}  // namespace

HRESULT RegisterNotificationIdentity(const std::filesystem::path& executable) {
  HRESULT result = SetCurrentProcessExplicitAppUserModelID(kAppId);
  if (FAILED(result)) return result;

  result = RegisterShortcut(executable);
  if (FAILED(result)) return result;
  return RegisterActivator(executable);
}

HRESULT CheckNotificationSender() {
  const HRESULT result = RoInitialize(RO_INIT_SINGLETHREADED);
  if (FAILED(result)) return result;
  const HRESULT setting = QueryToastSender();
  RoUninitialize();
  return setting;
}
