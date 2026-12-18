import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_exception.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/pantry_item.dart';
import '../../viewmodels/item_viewmodel.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/expiry_ring.dart';
import 'item_form_screen.dart';

class ItemDetailScreen extends StatelessWidget {
  const ItemDetailScreen({super.key, required this.itemId});

  final String itemId;

  Future<void> _delete(BuildContext context, PantryItem item) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete item?',
      message: 'Remove "${item.name}" from your pantry?',
    );
    if (!confirmed || !context.mounted) return;

    final vm = context.read<ItemViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    await vm.deleteItem(item.id);
    messenger.showSnackBar(SnackBar(content: Text('"${item.name}" deleted')));
  }

  Future<void> _changeQuantity(BuildContext context, PantryItem item, double delta) async {
    final newQuantity = (item.quantity + delta).clamp(0, double.infinity).toDouble();
    try {
      await context.read<ItemViewModel>().updateItem(item.copyWith(quantity: newQuantity));
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = context.watch<ItemViewModel>().getById(itemId);

    if (item == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Item details')),
        body: const Center(child: Text('This item no longer exists.')),
      );
    }

    final statusColor = ExpiryRing.colorFor(item.daysUntilExpiry);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Item details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ItemFormScreen(item: item)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete',
            onPressed: () => _delete(context, item),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 8),
          Center(child: ExpiryRing(daysLeft: item.daysUntilExpiry, size: 140, strokeWidth: 12)),
          const SizedBox(height: 16),
          Text(
            item.name,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            AppDateUtils.expiryLabel(item.expiryDate),
            textAlign: TextAlign.center,
            style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 16),
          ),
          if (item.isPendingSync) ...[
            const SizedBox(height: 8),
            const Center(
              child: Chip(
                avatar: Icon(Icons.cloud_upload_outlined, size: 18),
                label: Text('Waiting to sync'),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Card(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Column(
              children: [
                _InfoRow(icon: AppIcons.forCategory(item.category), label: 'Category', value: item.category),
                const Divider(height: 1),
                _InfoRow(icon: Icons.scale_outlined, label: 'Quantity', value: item.quantityLabel),
                const Divider(height: 1),
                _InfoRow(icon: AppIcons.forLocation(item.location), label: 'Stored in', value: item.location),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.event,
                  label: 'Expiry date',
                  value: AppDateUtils.format(item.expiryDate),
                ),
                if (item.notes.isNotEmpty) ...[
                  const Divider(height: 1),
                  _InfoRow(icon: Icons.notes, label: 'Notes', value: item.notes),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Quick update', style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.remove),
                  label: Text('Use 1 ${item.unit}'),
                  onPressed: item.quantity >= 1 ? () => _changeQuantity(context, item, -1) : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text('Add 1 ${item.unit}'),
                  onPressed: () => _changeQuantity(context, item, 1),
                ),
              ),
            ],
          ),
          if (item.quantity == 0) ...[
            const SizedBox(height: 12),
            Text(
              'You have run out of this item. Delete it or add more.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 16, color: Colors.black87, fontWeight: FontWeight.w500),
      ),
    );
  }
}
