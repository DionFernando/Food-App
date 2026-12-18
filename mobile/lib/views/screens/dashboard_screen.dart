import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/pantry_item.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/item_viewmodel.dart';
import '../widgets/empty_state.dart';
import '../widgets/offline_banner.dart';
import '../widgets/pantry_item_card.dart';
import '../widgets/stat_card.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onOpenPantry});

  final void Function(ExpiryStatus? status) onOpenPantry;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final name = context.watch<AuthViewModel>().user?.name ?? '';
    final firstName = name.split(' ').first;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PantryPal'),
        actions: [
          vm.isSyncing
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.sync),
                  tooltip: 'Sync now',
                  onPressed: vm.syncNow,
                ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dashboard_add',
        icon: const Icon(Icons.add),
        label: const Text('Add item'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ItemFormScreen()),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: vm.syncNow,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            const OfflineBanner(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $firstName 👋',
                    style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text("Here's what's in your kitchen today.",
                      style: TextStyle(color: Colors.grey[700])),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      StatCard(
                        label: 'Total items',
                        value: vm.totalCount,
                        icon: Icons.inventory_2,
                        color: AppColors.primary,
                        onTap: () => onOpenPantry(null),
                      ),
                      StatCard(
                        label: 'Fresh',
                        value: vm.freshCount,
                        icon: Icons.check_circle_outline,
                        color: AppColors.fresh,
                        onTap: () => onOpenPantry(ExpiryStatus.fresh),
                      ),
                      StatCard(
                        label: 'Expiring soon',
                        value: vm.expiringSoonCount,
                        icon: Icons.schedule,
                        color: AppColors.expiringSoon,
                        onTap: () => onOpenPantry(ExpiryStatus.expiringSoon),
                      ),
                      StatCard(
                        label: 'Expired',
                        value: vm.expiredCount,
                        icon: Icons.warning_amber_rounded,
                        color: AppColors.expired,
                        onTap: () => onOpenPantry(ExpiryStatus.expired),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Use these first',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                ],
              ),
            ),
            if (vm.isLoading && vm.items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (vm.items.isEmpty)
              EmptyState(
                icon: Icons.kitchen_outlined,
                title: 'Your pantry is empty',
                message: 'Add the food you have at home and PantryPal will remind you before it expires.',
                actionLabel: 'Add your first item',
                onAction: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ItemFormScreen()),
                ),
              )
            else if (vm.useFirst.isEmpty)
              const EmptyState(
                icon: Icons.celebration_outlined,
                title: 'Nothing expiring soon',
                message: 'Everything in your pantry is fresh.',
              )
            else
              ...vm.useFirst.map(
                (item) => PantryItemCard(
                  item: item,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ItemDetailScreen(itemId: item.id)),
                  ),
                ),
              ),
            if (vm.items.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text('By category',
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ),
              ..._categoryRows(vm),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _categoryRows(ItemViewModel vm) {
    final entries = vm.categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = vm.totalCount == 0 ? 1 : vm.totalCount;

    return entries
        .map(
          (e) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                Icon(AppIcons.forCategory(e.key), size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                SizedBox(width: 110, child: Text(e.key, overflow: TextOverflow.ellipsis)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: e.value / total,
                      minHeight: 8,
                      color: AppColors.primary,
                      backgroundColor: AppColors.primary.withAlpha(30),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(width: 24, child: Text('${e.value}', textAlign: TextAlign.end)),
              ],
            ),
          ),
        )
        .toList();
  }
}
