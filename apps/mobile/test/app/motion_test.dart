import 'package:crispai/app/motion_widgets.dart';
import 'package:crispai/app/steam_loader.dart';
import 'package:crispai/app/theme.dart';
import 'package:crispai/l10n/generated/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: buildTheme(Brightness.light),
  locale: const Locale('he'),
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(body: Center(child: child)),
  ),
);

double _scale(WidgetTester tester) => tester
    .widget<ScaleTransition>(
      find.descendant(of: find.byType(PopOnToggle), matching: find.byType(ScaleTransition)),
    )
    .scale
    .value;

void main() {
  testWidgets('the steam loader is announced and keeps moving', (tester) async {
    await tester.pumpWidget(_app(const SteamLoader()));
    expect(find.bySemanticsLabel('טוען…'), findsOneWidget);
    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('the steam loader stands still when the phone asks for less motion', (tester) async {
    await tester.pumpWidget(_app(const SteamLoader(), reduceMotion: true));
    expect(find.bySemanticsLabel('טוען…'), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a like pops from 0.9 back to full size', (tester) async {
    await tester.pumpWidget(_app(const PopOnToggle(on: false, child: Text('♥'))));
    expect(_scale(tester), 1);
    await tester.pumpWidget(_app(const PopOnToggle(on: true, child: Text('♥'))));
    await tester.pump();
    expect(_scale(tester), closeTo(0.9, 0.01));
    await tester.pumpAndSettle();
    expect(_scale(tester), 1);
  });

  testWidgets('no pop with less motion', (tester) async {
    await tester.pumpWidget(
      _app(const PopOnToggle(on: false, child: Text('♥')), reduceMotion: true),
    );
    await tester.pumpWidget(
      _app(const PopOnToggle(on: true, child: Text('♥')), reduceMotion: true),
    );
    await tester.pump();
    expect(_scale(tester), 1);
  });

  testWidgets('a count rolls to the new number', (tester) async {
    await tester.pumpWidget(_app(const RollingCount(4)));
    await tester.pumpWidget(_app(const RollingCount(5)));
    await tester.pump(const Duration(milliseconds: 60));
    // Both numbers show while they roll past each other.
    expect(find.text('4'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('4'), findsNothing);
    expect(find.text('5'), findsOneWidget);
  });

  testWidgets('a card that faded in before shows at once', (tester) async {
    await tester.pumpWidget(_app(const FadeInOnce(animate: false, child: Text('card'))));
    expect(
      tester
          .widget<FadeTransition>(
            find.descendant(of: find.byType(FadeInOnce), matching: find.byType(FadeTransition)),
          )
          .opacity
          .value,
      1,
    );
  });
}
