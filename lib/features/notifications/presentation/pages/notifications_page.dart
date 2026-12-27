import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trustcart/core/responsive/responsive_layout.dart';
import 'package:trustcart/core/theme/app_theme.dart';
import 'package:trustcart/features/notifications/domain/entities/app_notification.dart';
import 'package:trustcart/features/notifications/presentation/providers/notification_provider.dart';

/// Displays in-app notifications with detail bottom sheet and long-press multi-select.
class NotificationsPage extends ConsumerStatefulWidget {
  const NotificationsPage({super.key});

  @override
  ConsumerState<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends ConsumerState<NotificationsPage> {
  final Set<String> _selectedIds = {};

  bool get _isSelectionMode => _selectedIds.isNotEmpty;

  void _enterSelection(String id) {
    HapticFeedback.mediumImpact();
    setState(() => _selectedIds.add(id));
  }

  void _toggleSelection(String id) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selectedIds.add(id)) {
        _selectedIds.remove(id);
      }
    });
  }

  void _toggleSelectAll(List<AppNotification> items) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedIds.length == items.length) {
        _selectedIds.clear();
      } else {
        _selectedIds
          ..clear()
          ..addAll(items.map((n) => n.id));
      }
    });
  }

  void _clearSelection() {
    setState(_selectedIds.clear);
  }

  void _deleteSelected() {
    final ids = Set<String>.from(_selectedIds);
    ref.read(notificationsProvider.notifier).removeSelected(ids);
    setState(_selectedIds.clear);
  }

  void _openDetails(AppNotification item) {
    ref.read(notificationsProvider.notifier).markAsRead(item.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.80),
      constraints: const BoxConstraints(maxWidth: Breakpoints.tablet),
      builder: (_) => _NotificationDetailSheet(
        item: item.copyWith(isRead: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final theme = Theme.of(context);
    final allSelected = notifications.isNotEmpty &&
        _selectedIds.length == notifications.length;

    return PopScope(
      canPop: !_isSelectionMode,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_isSelectionMode) {
          _clearSelection();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.surfaceLight,
        appBar: _isSelectionMode
            ? AppBar(
                leading: IconButton(
                  onPressed: _clearSelection,
                  tooltip: 'Cancel selection',
                  icon: const Icon(Icons.close_rounded),
                ),
                title: Text('${_selectedIds.length} selected'),
                actions: [
                  TextButton.icon(
                    onPressed: () => _toggleSelectAll(notifications),
                    icon: Icon(
                      allSelected
                          ? Icons.deselect_rounded
                          : Icons.select_all_rounded,
                      size: 19,
                    ),
                    label: Text(allSelected ? 'None' : 'All'),
                  ),
                  IconButton(
                    onPressed: _deleteSelected,
                    tooltip: 'Delete selected',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppTheme.badgeCrimson,
                    ),
                  ),
                ],
              )
            : AppBar(
                title: const Text('Notifications'),
                actions: [
                  if (unreadCount > 0)
                    TextButton(
                      onPressed: () => ref
                          .read(notificationsProvider.notifier)
                          .markAllAsRead(),
                      child: const Text('Mark all read'),
                    ),
                ],
              ),
        body: RefreshIndicator(
          color: AppTheme.primaryPurple,
          backgroundColor: Colors.white,
          onRefresh: () =>
              ref.read(notificationsProvider.notifier).refresh(),
          child: notifications.isEmpty
              ? LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              RepaintBoundary(
                                child: Image.asset(
                                  'assets/images/empty_notifications.webp',
                                  height: 240,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                )
                                    .animate(
                                      onPlay: (c) => c.repeat(reverse: true),
                                    )
                                    .moveY(
                                      begin: 0,
                                      end: -8,
                                      duration: 1400.ms,
                                      curve: Curves.easeInOutSine,
                                    ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'No notifications',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 280),
                                child: Text(
                                  'You’re all caught up! Updates and offers will appear here.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade600,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              : Center(
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: Breakpoints.tablet),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                    itemCount: notifications.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = notifications[index];
                      final isSelected = _selectedIds.contains(item.id);
                      final card = _NotificationCard(
                        item: item,
                        isSelectionMode: _isSelectionMode,
                        isSelected: isSelected,
                        onTap: () {
                          if (_isSelectionMode) {
                            _toggleSelection(item.id);
                          } else {
                            _openDetails(item);
                          }
                        },
                        onLongPress: () {
                          if (_isSelectionMode) {
                            _toggleSelection(item.id);
                          } else {
                            _enterSelection(item.id);
                          }
                        },
                      );

                      if (_isSelectionMode) return card;

                      return _SwipeableNotificationTile(
                        itemId: item.id,
                        onDismissed: () => ref
                            .read(notificationsProvider.notifier)
                            .remove(item.id),
                        child: card,
                      );
                    },
                  ),
                ),
              ),
        ),
      ),
    );
  }
}

class _SwipeableNotificationTile extends StatefulWidget {
  const _SwipeableNotificationTile({
    required this.itemId,
    required this.onDismissed,
    required this.child,
  });

  final String itemId;
  final VoidCallback onDismissed;
  final Widget child;

  @override
  State<_SwipeableNotificationTile> createState() =>
      _SwipeableNotificationTileState();
}

