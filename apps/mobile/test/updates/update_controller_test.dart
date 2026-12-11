import 'package:crispai/features/updates/app_updates.dart';
import 'package:crispai/features/updates/update_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_updates.dart';

ProviderContainer _container(FakeAppUpdates updates) {
  final container = ProviderContainer(overrides: [appUpdatesProvider.overrideWithValue(updates)]);
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('starts a flexible update and follows its download', () async {
    final updates = FakeAppUpdates(
      info: const UpdateInfo(
        availability: UpdateAvailability.available,
        flexibleAllowed: true,
        immediateAllowed: true,
      ),
    );
    final container = _container(updates);
    await container.read(updateControllerProvider.notifier).check();
    expect(updates.started, [UpdateType.flexible]);

    updates.emit(const InstallState(InstallStatus.downloading, bytesDownloaded: 1, totalBytes: 4));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(updateControllerProvider).progress, 0.25);

    updates.emit(const InstallState(InstallStatus.downloaded));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(updateControllerProvider).readyToInstall, isTrue);

    await container.read(updateControllerProvider.notifier).install();
    expect(updates.completes, 1);
  });

  test('offers a new update only once per launch', () async {
    final updates = FakeAppUpdates(
      info: const UpdateInfo(
        availability: UpdateAvailability.available,
        priority: 5,
        flexibleAllowed: true,
        immediateAllowed: true,
      ),
      result: UpdateFlowResult.declined,
    );
    final container = _container(updates);
    final controller = container.read(updateControllerProvider.notifier);
    await controller.check();
    await controller.check();
    expect(updates.checks, 2);
    expect(updates.started, [UpdateType.immediate]);
  });

  test('resumes an interrupted immediate update every time', () async {
    final updates = FakeAppUpdates(
      info: const UpdateInfo(availability: UpdateAvailability.inProgress, immediateAllowed: true),
    );
    final controller = _container(updates).read(updateControllerProvider.notifier);
    await controller.check();
    await controller.check();
    expect(updates.started, [UpdateType.immediate, UpdateType.immediate]);
  });

  test('does nothing when the app was not installed from Play', () async {
    final updates = FakeAppUpdates();
    final container = _container(updates);
    await container.read(updateControllerProvider.notifier).check();
    expect(updates.started, isEmpty);
    expect(container.read(updateControllerProvider).status, InstallStatus.unknown);
  });
}
