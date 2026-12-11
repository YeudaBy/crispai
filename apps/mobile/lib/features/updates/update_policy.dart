import 'app_updates.dart';

/// What to do after asking Play about updates.
enum UpdateAction {
  /// Nothing to offer, or we asked recently.
  none,

  /// Offer the update; it downloads in the background while the app stays usable.
  startFlexible,

  /// A high-priority release: show Play's full-screen update flow.
  startImmediate,

  /// An immediate update was interrupted (the app was closed or sent to the background):
  /// pick it up again, as Google asks apps to do.
  resumeImmediate,

  /// A flexible update finished downloading: offer to install it, which restarts the app.
  promptInstall,

  /// A flexible update is downloading: wait for the install state stream.
  followDownload,
}

/// Releases with at least this priority (set when the release is uploaded) use the
/// full-screen flow. Everything else is a flexible update.
const immediatePriority = 4;

/// After "not now" on a flexible update we don't ask about that version again for this long.
const declineSnooze = Duration(days: 3);

UpdateAction decideUpdate(UpdateInfo info, {required DateTime now}) {
  switch (info.installStatus) {
    case InstallStatus.downloaded:
      return UpdateAction.promptInstall;
    case InstallStatus.pending || InstallStatus.downloading || InstallStatus.installing:
      return UpdateAction.followDownload;
    default:
      break;
  }

  switch (info.availability) {
    case UpdateAvailability.inProgress:
      return info.immediateAllowed ? UpdateAction.resumeImmediate : UpdateAction.none;
    case UpdateAvailability.available:
      if (info.priority >= immediatePriority && info.immediateAllowed) {
        return UpdateAction.startImmediate;
      }
      if (!info.flexibleAllowed) return UpdateAction.none;
      final declined = info.declinedAt;
      if (declined != null && now.difference(declined) < declineSnooze) {
        return UpdateAction.none;
      }
      return UpdateAction.startFlexible;
    case UpdateAvailability.notAvailable || UpdateAvailability.unknown:
      return UpdateAction.none;
  }
}
