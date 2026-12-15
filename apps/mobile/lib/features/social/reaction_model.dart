// The reaction entities, kept free of Flutter so the recipe and social entities can use them.

/// The fixed set of emoji reactions, in the order the picker shows them. The server stores
/// them by name; the app draws the emoji.
enum Reaction {
  heart('❤️'),
  yum('😋'),
  fire('🔥'),
  clap('👏'),
  laugh('😂'),
  wow('😮');

  const Reaction(this.emoji);
  final String emoji;
}

/// What can be reacted to.
enum ReactionTarget { recipe, comment, cookedPost }

/// How many people chose each emoji (most chosen first, only those someone chose) and the
/// viewer's own, if any.
class Reactions {
  const Reactions({this.counts = const [], this.mine});

  static const none = Reactions();

  final List<({Reaction emoji, int count})> counts;
  final Reaction? mine;

  /// The summary after the viewer chose [emoji], or took theirs back when it is null. Used to
  /// show the change at once, before the server answers.
  Reactions withMine(Reaction? emoji) {
    final next = <Reaction, int>{for (final c in counts) c.emoji: c.count};
    if (mine != null) next[mine!] = (next[mine!] ?? 1) - 1;
    if (emoji != null) next[emoji] = (next[emoji] ?? 0) + 1;
    final kept = [
      for (final r in Reaction.values)
        if ((next[r] ?? 0) > 0) (emoji: r, count: next[r]!),
    ]..sort((a, b) => b.count.compareTo(a.count));
    return Reactions(counts: kept, mine: emoji);
  }
}
