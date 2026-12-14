import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../app/app_icon.dart';
import '../../app/durations.dart';
import '../../app/feedback.dart';
import '../../app/ingredient_picture.dart';
import '../../app/layout.dart';
import '../../app/motion.dart';
import '../../app/steam_loader.dart';
import '../../app/theme.dart';
import '../../app/toasts.dart';
import '../../core/clock_timers.dart';
import '../../core/home_surfaces.dart';
import '../../core/image_files.dart';
import '../../core/timer_notifications.dart';
import '../../l10n/generated/app_localizations.dart';
import '../recipes/domain.dart';
import '../recipes/recipe_repository.dart';
import '../recipes/step_media.dart';
import 'cook_text_size.dart';
import 'cooking_progress.dart';
import 'timers.dart';

final _cookRecipeProvider = FutureProvider.autoDispose.family<RecipeDetail, (String, double?)>(
  (ref, key) => ref.watch(recipeRepositoryProvider).recipe(key.$1, servings: key.$2),
);

/// Full-screen, wake-locked, one step per page. On tablets and in landscape the step's
/// ingredients and the running timers sit in a side panel.
class CookingScreen extends ConsumerStatefulWidget {
  const CookingScreen({super.key, required this.recipeId, this.servings});
  final String recipeId;
  final double? servings;

  @override
  ConsumerState<CookingScreen> createState() => _CookingScreenState();
}

class _CookingScreenState extends ConsumerState<CookingScreen> {
  final _pages = PageController();
  final _timers = <CookingTimer>[];
  final _alerted = <String>{};

  /// Timers whose notification already says "done".
  final _notifiedDone = <String>{};
  late final TimerNotifications _notifications = ref.read(timerNotificationsProvider);
  Timer? _ticker;
  int _page = 0;

  /// The loaded recipe, once there is one; progress is saved against its steps.
  RecipeDetail? _recipe;
  bool _restoreStarted = false;
  Timer? _saveSoon;
  late final CookingProgressStore _progress = ref.read(cookingProgressStoreProvider);
  late final HomeSurfaces _homeSurfaces;

  /// The step text size on top of the phone's own, kept between visits.
  double _textScale = 1;
  late final CookTextStore _textStore = ref.read(cookTextStoreProvider);

  // Two fingers on a step pinch its text bigger or smaller. The pointers are watched directly so
  // a one-finger swipe still turns the page; while two are down the pages stay still.
  final _fingers = <int, Offset>{};
  ({double spread, double scale})? _pinch;

  void _fingerDown(PointerDownEvent e) {
    _fingers[e.pointer] = e.localPosition;
    if (_fingers.length == 2) {
      setState(() => _pinch = (spread: spreadOf(_fingers.values), scale: _textScale));
    }
  }

  void _fingerMove(PointerMoveEvent e) {
    if (!_fingers.containsKey(e.pointer)) return;
    _fingers[e.pointer] = e.localPosition;
    final pinch = _pinch;
    if (pinch == null || _fingers.length < 2) return;
    final next = pinchCookText(pinch.scale, pinch.spread, spreadOf(_fingers.values));
    if (next != _textScale) setState(() => _textScale = next);
  }

  void _fingerUp(PointerEvent e) {
    _fingers.remove(e.pointer);
    if (_pinch != null && _fingers.length < 2) {
      setState(() => _pinch = null);
      unawaited(_textStore.save(_textScale));
      // A page turn that started before the second finger came down goes back where it was.
      if (_pages.hasClients) {
        unawaited(
          _pages.animateToPage(
            _page,
            duration: Motion.of(context, Motion.fast),
            curve: Motion.curve,
          ),
        );
      }
    }
  }

  void _stepText(int delta) {
    final next = stepCookText(_textScale, delta);
    if (next == _textScale) return;
    AppFeedback.tick();
    setState(() => _textScale = next);
    unawaited(_textStore.save(next));
  }

