import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/visit.dart';
import '../providers/visit_provider.dart';
import '../theme/app_theme.dart';
import 'sync_status_badge.dart';

class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit, required this.provider});
  final Visit visit;
  final VisitProvider provider;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(child: Text(visit.shopName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.slate))),
              const SizedBox(width: 8),
              SyncStatusBadge(status: visit.syncStatus),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Container(width: 7, height: 7, decoration: const BoxDecoration(color: AppTheme.blue, shape: BoxShape.circle)),
              const SizedBox(width: 7),
              Text(visit.outcome.label, style: const TextStyle(color: AppTheme.muted, fontSize: 13)),
              const Spacer(),
              Text(DateFormat('hh:mm a').format(visit.createdAt), style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
            ]),
            if ((visit.note ?? '').isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(visit.note!, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.slate, height: 1.4)),
            ],
            if (visit.syncStatus == SyncStatus.failed) ...[
              const SizedBox(height: 12),
              Align(alignment: Alignment.centerRight, child: TextButton.icon(
                onPressed: () => provider.retry(visit),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Retry sync'),
              )),
            ],
          ]),
        ),
      );
}
