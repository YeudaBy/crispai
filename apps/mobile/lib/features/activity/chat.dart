import 'package:material_ui/material_ui.dart';

import 'activity_repository.dart';

/// "What's cooking" laid out like a group chat (the website's features/activity/chat.ts).

/// One line of the chat: a day's divider or a message.
sealed class ChatRow {
  const ChatRow();
}

class ChatDay extends ChatRow {
  const ChatDay(this.day);

  /// Midnight of that day, on the phone's clock.
  final DateTime day;
}

class ChatMessage extends ChatRow {
  const ChatMessage({
    required this.item,
    required this.own,
    required this.first,
    required this.last,
  });

  final ActivityItem item;

  /// Posted by the person looking at the chat: their bubble sits on the other side.
  final bool own;

  /// Opens a run of messages from one person: it carries the name, avatar and tail.
  final bool first;

  /// Closes a run: more space follows it.
  final bool last;
}

DateTime chatDay(DateTime at) {
  final local = at.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Lays the feed out like a group chat: oldest first, a divider at each new day, and messages from
/// the same person in a row grouped under one name. The API sends the newest first. Anonymous
/// posts never group, since two of them may be two different people.
List<ChatRow> chatRows(List<ActivityItem> newestFirst, String? viewerId) {
  final items = newestFirst.reversed.toList();
  final rows = <ChatRow>[];
  DateTime? lastDay;
  for (var i = 0; i < items.length; i++) {
    final item = items[i];
    final day = chatDay(item.createdAt);
    if (day != lastDay) {
      rows.add(ChatDay(day));
      lastDay = day;
    }
    final prev = i > 0 ? items[i - 1] : null;
    final next = i + 1 < items.length ? items[i + 1] : null;
    rows.add(
      ChatMessage(
        item: item,
        own: viewerId != null && item.actor?.id == viewerId,
        first: prev == null || !_sameRun(prev, item),
        last: next == null || !_sameRun(item, next),
      ),
    );
  }
  return rows;
}

bool _sameRun(ActivityItem a, ActivityItem b) =>
    a.actor != null && a.actor!.id == b.actor?.id && chatDay(a.createdAt) == chatDay(b.createdAt);

/// Name colours, like a group chat's: each person keeps one. Every pair reads at 4.5:1 or more on
/// the bubble, the first on white and the second on the dark bubble. The same pairs as the web.
const _nameColors = [
  (Color(0xFFB5381F), Color(0xFFF4A48C)),
  (Color(0xFF0F766E), Color(0xFF5EEAD4)),
  (Color(0xFF4F46E5), Color(0xFFA5B4FC)),
  (Color(0xFFA21CAF), Color(0xFFF0ABFC)),
  (Color(0xFF4D7C0F), Color(0xFFBEF264)),
  (Color(0xFFA16207), Color(0xFFFCD34D)),
  (Color(0xFF0369A1), Color(0xFF7DD3FC)),
  (Color(0xFFBE123C), Color(0xFFFDA4AF)),
];

/// The colour of a person's name, the same for them everywhere (and the same as on the web).
Color nameColor(String id, Brightness brightness) {
  var hash = 0;
  for (final unit in id.codeUnits) {
    hash = (hash * 31 + unit).toSigned(32);
  }
  final pair = _nameColors[hash.abs() % _nameColors.length];
  return brightness == Brightness.dark ? pair.$2 : pair.$1;
}
