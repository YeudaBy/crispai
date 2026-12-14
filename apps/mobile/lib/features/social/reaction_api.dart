import 'package:crispai_api/crispai_api.dart' as api;

import 'reaction_model.dart';

/// Converts reactions between the app's entities and the generated API models.
api.ReactionEmoji reactionToApi(Reaction r) => switch (r) {
  Reaction.heart => api.ReactionEmoji.heart,
  Reaction.yum => api.ReactionEmoji.yum,
  Reaction.fire => api.ReactionEmoji.fire,
  Reaction.clap => api.ReactionEmoji.clap,
  Reaction.laugh => api.ReactionEmoji.laugh,
  Reaction.wow => api.ReactionEmoji.wow,
};

Reaction? _reactionFromApi(api.ReactionEmoji? e) =>
    e == null ? null : Reaction.values.asNameMap()[e.name];

/// The app's summary from the API's. An emoji this build doesn't know is left out.
Reactions reactionsFrom(api.ReactionSummary? s) {
  if (s == null) return Reactions.none;
  return Reactions(
    counts: [
      for (final c in s.counts ?? <api.ReactionCount>[])
        if (_reactionFromApi(c.emoji) case final emoji?) (emoji: emoji, count: c.count),
    ],
    mine: _reactionFromApi(s.mine),
  );
}
