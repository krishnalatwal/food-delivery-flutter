import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A notification shown on the Notifications screen (opened from the
/// bell on Home). Mock data for now — a real backend would push these.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final IconData icon;
  final bool isRead;

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    title: title,
    body: body,
    time: time,
    icon: icon,
    isRead: isRead ?? this.isRead,
  );
}

class NotificationsNotifier extends StateNotifier<List<AppNotification>> {
  NotificationsNotifier()
    : super(const [
        AppNotification(
          id: 'n1',
          title: 'Your order is on its way',
          body: 'Your Biryani Blues order left the restaurant and will reach you in about 15 minutes.',
          time: '10 min ago',
          icon: Icons.delivery_dining,
        ),
        AppNotification(
          id: 'n2',
          title: '50% off with CRAVE50',
          body: 'Use CRAVE50 at checkout for 50% off, up to ₹120. Today only.',
          time: '1 hr ago',
          icon: Icons.local_offer_outlined,
        ),
        AppNotification(
          id: 'n3',
          title: 'New near you: Momo House',
          body: 'Steamed momos, chicken momos and chilli garlic momos — now delivering to Koramangala.',
          time: 'Yesterday',
          icon: Icons.restaurant_outlined,
        ),
        AppNotification(
          id: 'n4',
          title: 'Your order was delivered',
          body: 'Your Slice House order was delivered. How was it? Leave a review from the restaurant page.',
          time: 'Yesterday',
          icon: Icons.check_circle_outline,
          isRead: true,
        ),
      ]);

  int get unreadCount => state.where((n) => !n.isRead).length;

  void markRead(String id) {
    state = [
      for (final n in state)
        if (n.id == id) n.copyWith(isRead: true) else n,
    ];
  }

  void markAllRead() {
    state = [for (final n in state) n.copyWith(isRead: true)];
  }
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotification>>(
      (ref) => NotificationsNotifier(),
    );

/// Notifications: tapping the bell on Home opens this.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (notifier.unreadCount > 0)
            TextButton(
              onPressed: notifier.markAllRead,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? const Center(
              child: Text('No notifications yet.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: notifications.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final n = notifications[i];
                return Card(
                  color: n.isRead
                      ? null
                      : Theme.of(
                          context,
                        ).colorScheme.primaryContainer.withValues(alpha: 0.35),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primaryContainer,
                      child: Icon(n.icon),
                    ),
                    title: Text(
                      n.title,
                      style: TextStyle(
                        fontWeight: n.isRead
                            ? FontWeight.w500
                            : FontWeight.w800,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n.body),
                        const SizedBox(height: 4),
                        Text(
                          n.time,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    trailing: n.isRead
                        ? null
                        : const Icon(
                            Icons.circle,
                            size: 10,
                            color: Colors.blue,
                          ),
                    onTap: () => notifier.markRead(n.id),
                  ),
                );
              },
            ),
    );
  }
}
