import 'package:crispai/app/layout.dart';
import 'package:crispai/features/recipes/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('window size classes', () {
    expect(windowSizeFor(390), WindowSize.compact); // phone
    expect(windowSizeFor(700), WindowSize.medium); // small tablet / phone landscape
    expect(windowSizeFor(1024), WindowSize.expanded); // large tablet
  });

  test('grid columns grow with width', () {
    expect(gridColumnsFor(360), 1);
    expect(gridColumnsFor(700), 2);
    expect(gridColumnsFor(1024), 3);
    expect(gridColumnsFor(4000), 5);
  });

  test('servings format', () {
    expect(formatServings(4), '4');
    expect(formatServings(2.5), '2.5');
  });
}
