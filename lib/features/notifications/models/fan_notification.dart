import 'package:flutter/material.dart';

enum NotificationKind {
  game(Icons.sports_basketball_outlined),
  score(Icons.scoreboard_outlined),
  announcement(Icons.campaign_outlined),
  news(Icons.article_outlined);

  const NotificationKind(this.icon);
  final IconData icon;
}

/// One message in the fan's notification inbox.
class FanNotification {
  const FanNotification({
    required this.title,
    required this.body,
    required this.sentAt,
    required this.kind,
    this.isRead = false,
    this.route,
  });

  final String title;
  final String body;
  final DateTime sentAt;
  final NotificationKind kind;
  final bool isRead;

  /// App page to open when tapped, e.g. '/games'.
  final String? route;

  /// "Just now", "5m ago", "3h ago", "Yesterday", "Dec 12".
  String timeAgo([DateTime? now]) {
    final n = now ?? DateTime.now();
    final diff = n.difference(sentAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(sentAt.year, sentAt.month, sentAt.day);
    final days = today.difference(day).inDays;
    if (days == 0) return '${diff.inHours}h ago';
    if (days == 1) return 'Yesterday';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[sentAt.month - 1]} ${sentAt.day}';
  }

  bool isToday([DateTime? now]) {
    final n = now ?? DateTime.now();
    return sentAt.year == n.year &&
        sentAt.month == n.month &&
        sentAt.day == n.day;
  }
}