class _SwipeableNotificationTileState
    extends State<_SwipeableNotificationTile> {
  static const double _threshold = 0.35;
  bool _readyToDelete = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = _readyToDelete
        ? const Color(0xFFB91C1C).withValues(alpha: 0.96)
        : const Color(0xFFDC2626).withValues(alpha: 0.72);

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 22),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: SizedBox(
              width: 52,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _readyToDelete
                        ? Icons.delete_forever_rounded
                        : Icons.delete_outline_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(height: 2),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 150),
                    child: Text(
                      _readyToDelete ? 'Release' : 'Delete',
                      key: ValueKey(_readyToDelete),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Dismissible(
          key: ValueKey(widget.itemId),
          direction: DismissDirection.endToStart,
          dismissThresholds: const {
            DismissDirection.endToStart: _threshold,
          },
          movementDuration: const Duration(milliseconds: 220),
          onUpdate: (details) {
            final reached = details.reached;
            if (reached != _readyToDelete) {
              if (reached) HapticFeedback.selectionClick();
              setState(() => _readyToDelete = reached);
            }
          },
          onDismissed: (_) {
            HapticFeedback.lightImpact();
            widget.onDismissed();
          },
          child: widget.child,
        ),
      ],
    );
  }
}

(IconData, Color, Color) _notificationStyle(NotificationType type) {
  return switch (type) {
    NotificationType.offer => (
        Icons.local_offer_rounded,
        const Color(0xFFD97706),
        const Color(0xFFF59E0B),
      ),
    NotificationType.delivery => (
        Icons.local_shipping_rounded,
        const Color(0xFF047857),
        const Color(0xFF10B981),
      ),
    NotificationType.order => (
        Icons.shopping_bag_rounded,
        const Color(0xFF047857),
        const Color(0xFF10B981),
      ),
    NotificationType.account => (
        Icons.verified_user_rounded,
        const Color(0xFFE11D48),
        const Color(0xFFFB7185),
      ),
    NotificationType.security => (
        Icons.gpp_maybe_rounded,
        const Color(0xFFDC2626),
        const Color(0xFFEF4444),
      ),
  };
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.item,
    required this.isSelectionMode,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  final AppNotification item;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, accentColor, _) = _notificationStyle(item.type);
    final isUnread = !item.isRead;
    final radius = BorderRadius.circular(16);

    final backgroundColor = isSelected
        ? Color.alphaBlend(
            AppTheme.primaryPurple.withValues(alpha: 0.10),
            Colors.white,
          )
        : isUnread
            ? Color.alphaBlend(
                AppTheme.primaryPurple.withValues(alpha: 0.04),
                Colors.white,
              )
            : Colors.white;

    final borderColor = isSelected
        ? AppTheme.primaryPurple
        : isUnread
            ? AppTheme.primaryPurple.withValues(alpha: 0.25)
            : AppTheme.borderSubtle;

    return Material(
      color: backgroundColor,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        onLongPress: onLongPress,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.8 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: isSelectionMode
                    ? Container(
                        key: ValueKey('sel-$isSelected'),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryPurple
                              : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.primaryPurple
                                : AppTheme.borderSubtle,
                            width: 1.8,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 22,
                              )
                            : null,
                      )
                    : Container(
                        key: const ValueKey('icon'),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: accentColor, size: 22),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight:
                                  isUnread ? FontWeight.w800 : FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          item.timeAgo,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppTheme.textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textMuted,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              if (isUnread && !isSelectionMode) ...[
                const SizedBox(width: 8),
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryPurple,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationDetailSheet extends StatelessWidget {
  const _NotificationDetailSheet({required this.item});

  final AppNotification item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, primaryAccent, secondaryAccent) =
        _notificationStyle(item.type);
    final details = item.fullDetails ?? item.body;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 44),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(
                color: Color(0x44000000),
                blurRadius: 30,
                offset: Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 54, 22, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: primaryAccent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            item.type.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: primaryAccent,
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.schedule_rounded,
                              size: 13,
                              color: AppTheme.textMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              item.timeAgo,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    item.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: Text(
                      details,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textPrimary,
                        height: 1.55,
                      ),
                    ),
                  ),
                  if (item.infoLabel != null && item.infoValue != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: primaryAccent.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: primaryAccent.withValues(alpha: 0.22),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            item.infoLabel!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppTheme.textMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            item.infoValue!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: primaryAccent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Got it',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Floating icon circle with premium animated two-layer glow
        Positioned(
          top: 0,
          child: SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Layer 1: breathing outer color glow
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: secondaryAccent.withValues(alpha: 0.22),
                    boxShadow: [
                      BoxShadow(
                        color: primaryAccent.withValues(alpha: 0.50),
                        blurRadius: 26,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scale(
                      begin: const Offset(0.96, 0.96),
                      end: const Offset(1.06, 1.06),
                      duration: 1600.ms,
                      curve: Curves.easeInOutSine,
                    ),
                // Layer 2: glossy gradient icon circle
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [secondaryAccent, primaryAccent],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.38),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Subtle top-left glossy highlight
                      Align(
                        alignment: Alignment.topCenter,
                        child: Container(
                          height: 28,
                          decoration: BoxDecoration(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(64),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.28),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Icon(icon, color: Colors.white, size: 28),
                    ],
                  ),
                ).animate().scale(
                      begin: const Offset(0.85, 0.85),
                      end: const Offset(1, 1),
                      duration: 280.ms,
                      curve: Curves.easeOutBack,
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
