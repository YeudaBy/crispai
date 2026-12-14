import 'package:crispai_api/crispai_api.dart' as api;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../auth/session.dart';

/// How quantities in recipes are shown. The server converts recipes to the viewer's choice, so
/// the app only stores it.
enum Units { metric, imperial }

/// Saves the viewer's units on their account, as the website's settings page does.
abstract class UnitsRepository {
  /// Returns the viewer as the server has them after the change. Throws on failure.
  Future<Viewer> set(Units units);
}

final unitsRepositoryProvider = Provider<UnitsRepository>(
  (ref) => ApiUnitsRepository(ref.watch(apiProvider)),
);

class ApiUnitsRepository implements UnitsRepository {
  ApiUnitsRepository(this._api);
  final api.CrispaiApi _api;

  @override
  Future<Viewer> set(Units units) async {
    final response = await _api.getMeApi().meUpdate(
      meUpdate: api.MeUpdate(
        (b) => b.measurementSystem = api.MeasurementSystem.valueOf(units.name),
      ),
    );
    return Viewer.fromMe(response.data!);
  }
}

/// The units the API sent, as the app's own value.
Units unitsFrom(api.MeasurementSystem system) => Units.values.byName(system.name);