  @override
  void initState() {
    super.initState();
    unawaited(
      _textStore.load().then((scale) {
        if (mounted && _pinch == null) setState(() => _textScale = scale);
      }),
    );
    // Read now: the last save runs from dispose(), when ref can no longer be used.
    _homeSurfaces = ref.read(homeSurfacesProvider);
    WakelockPlus.enable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    if (_saveSoon?.isActive ?? false) unawaited(_saveNow());
    _saveSoon?.cancel();
    _ticker?.cancel();
    _pages.dispose();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _tick() {
    if (_timers.isEmpty || !mounted) return;
    final now = DateTime.now();
    for (final timer in _timers) {
      if (timer.isRunning && timer.isDone(now) && _notifiedDone.add(timer.id)) {
        unawaited(_notifyDone(timer));
      }
      if (timer.isRunning && timer.isDone(now) && _alerted.add(timer.id)) {
        AppFeedback.attention();
        SystemSound.play(SystemSoundType.alert);
        AppToaster.of(context).message('${AppLocalizations.of(context).timerDone} ${timer.label}');
      }
    }
    setState(() {});
  }

  Future<void> _startTimer(RecipeStep step, TimerSpec spec) async {
    final t = AppLocalizations.of(context);
    final id = '${step.id}:${spec.id}';
    final label = spec.label ?? t.stepNumber(step.number);
    final duration = Duration(seconds: spec.seconds);
    AppFeedback.tick();
    setState(() {
      _timers.removeWhere((timer) => timer.id == id);
      _alerted.remove(id);
      _timers.add(CookingTimer.start(id, label, duration, DateTime.now()));
      _notifiedDone.remove(id);
    });
    _changed();
    unawaited(_notifyRunning(_timers.last));
    // Also set the timer in the phone's Clock app: it rings even if Crispi is closed.
    final inClock = await ref.read(clockTimersProvider).start(duration, '${t.appName}: $label');
    if (inClock && mounted) {
      // The Clock app rings, so the in-app alert stays quiet for this timer.
      _alerted.add(id);
      AppToaster.of(context).message(t.timerInClock);
    }
  }

  /// Resumes where the cook left off (on this device, or on another one when signed in).
  Future<void> _restore(RecipeDetail recipe) async {
    final saved = await _progress.load(recipe.id);
    if (!mounted || saved == null || saved.isEmpty) return;
    final t = AppLocalizations.of(context);
    final now = DateTime.now();
    final restored = <CookingTimer>[];
    for (final s in saved.timers) {
      for (final step in recipe.steps) {
        for (final spec in step.timers.where((spec) => spec.id == s.timerId)) {
          restored.add(
            CookingTimer(
              id: '${step.id}:${spec.id}',
              label: spec.label ?? t.stepNumber(step.number),
              duration: Duration(seconds: spec.seconds),
              startedAt: s.startedAt?.toLocal(),
              pausedRemaining: s.pausedRemaining == null
                  ? null
                  : Duration(seconds: s.pausedRemaining!),
            ),
          );
        }
      }
    }
    final page = recipe.steps.indexWhere((step) => step.id == saved.currentStepId);
    if (page <= 0 && restored.isEmpty) return;
    setState(() {
      _timers
        ..clear()
        ..addAll(restored);
      // Timers that ran out while the app was closed have already rung (or were missed).
      _alerted.addAll(restored.where((timer) => timer.isDone(now)).map((timer) => timer.id));
      _notifiedDone.addAll(restored.where((timer) => timer.isDone(now)).map((timer) => timer.id));
    });
    for (final timer in restored.where((timer) => timer.isRunning && !timer.isDone(now))) {
      unawaited(_notifyRunning(timer));
    }
    if (page > 0) _pages.jumpToPage(page);
    _changed();
    AppToaster.of(context).message(t.cookResumed, action: t.cookStartOver, onAction: _startOver);
  }

  void _startOver() {
    for (final timer in _timers) {
      unawaited(_notifications.cancel(timer.id));
    }
    setState(() {
      _timers.clear();
      _alerted.clear();
    });
    _pages.jumpToPage(0);
    _saveSoon?.cancel();
    final recipe = _recipe;
    if (recipe == null) return;
    unawaited(_progress.clear(recipe.id));
    unawaited(_homeSurfaces.cooking(cookingNow(recipe, 0, const [], DateTime.now())));
  }

  /// Saves progress shortly after a change (page turns and timer taps come in bursts).
  void _changed() {
    _saveSoon?.cancel();
    _saveSoon = Timer(const Duration(seconds: 1), () => unawaited(_saveNow()));
  }

  Future<void> _saveNow() async {
    _saveSoon?.cancel();
    final recipe = _recipe;
    if (recipe == null) return;
    unawaited(_homeSurfaces.cooking(cookingNow(recipe, _page, _timers, DateTime.now())));
    if (_page >= recipe.steps.length) {
      await _progress.clear(recipe.id); // finished: nothing to resume
      return;
    }
    await _progress.save(
      recipe.id,
      CookingProgress(
        currentStepId: recipe.steps[_page].id,
        timers: [
          for (final timer in _timers)
            SavedTimer(
              timerId: timer.id.split(':').last,
              startedAt: timer.startedAt,
              pausedRemaining: timer.pausedRemaining?.inSeconds,
            ),
        ],
        updatedAt: DateTime.now(),
      ),
    );
  }

  void _go(int delta, int total) {
    final next = (_page + delta).clamp(0, total);
    if (Motion.reduced(context)) {
      _pages.jumpToPage(next);
    } else {
      _pages.animateToPage(next, duration: Motion.slow, curve: Motion.curve);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(_cookRecipeProvider((widget.recipeId, widget.servings)));
    final recipe = async.value;
    if (recipe == null) {
      return Scaffold(
        body: Center(child: async.hasError ? Text(t.errorGeneric) : const SteamLoader()),
      );
    }
    _recipe = recipe;
    if (!_restoreStarted) {
      _restoreStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _restore(recipe));
    }
    final steps = recipe.steps;
    final total = steps.length; // the last page is "done"
    final byId = recipe.ingredientsById;
    final size = MediaQuery.sizeOf(context);
    final sidePanel = context.windowSize != WindowSize.compact || size.width > size.height;
    final direction = recipe.isRtl ? TextDirection.rtl : TextDirection.ltr;
    final step = _page < total ? steps[_page] : null;
    final stepIngredients = [
      for (final id in step?.ingredientIds ?? const <String>[])
        if (byId[id] != null) byId[id]!,
    ];

    final textScale = MediaQuery.textScalerOf(context).scale(1) * _textScale;
    final pager = Listener(
      onPointerDown: _fingerDown,
      onPointerMove: _fingerMove,
      onPointerUp: _fingerUp,
      onPointerCancel: _fingerUp,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
        child: PageView.builder(
          controller: _pages,
          physics: _pinch == null ? null : const NeverScrollableScrollPhysics(),
          itemCount: total + 1,
          onPageChanged: (i) {
            // The last page means every step is done.
            i == total ? AppFeedback.success() : AppFeedback.tick();
            setState(() => _page = i);
            _changed();
          },
          itemBuilder: (context, index) => index == total
              ? _DonePage(onBack: () => context.pop())
              : _StepPage(
                  step: steps[index],
                  total: total,
                  ingredients: sidePanel
                      ? const []
                      : [
                          for (final id in steps[index].ingredientIds)
                            if (byId[id] != null) byId[id]!,
                        ],
                  onTimer: (spec) => _startTimer(steps[index], spec),
                ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: t.cookExit,
          icon: const AppIcon(TablerIcon.close),
          onPressed: () => context.pop(),
        ),
        title: Text(recipe.title, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: t.cookTextSmaller,
            onPressed: _textScale <= minCookText ? null : () => _stepText(-1),
            icon: AppIcon(TablerIcon.minus, semanticLabel: t.cookTextSmaller),
          ),
          IconButton(
            tooltip: t.cookTextBigger,
            onPressed: _textScale >= maxCookText ? null : () => _stepText(1),
            icon: AppIcon(TablerIcon.plus, semanticLabel: t.cookTextBigger),
          ),
        ],
      ),
      body: SafeArea(
        child: Directionality(
          textDirection: direction,
          child: Column(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: total == 0 ? 1 : (_page / total).clamp(0, 1)),
                duration: Motion.of(context, Motion.slow),
                curve: Motion.curve,
                builder: (context, value, _) => LinearProgressIndicator(value: value),
              ),
              Expanded(
                child: sidePanel
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(flex: 3, child: pager),
                          const VerticalDivider(width: 1),
                          SizedBox(
                            width: 320,
                            child: _SidePanel(
                              ingredients: stepIngredients,
                              timers: _timers,
                              coverUrl: recipe.coverUrl,
                              onChanged: _replaceTimer,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(child: pager),
                          if (_timers.isNotEmpty)
                            _TimerTray(
                              timers: _timers,
                              coverUrl: recipe.coverUrl,
                              onChanged: _replaceTimer,
                            ),
                        ],
                      ),
              ),
              _NavBar(
                canBack: _page > 0,
                canNext: _page < total,
                onBack: () => _go(-1, total),
                onNext: () => _go(1, total),
              ),
            ],
          ),
        ),
      ),
    );
  }

  TimerNotificationText _notificationText(CookingTimer timer) {
    final t = AppLocalizations.of(context);
    return (
      channel: t.timerNotificationChannel,
      recipe: _recipe?.title ?? '',
      label: timer.label,
      doneTitle: t.timerDone,
    );
  }

  /// The countdown in the notification shade, with the recipe's photo.
  Future<void> _notifyRunning(CookingTimer timer) async {
    final text = _notificationText(timer);
    final picture = await ref.read(timerPicturesProvider).load(_recipe?.coverUrl);
    // The timer may have been paused or removed while the photo loaded.
    final current = _timers.where((t) => t.id == timer.id).firstOrNull;
    if (current == null || !current.isRunning) return;
    await _notifications.running(
      timer.id,
      text: text,
      endsAt: DateTime.now().add(current.remaining(DateTime.now())),
      picture: picture,
    );
  }

  Future<void> _notifyDone(CookingTimer timer) async {
    final text = _notificationText(timer);
    final picture = await ref.read(timerPicturesProvider).load(_recipe?.coverUrl);
    await _notifications.done(timer.id, text: text, picture: picture);
  }

  void _replaceTimer(CookingTimer? updated, String id) {
    if (updated == null || !updated.isRunning) {
      unawaited(_notifications.cancel(id));
    } else {
      _notifiedDone.remove(id);
      unawaited(_notifyRunning(updated));
    }
    setState(() {
      final i = _timers.indexWhere((t) => t.id == id);
      if (i < 0) return;
      if (updated == null) {
        _timers.removeAt(i);
      } else {
        _timers[i] = updated;
      }
    });
    _changed();
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.step,
    required this.total,
    required this.ingredients,
    required this.onTimer,
  });

  final RecipeStep step;
  final int total;
  final List<Ingredient> ingredients;
  final ValueChanged<TimerSpec> onTimer;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(t.stepOf(step.number, total), style: theme.textTheme.titleMedium),
          ),
          if (step.section != null) Text(step.section!, style: theme.textTheme.titleSmall),
          const SizedBox(height: 16),
          Text(step.text, style: theme.textTheme.headlineSmall?.copyWith(height: 1.5)),
          if (formatStepTime(t, step.minutes, step.timeKind) case final time?) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                AppIcon(TablerIcon.clock, size: 20, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    time,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (step.media != null) ...[
            const SizedBox(height: 16),
            StepMediaView(media: step.media!, stepLabel: t.stepNumber(step.number)),
          ],
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final spec in step.timers)
                ShadButton.secondary(
                  height: _navHeight(context),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  onPressed: () => onTimer(spec),
                  leading: const AppIcon(TablerIcon.alarmPlus),
                  child: Flexible(
                    child: Text(
                      spec.label == null
                          ? formatShort(spec.seconds)
                          : '${spec.label} · ${formatShort(spec.seconds)}',
                    ),
                  ),
                ),
            ],
          ),
          if (ingredients.isNotEmpty) ...[
            const SizedBox(height: 24),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(t.cookYouNeed, style: theme.textTheme.titleMedium),
            ),
            for (final i in ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: _IngredientRow(ingredient: i, style: theme.textTheme.titleLarge, size: 44),
              ),
          ],
        ],
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.ingredients,
    required this.timers,
    required this.onChanged,
    this.coverUrl,
  });
  final List<Ingredient> ingredients;
  final List<CookingTimer> timers;
  final String? coverUrl;
  final void Function(CookingTimer?, String) onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (timers.isNotEmpty) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _PhotoBackdrop(
              url: coverUrl,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Builder(
                        builder: (context) =>
                            Text(t.timers, style: Theme.of(context).textTheme.titleMedium),
                      ),
                    ),
                    for (final timer in timers) _TimerTile(timer: timer, onChanged: onChanged),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 32),
        ],
        Text(t.cookYouNeed, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final i in ingredients)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: _IngredientRow(ingredient: i, style: theme.textTheme.titleMedium, size: 36),
          ),
      ],
    );
  }
}

