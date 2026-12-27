/// Categories used to style each in-app notification item.
enum NotificationType {
  order('Order Update'),
  offer('Special Offer'),
  delivery('Delivery'),
  account('Account'),
  security('Security Alert');

  const NotificationType(this.label);
  final String label;
}

/// Immutable model for an in-app notification.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.type,
    this.fullDetails,
    this.infoLabel,
    this.infoValue,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final NotificationType type;

  /// Extended message displayed in the notification detail bottom sheet.
  final String? fullDetails;

  /// Optional metadata displayed as a clean highlight row in the detail sheet.
  final String? infoLabel;
  final String? infoValue;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      type: type,
      fullDetails: fullDetails,
      infoLabel: infoLabel,
      infoValue: infoValue,
      isRead: isRead ?? this.isRead,
    );
  }
}
