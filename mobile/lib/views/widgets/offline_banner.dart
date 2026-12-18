import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/connectivity_service.dart';
import '../../viewmodels/item_viewmodel.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final online = context.watch<ConnectivityService>().isOnline;
    final vm = context.watch<ItemViewModel>();
    final pending = vm.pendingCount;

    if (online && pending == 0) return const SizedBox.shrink();

    final String text;
    final Color color;
    final IconData icon;
    if (!online) {
      text = pending > 0
          ? "You're offline. $pending change${pending == 1 ? '' : 's'} saved on this device."
          : "You're offline. You can still view and edit your pantry.";
      color = const Color(0xFF6D4C41);
      icon = Icons.wifi_off;
    } else {
      text = '$pending change${pending == 1 ? '' : 's'} waiting to sync';
      color = const Color(0xFFF57C00);
      icon = Icons.cloud_upload_outlined;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withAlpha(90)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 13))),
          if (online && pending > 0)
            vm.isSyncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : TextButton(onPressed: vm.syncNow, child: const Text('Sync now')),
        ],
      ),
    );
  }
}
