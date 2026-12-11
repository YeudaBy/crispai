import 'package:crispai/features/updates/app_updates.dart';
import 'package:crispai/features/updates/update_policy.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 12, 11, 12);

UpdateInfo _available({
  int priority = 0,
  bool flexible = true,
  bool immediate = true,
  DateTime? declinedAt,
}) => UpdateInfo(
  availability: UpdateAvailability.available,
  availableVersionCode: 42,
  priority: priority,
  flexibleAllowed: flexible,
  immediateAllowed: immediate,
  declinedAt: declinedAt,
);

void main() {
  test('no update means nothing to do', () {
    for (final availability in [UpdateAvailability.notAvailable, UpdateAvailability.unknown]) {
      expect(decideUpdate(UpdateInfo(availability: availability), now: _now), UpdateAction.none);
    }
  });

  test('ordinary releases are offered as a background (flexible) update', () {
    expect(decideUpdate(_available(), now: _now), UpdateAction.startFlexible);
    expect(decideUpdate(_available(priority: 3), now: _now), UpdateAction.startFlexible);
  });

  test('high-priority releases use the full-screen (immediate) flow', () {
    expect(decideUpdate(_available(priority: 4), now: _now), UpdateAction.startImmediate);
    expect(decideUpdate(_available(priority: 5), now: _now), UpdateAction.startImmediate);
  });

  test('high priority falls back to flexible when Play does not allow immediate', () {
    expect(
      decideUpdate(_available(priority: 5, immediate: false), now: _now),
      UpdateAction.startFlexible,
    );
  });

  test('nothing is offered when Play allows neither flow', () {
    expect(
      decideUpdate(_available(flexible: false, immediate: false), now: _now),
      UpdateAction.none,
    );
  });

  test('"not now" on a version is respected for three days', () {
    final yesterday = _now.subtract(const Duration(days: 1));
    final lastWeek = _now.subtract(const Duration(days: 7));
    expect(decideUpdate(_available(declinedAt: yesterday), now: _now), UpdateAction.none);
    expect(decideUpdate(_available(declinedAt: lastWeek), now: _now), UpdateAction.startFlexible);
    // A high-priority release is still shown.
    expect(
      decideUpdate(_available(priority: 4, declinedAt: yesterday), now: _now),
      UpdateAction.startImmediate,
    );
  });

  test('a downloaded update asks to install, whatever else Play says', () {
    const info = UpdateInfo(
      availability: UpdateAvailability.inProgress,
      installStatus: InstallStatus.downloaded,
      immediateAllowed: true,
    );
    expect(decideUpdate(info, now: _now), UpdateAction.promptInstall);
  });

  test('a download in progress is followed, not restarted', () {
    for (final status in [
      InstallStatus.pending,
      InstallStatus.downloading,
      InstallStatus.installing,
    ]) {
      final info = UpdateInfo(
        availability: UpdateAvailability.inProgress,
        installStatus: status,
        immediateAllowed: true,
      );
      expect(decideUpdate(info, now: _now), UpdateAction.followDownload, reason: '$status');
    }
  });

  test('an interrupted immediate update is resumed', () {
    const info = UpdateInfo(availability: UpdateAvailability.inProgress, immediateAllowed: true);
    expect(decideUpdate(info, now: _now), UpdateAction.resumeImmediate);
  });

  test('reads what the Android side sends', () {
    final info = UpdateInfo.fromMap({
      'availability': 'available',
      'installStatus': 'downloading',
      'availableVersionCode': 42,
      'priority': 4,
      'stalenessDays': null,
      'flexibleAllowed': true,
      'immediateAllowed': false,
      'declinedAtMillis': _now.millisecondsSinceEpoch,
    });
    expect(info.availability, UpdateAvailability.available);
    expect(info.installStatus, InstallStatus.downloading);
    expect(info.priority, 4);
    expect(info.stalenessDays, isNull);
    expect(info.flexibleAllowed, isTrue);
    expect(info.immediateAllowed, isFalse);
    expect(info.declinedAt, _now);
    expect(
      UpdateInfo.fromMap({'availability': 'something new'}).availability,
      UpdateAvailability.unknown,
    );
    final state = InstallState.fromMap({
      'installStatus': 'downloading',
      'bytesDownloaded': 25,
      'totalBytes': 100,
    });
    expect(state.progress, 0.25);
    expect(const InstallState(InstallStatus.pending).progress, isNull);
  });
}
