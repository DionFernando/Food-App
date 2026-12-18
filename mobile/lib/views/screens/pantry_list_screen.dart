import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/pantry_item.dart';
import '../../viewmodels/item_viewmodel.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/offline_banner.dart';
import '../widgets/pantry_item_card.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

class PantryListScreen extends StatefulWidget {
  const PantryListScreen({super.key});

  @override
  State<PantryListScreen> createState() => _PantryListScreenState();
}

class _PantryListScreenState extends State<PantryListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddForm() => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ItemFormScreen()),
      );

  void _clearAll(ItemViewModel vm) {
    _searchController.clear();
    vm.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final items = vm.filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Pantry'),
        actions: [
          if (vm.hasFilters)
            IconButton(
              icon: const Icon(Icons.filter_alt_off),
              tooltip: 'Clear filters',
              onPressed: () => _clearAll(vm),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'pantry_add',
        tooltip: 'Add item',
        onPressed: _openAddForm,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: vm.setSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name or category',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          vm.setSearch('');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                for (final location in AppConstants.locations)
                  _chip(
                    label: location,
                    icon: AppIcons.forLocation(location),
                    selected: vm.locationFilter == location,
                    onSelected: (on) => vm.setLocationFilter(on ? location : null),
                  ),
                const SizedBox(width: 8),
                _chip(
                  label: 'Expiring soon',
                  icon: Icons.schedule,
                  color: AppColors.expiringSoon,
                  selected: vm.statusFilter == ExpiryStatus.expiringSoon,
                  onSelected: (on) => vm.setStatusFilter(on ? ExpiryStatus.expiringSoon : null),
                ),
                _chip(
                  label: 'Expired',
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.expired,
                  selected: vm.statusFilter == ExpiryStatus.expired,
                  onSelected: (on) => vm.setStatusFilter(on ? ExpiryStatus.expired : null),
                ),
                _chip(
                  label: 'Fresh',
                  icon: Icons.check_circle_outline,
                  color: AppColors.fresh,
                  selected: vm.statusFilter == ExpiryStatus.fresh,
                  onSelected: (on) => vm.setStatusFilter(on ? ExpiryStatus.fresh : null),
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: vm.syncNow,
              child: items.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 40),
                        vm.items.isEmpty
                            ? EmptyState(
                                icon: Icons.kitchen_outlined,
                                title: 'No items yet',
                                message: 'Tap + to add the first item to your pantry.',
                                actionLabel: 'Add item',
                                onAction: _openAddForm,
                              )
                            : EmptyState(
                                icon: Icons.search_off,
                                title: 'No matching items',
                                message: 'Try a different search or clear the filters.',
                                actionLabel: 'Clear filters',
                                onAction: () => _clearAll(vm),
                              ),
                      ],
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(top: 4, bottom: 88),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Dismissible(
                          key: ValueKey(item.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            padding: const EdgeInsets.only(right: 24),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              color: AppColors.expired,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (_) => showConfirmDialog(
                            context,
                            title: 'Delete item?',
                            message: 'Remove "${item.name}" from your pantry?',
                          ),
                          onDismissed: (_) {
                            vm.deleteItem(item.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('"${item.name}" deleted')),
                            );
                          },
                          child: PantryItemCard(
                            item: item,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ItemDetailScreen(itemId: item.id),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required IconData icon,
    required bool selected,
    required ValueChanged<bool> onSelected,
    Color color = AppColors.primary,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: FilterChip(
        avatar: selected ? null : Icon(icon, size: 18, color: color),
        label: Text(label),
        selected: selected,
        selectedColor: color.withAlpha(45),
        onSelected: onSelected,
      ),
    );
  }
}
