import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trustcart/features/notifications/domain/entities/app_notification.dart';

/// Manages in-app notifications (read status, multi-delete, and unread count).
class NotificationsNotifier extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => const [
    AppNotification(
      id: 'n1',
      title: 'Festive Deals are Live! 🎉',
      body: 'Save up to 40% on Electronics, Fashion, and everyday picks.',
      fullDetails:
          'Explore limited-time festive markdowns across top-rated headphones, '
          'apparel, home essentials, and more. Prices are already discounted at '
          'checkout — grab your favorites before stocks run out.',
      infoLabel: 'Offer Validity',
      infoValue: 'Limited time only',
      timeAgo: '10m ago',
      type: NotificationType.offer,
    ),
    AppNotification(
      id: 'n2',
      title: 'Order Placed',
      body: 'Your order #TC-2048 has been confirmed and is being packed.',
      fullDetails:
          'Thank you for shopping with TrustCart! We have received your order '
          'and our team is preparing it for dispatch. You will receive tracking '
          'details as soon as it ships.',
      infoLabel: 'Order ID',
      infoValue: '#TC-2048',
      timeAgo: '1h ago',
      type: NotificationType.order,
    ),
    AppNotification(
      id: 'n3',
      title: 'Security Alert — Login Attempt',
      body: 'A new sign-in was detected on your TrustCart account.',
      fullDetails:
          'We noticed a new login attempt to your TrustCart account from an '
          'Android device. If this was you, no action is needed. If you do not '
          'recognize this activity, please contact support immediately.',
      infoLabel: 'Device',
      infoValue: 'Android • Just now',
      timeAgo: '3h ago',
      type: NotificationType.security,
    ),
    AppNotification(
      id: 'n4',
      title: 'Welcome to TrustCart',
      body: 'Save favorites to your wishlist and check out faster anytime.',
      fullDetails:
          'Thank you for joining TrustCart! Browse curated products, tap the heart '
          'icon to save favorites to your wishlist, and enjoy quick, secure checkout '
          'with live order tracking.',
      infoLabel: 'Account Status',
      infoValue: 'Active & Verified',
      timeAgo: '1d ago',
      type: NotificationType.account,
      isRead: true,
    ),
  ];

  void markAsRead(String id) {
    state = state
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList(growable: false);
  }

  void markAllAsRead() {
    state = state.map((n) => n.copyWith(isRead: true)).toList(growable: false);
  }

  void remove(String id) {
    state = state.where((n) => n.id != id).toList(growable: false);
  }

  void removeSelected(Set<String> ids) {
    if (ids.isEmpty) return;
    state = state.where((n) => !ids.contains(n.id)).toList(growable: false);
  }

  /// Reloads notifications (simulates fetching fresh data on pull-to-refresh).
  Future<void> refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    state = build();
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsNotifier, List<AppNotification>>(
      NotificationsNotifier.new,
    );

final unreadNotificationsCountProvider = Provider<int>(
  (ref) => ref.watch(notificationsProvider).where((n) => !n.isRead).length,
);
