import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../services/notification_service.dart';
import '../../widgets/state_views.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    NotificationService.instance.addListener(_onDataChanged);
  }

  @override
  void dispose() {
    NotificationService.instance.removeListener(_onDataChanged);
    super.dispose();
  }

  void _onDataChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final service = NotificationService.instance;
    if (service.isLoading) return const LoadingState();

    return Scaffold(
      appBar: AppBar(title: const Text('Notifikasi'), backgroundColor: const Color.fromARGB(255, 55, 33, 107), foregroundColor: Colors.white),
      body: service.notifications.isEmpty
          ? const EmptyState(icon: Icons.notifications_none, message: 'Belum ada notifikasi')
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: service.notifications.length,
              separatorBuilder: (_, _) => const Divider(height: 1, color: AppColors.border),
              itemBuilder: (_, i) {
                final n = service.notifications[i];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _typeColor(n.type).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(_typeIcon(n.type), color: _typeColor(n.type), size: 22),
                  ),
                  title: Text(n.title, style: TextStyle(fontSize: 14, fontWeight: n.isRead ? FontWeight.w400 : FontWeight.w600)),
                  subtitle: Text(n.message, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary), maxLines: 2, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    service.markAsRead(n.id);
                    if (n.targetRoute != null) context.push(n.targetRoute!);
                  },
                );
              },
            ),
    );
  }

  Color _typeColor(String type) {
    switch (type) {
      case 'transaction': return AppColors.success;
      case 'job': return AppColors.primary;
      default: return AppColors.secondary;
    }
  }

  IconData _typeIcon(String type) {
    switch (type) {
      case 'transaction': return Icons.attach_money;
      case 'job': return Icons.work_outline;
      default: return Icons.info_outline;
    }
  }
}
