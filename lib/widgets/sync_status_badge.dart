import 'package:flutter/material.dart';
import '../models/visit.dart';
import '../theme/app_theme.dart';

class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({super.key, required this.status});
  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == SyncStatus.synced) {
      return Semantics(
        label: 'Synced',
        child: const Icon(Icons.verified_user_outlined, size: 19, color: AppTheme.green),
      );
    }
    if (status == SyncStatus.pending || status == SyncStatus.syncing) {
      return Text(
        status == SyncStatus.pending ? 'Pending' : 'Syncing',
        style: TextStyle(
          color: status == SyncStatus.pending ? AppTheme.amber : AppTheme.blue,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppTheme.red.withValues(alpha: .10), borderRadius: BorderRadius.circular(30)),
      child: const Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.error_outline, size: 14, color: AppTheme.red),
        SizedBox(width: 5),
        Text('Failed', style: TextStyle(color: AppTheme.red, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}
