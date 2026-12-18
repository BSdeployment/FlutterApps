#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include <filesystem>
#include <iostream>

#include "flutter_window.h"
#include "notification_identity.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // Attach to console when present (e.g., 'flutter run') or create a
  // new console when running with a debugger.
  if (!::AttachConsole(ATTACH_PARENT_PROCESS) && ::IsDebuggerPresent()) {
    CreateAndAttachConsole();
  }

  // Initialize COM, so that it is available for use in the library and/or
  // plugins.
  const HRESULT com_status = ::CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);

  wchar_t executable_path[32768];
  const DWORD path_length =
      GetModuleFileNameW(nullptr, executable_path, ARRAYSIZE(executable_path));
  std::filesystem::path data_path = L"data";
  if (path_length > 0 && path_length < ARRAYSIZE(executable_path)) {
    const std::filesystem::path executable(executable_path);
    data_path = executable.parent_path() / L"data";
    if (SUCCEEDED(com_status)) {
      const HRESULT result = RegisterNotificationIdentity(executable);
      if (FAILED(result)) {
        std::cerr << "Windows notification registration failed: 0x" << std::hex
                  << result << '\n';
      }
    }
  }
  flutter::DartProject project(data_path.wstring());

  std::vector<std::string> command_line_arguments =
      GetCommandLineArguments();

  project.set_dart_entrypoint_arguments(std::move(command_line_arguments));

  FlutterWindow window(project);
  Win32Window::Point origin(10, 10);
  Win32Window::Size size(1280, 720);
  if (!window.Create(L"time_manager", origin, size)) {
    if (SUCCEEDED(com_status)) ::CoUninitialize();
    return EXIT_FAILURE;
  }
  window.SetQuitOnClose(true);

  ::MSG msg;
  while (::GetMessage(&msg, nullptr, 0, 0)) {
    ::TranslateMessage(&msg);
    ::DispatchMessage(&msg);
  }

  if (SUCCEEDED(com_status)) ::CoUninitialize();
  return EXIT_SUCCESS;
}
