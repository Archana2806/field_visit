import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/visit_provider.dart';
import '../../services/connectivity_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/visit_card.dart';
import '../log_visit/log_visit_screen.dart';

class VisitsScreen extends StatelessWidget {
  const VisitsScreen({super.key});

  @override
  Widget build(BuildContext context) => Consumer<VisitProvider>(builder: (context, provider, _) {
        final hour = DateTime.now().hour;
        final greeting = hour < 12 ? 'Morning Mate!' : hour < 17 ? 'Its noon aye!' : 'Good evening';
        return Scaffold(
          body: SafeArea(child: RefreshIndicator(
            onRefresh: provider.refresh,
            child: CustomScrollView(slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                sliver: SliverList(delegate: SliverChildListDelegate([
                  Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    Expanded(
                      child: Text(
                        greeting,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w700, color: AppTheme.slate, letterSpacing: -.7),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _NetworkIndicator(quality: provider.networkQuality),
                  ]),
                  const SizedBox(height: 5),
                  Text(DateFormat('EEEE, d MMMM').format(DateTime.now()), style: const TextStyle(color: AppTheme.muted, fontSize: 14)),
                  const SizedBox(height: 26),
                  // _ActivitySummary(total: provider.visits.length, synced: provider.syncedCount, pending: provider.pendingCount, failed: provider.failedCount),
                  // const SizedBox(height: 28),
                  Row(children: [
                    const Expanded(child: Text("TODAY'S ACTIVITY", style: TextStyle(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w700, color: AppTheme.muted))),
                    const SizedBox(height: 20),
                    if (provider.failedCount > 0 || provider.pendingCount > 0)
                    TextButton(onPressed: provider.syncAll, child: const Text('Sync all')),
                  ]),
                  Text('${provider.visits.length} ${provider.visits.length == 1 ? 'record' : 'records'}', style: const TextStyle(color: AppTheme.muted, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 14),
                  if (provider.isLoading)
                    const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
                  else if (provider.error != null)
                    const _MessageCard(icon: Icons.error_outline, title: 'Could not load visits', body: 'Your data is safe. Pull down to refresh.')
                  else if (provider.visits.isEmpty)
                    const _MessageCard(icon: Icons.storefront_outlined, title: 'Hit the road!', body: 'Log your first shop visit to keep your field notes in one place.')
                  else
                    ...provider.visits.map((visit) => Padding(padding: const EdgeInsets.only(bottom: 12), child: VisitCard(visit: visit, provider: provider))),
                  const SizedBox(height: 100),
                ])),
              ),
            ]),
          )),
          bottomNavigationBar: SafeArea(child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            child: SizedBox(height: 54, child: FilledButton.icon(
              onPressed: () async {
                final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => const LogVisitScreen()));
                if (saved == true && context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Visit saved.')));
              },
              icon: const Icon(Icons.add),
              label: const Text('Log a new visit', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              style: FilledButton.styleFrom(backgroundColor: AppTheme.slate, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
            )),
          )),
        );
      });
}

class _NetworkIndicator extends StatelessWidget {
  const _NetworkIndicator({required this.quality});
  final NetworkQuality quality;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (quality) {
      NetworkQuality.strong => ('Strong connection', Icons.wifi, AppTheme.green),
      NetworkQuality.weak => ('Weak connection', Icons.signal_cellular_alt, AppTheme.amber),
      NetworkQuality.offline => ('Offline', Icons.wifi_off, AppTheme.muted),
    };
    return Semantics(
      label: label,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 7),
        Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

// class _ActivitySummary extends StatelessWidget {
//   const _ActivitySummary({required this.total, required this.synced, required this.pending, required this.failed});
//   final int total, synced, pending, failed;
//   @override
//   Widget build(BuildContext context) => Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(color: AppTheme.slate, borderRadius: BorderRadius.circular(19)),
//         child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
//           Text('$total ${total == 1 ? 'visit' : 'visits'}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
//           const SizedBox(height: 16),
//           Row(children: [
//             _Metric(label: 'Synced', count: synced, color: const Color(0xFF91D2B0)),
//             _Metric(label: 'Pending', count: pending, color: const Color(0xFFFFD477)),
//             _Metric(label: 'Failed', count: failed, color: const Color(0xFFFFA6A6)),
//           ]),
//         ]),
//       );
// }

// class _Metric extends StatelessWidget {
//   const _Metric({required this.label, required this.count, required this.color});
//   final String label; final int count; final Color color;
//   @override
//   Widget build(BuildContext context) => Expanded(child: Row(children: [
//         Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
//         const SizedBox(width: 7),
//         Flexible(child: Text('$count $label', overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 12))),
//       ]));
// }

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.icon, required this.title, required this.body});
  final IconData icon; final String title, body;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: Column(children: [Icon(icon, color: AppTheme.blue, size: 29), const SizedBox(height: 12), Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.slate)), const SizedBox(height: 6), Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: AppTheme.muted, height: 1.4))]));
}
