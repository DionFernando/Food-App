import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/pantry_item.dart';
import 'expiry_ring.dart';

class PantryItemCard extends StatelessWidget {
  const PantryItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
  });

  final PantryItem item;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final statusColor = ExpiryRing.colorFor(item.daysUntilExpiry);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: margin,
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ExpiryRing(daysLeft: item.daysUntilExpiry, size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(AppIcons.forCategory(item.category), size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            '${item.category} • ${item.quantityLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(color: Colors.grey[700]),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppDateUtils.expiryLabel(item.expiryDate),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Tooltip(
                    message: item.location,
                    child: Icon(AppIcons.forLocation(item.location), color: AppColors.primary),
                  ),
                  if (item.isPendingSync)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Tooltip(
                        message: 'Waiting to sync',
                        child: Icon(Icons.cloud_upload_outlined, size: 18, color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
