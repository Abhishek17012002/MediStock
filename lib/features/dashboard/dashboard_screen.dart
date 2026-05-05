import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/constants/color_constants.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/common_widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final dashboardAsync = ref.watch(dashboardProvider);
    final medicines = ref.watch(medicinesProvider);
    final lowStock = medicines.where((m) => (m.stock ?? 0) <= 20).toList();
    final expiry = ref.watch(expiryProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(dashboardProvider),
          child: CustomScrollView(
            slivers: [
              // ─── App Bar ───
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good ${_getGreeting()},',
                              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              authState.user?.name ?? 'User',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.push('/notifications'),
                        icon: Badge(
                          smallSize: 8,
                          backgroundColor: AppColors.error,
                          child: const Icon(Icons.notifications_outlined, size: 26),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Revenue Card ───
              SliverToBoxAdapter(
                child: dashboardAsync.when(
                  data: (summary) => _buildRevenueCard(summary),
                  loading: () => _buildLoadingCard(),
                  error: (e, s) => _buildRevenueCard(null),
                ),
              ),

              // ─── Quick Stats Grid ───
              SliverToBoxAdapter(
                child: dashboardAsync.when(
                  data: (summary) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.15,
                      children: [
                        StatCard(
                          title: 'Total Medicines',
                          value: '${summary.totalMedicines}',
                          icon: Icons.medication_rounded,
                          color: AppColors.primary,
                          onTap: () => context.go('/medicines'),
                        ),
                        StatCard(
                          title: 'Today\'s Orders',
                          value: '${summary.todayTransactions}',
                          icon: Icons.receipt_long_rounded,
                          color: AppColors.secondary,
                          onTap: () => context.go('/sales'),
                        ),
                        StatCard(
                          title: 'Low Stock',
                          value: '${summary.lowStockCount}',
                          icon: Icons.warning_amber_rounded,
                          color: AppColors.warning,
                          subtitle: 'Items need restock',
                          onTap: () => context.go('/inventory'),
                        ),
                        StatCard(
                          title: 'Expiring Soon',
                          value: '${summary.expiringCount}',
                          icon: Icons.schedule_rounded,
                          color: AppColors.error,
                          subtitle: 'Within 90 days',
                          onTap: () => context.push('/expiry'),
                        ),
                      ],
                    ),
                  ),
                  loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
                  error: (e, s) => const SizedBox(),
                ),
              ),

              // ─── Quick Actions ───
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _quickAction(context, 'New Sale', Icons.add_shopping_cart_rounded, AppColors.secondary, () => context.push('/sales/new'))),
                          const SizedBox(width: 12),
                          Expanded(child: _quickAction(context, 'Add Purchase', Icons.local_shipping_rounded, AppColors.primary, () => context.push('/purchases/new'))),
                          const SizedBox(width: 12),
                          Expanded(child: _quickAction(context, 'Add Medicine', Icons.add_circle_outline_rounded, AppColors.accent, () => context.push('/medicines/add'))),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // ─── Sales Chart ───
              SliverToBoxAdapter(
                child: dashboardAsync.when(
                  data: (summary) => _buildSalesChart(summary),
                  loading: () => const SizedBox(),
                  error: (e, s) => const SizedBox(),
                ),
              ),

              // ─── Low Stock Alerts ───
              if (lowStock.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: '⚠️ Low Stock Alerts',
                    actionText: 'View All',
                    onAction: () => context.go('/inventory'),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: lowStock.length > 5 ? 5 : lowStock.length,
                      itemBuilder: (context, i) {
                        final m = lowStock[i];
                        return Container(
                          width: 160,
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: m.isCriticalStock ? AppColors.errorLight : AppColors.warningLight,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: (m.isCriticalStock ? AppColors.error : AppColors.warning).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(m.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const Spacer(),
                              Row(
                                children: [
                                  Icon(
                                    m.isCriticalStock ? Icons.error_rounded : Icons.warning_rounded,
                                    size: 14,
                                    color: m.isCriticalStock ? AppColors.error : AppColors.warning,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${m.stock} left',
                                    style: TextStyle(
                                      fontSize: 12, fontWeight: FontWeight.w700,
                                      color: m.isCriticalStock ? AppColors.error : AppColors.warning,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],

              // ─── Expiry Alerts ───
              if (expiry.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: '🕐 Expiring Soon',
                    actionText: 'View All',
                    onAction: () => context.push('/expiry'),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) {
                      final e = expiry[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: (e.isExpired ? AppColors.error : e.isCritical ? AppColors.warning : AppColors.info).withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  e.isExpired ? Icons.dangerous_rounded : Icons.schedule_rounded,
                                  color: e.isExpired ? AppColors.error : e.isCritical ? AppColors.warning : AppColors.info,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e.medicineName ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text('Batch: ${e.batchNo} • Qty: ${e.quantity}', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                                  ],
                                ),
                              ),
                              StatusChip(
                                label: AppDateUtils.expiryStatusText(e.expiryDate),
                                color: e.isExpired ? AppColors.error : e.isCritical ? AppColors.warning : AppColors.info,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: expiry.length > 3 ? 3 : expiry.length,
                  ),
                ),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  Widget _buildRevenueCard(dynamic summary) {
    final todaySales = summary?.todaySales ?? 0.0;
    final monthSales = summary?.monthSales ?? 0.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.dashboardGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 6)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text("Today's Revenue", style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 14)),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                  child: Text('Live', style: TextStyle(color: Colors.white.withValues(alpha: 0.95), fontSize: 11, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(CurrencyUtils.format(todaySales.toDouble()), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -1)),
            ),
            const SizedBox(height: 12),
            Container(height: 0.5, color: Colors.white.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            Row(
              children: [
                _revenueDetail('This Month', CurrencyUtils.format(monthSales.toDouble())),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _revenueDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 12)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildLoadingCard() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: SizedBox(height: 160, child: Center(child: CircularProgressIndicator(color: Colors.white))),
    );
  }

  Widget _quickAction(BuildContext context, String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color), textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesChart(dynamic summary) {
    final weeklySales = summary.weeklySales as List;
    if (weeklySales.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sales Trend (7 Days)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: weeklySales.map((e) => e.amount).reduce((a, b) => a > b ? a : b) * 1.2,
                  barTouchData: BarTouchData(
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          CurrencyUtils.formatWhole(rod.toY),
                          const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < weeklySales.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                AppDateUtils.dayNumber(weeklySales[idx].date),
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  barGroups: List.generate(weeklySales.length, (i) {
                    return BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: weeklySales[i].amount,
                        color: AppColors.primary,
                        width: 24,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: weeklySales.map((e) => e.amount).reduce((a, b) => a > b ? a : b) * 1.2,
                          color: AppColors.primarySurface.withValues(alpha: 0.4),
                        ),
                      ),
                    ]);
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
