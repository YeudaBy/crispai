import 'dart:async';

import 'package:crispai/features/updates/app_updates.dart';

class FakeAppUpdates implements AppUpdates {
  FakeAppUpdates({this.info, this.result = UpdateFlowResult.accepted});

  UpdateInfo? info;
  UpdateFlowResult result;
  final started = <UpdateType>[];
  int checks = 0;
  int completes = 0;
  final _states = StreamController<InstallState>.broadcast();

  void emit(InstallState state) => _states.add(state);

  @override
  Future<UpdateInfo?> check() async {
    checks++;
    return info;
  }

  @override
  Future<UpdateFlowResult> start(UpdateType type) async {
    started.add(type);
    return result;
  }

  @override
  Future<void> complete() async => completes++;

  @override
  Stream<InstallState> get states => _states.stream;
}
