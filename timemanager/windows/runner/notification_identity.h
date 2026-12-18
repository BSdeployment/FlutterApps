#ifndef RUNNER_NOTIFICATION_IDENTITY_H_
#define RUNNER_NOTIFICATION_IDENTITY_H_

#include <windows.h>

#include <filesystem>

HRESULT RegisterNotificationIdentity(const std::filesystem::path& executable);
HRESULT CheckNotificationSender();

#endif  // RUNNER_NOTIFICATION_IDENTITY_H_
