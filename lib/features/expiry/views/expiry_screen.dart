
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/color_constants.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/expiry_model.dart';
import '../../../data/mock/mock_data.dart';

final expiryProvider = StateProvider<List<ExpiryTracking>>((ref) => MockData.expiryAlerts);

class ExpiryScreen extends ConsumerStatefulWidget {
  const ExpiryScreen({super.key});
  @override
  ConsumerState<ExpiryScreen> createState() => _ExpiryScreenState();
}

class _ExpiryScreenState extends ConsumerState<ExpiryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtl;

  @override
  void initState() { super.initState(); _tabCtl = TabController(length: 3, vsync: this); }
  @override
  void dispose() { _tabCtl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final expiry = ref.watch(expiryProvider);
    final expired = expiry.where((e) => e.isExpired).toList();
    final critical = expiry.where((e) => !e.isExpired && e.isCritical).toList();
    final warning = expiry.where((e) => !e.isExpired && !e.isCritical && e.isWarning).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expiry Tracking'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
        bottom: TabBar(
          controller: _tabCtl,
          tabs: [
            Tab(text: 'Expired (${expired.length})'),
            Tab(text: '< 30 Days (${critical.length})'),
            Tab(text: '< 90 Days (${warning.length})'),
          ],
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
        ),
      ),
      body: TabBarView(
        controller: _tabCtl,
        children: [
          _buildList(expired, AppColors.error),
          _buildList(critical, AppColors.warning),
          _buildList(warning, AppColors.info),
        ],
      ),
    );
  }

  Widget _buildList(List items, Color color) {
    if (items.isEmpty) return const EmptyStateWidget(icon: Icons.check_circle_outline, title: 'No items here', message: 'All clear!');
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final e = items[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(e.isExpired ? Icons.dangerous_rounded : Icons.schedule_rounded, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.medicineName ?? '', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(height: 2),
                Text('Batch: ${e.batchNo} • Qty: ${e.quantity}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(AppDateUtils.formatDisplay(e.expiryDate), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
                const SizedBox(height: 2),
                Text(e.isExpired ? '${-e.daysUntilExpiry}d ago' : '${e.daysUntilExpiry}d left', style: TextStyle(fontSize: 11, color: color)),
              ]),
            ],
          ),
        );
      },
    );
  }
}
