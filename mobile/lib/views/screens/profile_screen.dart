import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../services/connectivity_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/item_viewmodel.dart';
import '../widgets/confirm_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final vm = context.read<ItemViewModel>();
    final auth = context.read<AuthViewModel>();
    final pending = vm.pendingCount;

    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: pending > 0
          ? 'You have $pending change${pending == 1 ? '' : 's'} that have not synced yet. '
              'Logging out will remove them from this device.'
          : 'Are you sure you want to log out?',
      confirmText: 'Log out',
    );
    if (!confirmed) return;

    await vm.reset();
    await auth.logout();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final vm = context.watch<ItemViewModel>();
    final online = context.watch<ConnectivityService>().isOnline;
    final textTheme = Theme.of(context).textTheme;
    final lastSync = vm.lastSyncTime;

    Widget sectionTitle(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(text, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        );

    final cardShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.white,
            shape: cardShape,
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary,
                child: Text(
                  (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 24, color: Colors.white),
                ),
              ),
              title: Text(user?.name ?? '',
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              subtitle: Text(user?.email ?? ''),
            ),
          ),
          sectionTitle('Sync & storage'),
          Card(
            color: Colors.white,
            shape: cardShape,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(online ? Icons.wifi : Icons.wifi_off,
                      color: online ? AppColors.fresh : AppColors.expired),
                  title: const Text('Connection'),
                  trailing: Text(online ? 'Online' : 'Offline'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: const Text('Waiting to sync'),
                  trailing: Text('${vm.pendingCount}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('Last synced'),
                  trailing: Text(
                    lastSync == null ? 'Never' : DateFormat('d MMM, h:mm a').format(lastSync),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.sync, color: AppColors.primary),
                  title: const Text('Sync now'),
                  enabled: online && !vm.isSyncing,
                  trailing: vm.isSyncing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: vm.syncNow,
                ),
              ],
            ),
          ),
          sectionTitle('Pantry stats'),
          Card(
            color: Colors.white,
            shape: cardShape,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.inventory_2, color: AppColors.primary),
                  title: const Text('Total items'),
                  trailing: Text('${vm.totalCount}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.schedule, color: AppColors.expiringSoon),
                  title: const Text('Expiring soon'),
                  trailing: Text('${vm.expiringSoonCount}'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.warning_amber_rounded, color: AppColors.expired),
                  title: const Text('Expired'),
                  trailing: Text('${vm.expiredCount}'),
                ),
              ],
            ),
          ),
          sectionTitle('About'),
          Card(
            color: Colors.white,
            shape: cardShape,
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About PantryPal'),
              subtitle: const Text('Version 1.0.0 • Track your food, waste less'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'PantryPal',
                applicationVersion: '1.0.0',
                applicationIcon: const Icon(Icons.kitchen, color: AppColors.primary, size: 40),
                applicationLegalese: 'CI6330 Mobile Application Development coursework',
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.expired,
              side: const BorderSide(color: AppColors.expired),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
            onPressed: () => _logout(context),
          ),
        ],
      ),
    );
  }
}