class _TimerTray extends StatelessWidget {
  const _TimerTray({required this.timers, required this.onChanged, this.coverUrl});
  final List<CookingTimer> timers;
  final String? coverUrl;
  final void Function(CookingTimer?, String) onChanged;

  @override
  Widget build(BuildContext context) => _PhotoBackdrop(
    url: coverUrl,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (final timer in timers) _TimerTile(timer: timer, onChanged: onChanged)],
    ),
  );
}

/// The running timers sit on the recipe's own photo, blurred and darkened so the countdown
/// stays readable; the text switches to the dark theme there. With no photo: a plain surface.
class _PhotoBackdrop extends StatelessWidget {
  const _PhotoBackdrop({required this.url, required this.child});
  final String? url;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null) {
      return Material(color: Theme.of(context).colorScheme.surfaceContainerHigh, child: child);
    }
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6, tileMode: TileMode.clamp),
              child: RecipeImage(url),
            ),
          ),
        ),
        // A scrim strong enough for white text over any photo (WCAG AA on bright images).
        const Positioned.fill(child: ColoredBox(color: Color(0xB3000000))),
        Theme(
          data: buildTheme(Brightness.dark),
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ],
    );
  }
}

class _TimerTile extends StatelessWidget {
  const _TimerTile({required this.timer, required this.onChanged});
  final CookingTimer timer;
  final void Function(CookingTimer?, String) onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final now = DateTime.now();
    final done = timer.isDone(now);
    final theme = Theme.of(context);
    return ListTile(
      title: Text(timer.label),
      subtitle: Text(
        done ? t.timerDone : formatClock(timer.remaining(now)),
        style: theme.textTheme.headlineSmall?.copyWith(
          color: done ? theme.colorScheme.error : null,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!done)
            IconButton(
              tooltip: timer.isRunning ? t.timerPause : t.timerResume,
              icon: AppIcon(timer.isRunning ? TablerIcon.pause : TablerIcon.play),
              onPressed: () => onChanged(
                timer.isRunning ? timer.pause(DateTime.now()) : timer.resume(DateTime.now()),
                timer.id,
              ),
            ),
          IconButton(
            tooltip: t.timerRemove,
            icon: const AppIcon(TablerIcon.close),
            onPressed: () => onChanged(null, timer.id),
          ),
        ],
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.canBack,
    required this.canNext,
    required this.onBack,
    required this.onNext,
  });

  final bool canBack;
  final bool canNext;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    // Big (64 dp) targets: hands are often busy or messy in the kitchen.
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: ShadButton.outline(
              height: _navHeight(context),
              width: double.infinity,
              enabled: canBack,
              onPressed: canBack ? onBack : null,
              child: Flexible(child: Text(t.cookPrevious, textAlign: TextAlign.center)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ShadButton(
              height: _navHeight(context),
              width: double.infinity,
              enabled: canNext,
              onPressed: canNext ? onNext : null,
              child: Flexible(child: Text(t.cookNext, textAlign: TextAlign.center)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DonePage extends StatelessWidget {
  const _DonePage({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(TablerIcon.confetti, size: 64, color: Theme.of(context).colorScheme.primary),
          Text(t.cookDone, style: Theme.of(context).textTheme.headlineMedium),
          Text(t.cookDoneBody),
          const SizedBox(height: 16),
          ShadButton(onPressed: onBack, child: Text(t.backToRecipe)),
        ],
      ),
    );
  }
}

/// Cooking-mode buttons are 64 dp tall for messy hands; with larger text they grow to fit
/// (a height of 0 lets the button size itself).
double _navHeight(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 16.5 ? 0 : 64;

/// What the "cooking now" widget and the "continue cooking" shortcut show for [page] of
/// [recipe]. Null once the cook has turned past the last step.
CookingNow? cookingNow(RecipeDetail recipe, int page, List<CookingTimer> timers, DateTime now) {
  if (page < 0 || page >= recipe.steps.length) return null;
  final step = recipe.steps[page];
  return CookingNow(
    recipeId: recipe.id,
    title: recipe.title,
    stepNumber: page + 1,
    stepCount: recipe.steps.length,
    stepText: step.text,
    rtl: recipe.isRtl,
    updatedAt: now,
    timers: [
      for (final timer in timers)
        if (!timer.isDone(now))
          CookingNowTimer(
            label: timer.label,
            remaining: timer.remaining(now),
            endsAt: timer.isRunning ? now.add(timer.remaining(now)) : null,
          ),
    ],
  );
}

/// An ingredient in cooking mode, with its drawing when the line is linked to the catalog.
class _IngredientRow extends StatelessWidget {
  const _IngredientRow({required this.ingredient, required this.style, required this.size});
  final Ingredient ingredient;
  final TextStyle? style;
  final double size;

  @override
  Widget build(BuildContext context) {
    final url = ingredient.imageUrl;
    if (url == null) return Text(ingredient.display, style: style);
    return Row(
      children: [
        IngredientPicture(url: url, size: size),
        const SizedBox(width: 12),
        Expanded(child: Text(ingredient.display, style: style)),
      ],
    );
  }
}
