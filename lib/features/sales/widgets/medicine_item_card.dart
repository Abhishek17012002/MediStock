import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/color_constants.dart';
import '../../medicines/models/medicine_model.dart';
import '../../../core/utils/currency_utils.dart';

class MedicineItemCard extends StatefulWidget {
  final Medicine medicine;
  final VoidCallback onAdd;

  const MedicineItemCard({
    super.key,
    required this.medicine,
    required this.onAdd,
  });

  @override
  State<MedicineItemCard> createState() => _MedicineItemCardState();
}

class _MedicineItemCardState extends State<MedicineItemCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (widget.medicine.isOutOfStock) return;
    _controller.forward().then((_) => _controller.reverse());
    widget.onAdd();
  }

  Color _getExpiryColor(DateTime expiry) {
    final now = DateTime.now();
    final difference = expiry.difference(now).inDays;
    if (difference <= 30) return AppColors.expiryExpired;
    if (difference <= 90) return AppColors.expirySoon;
    return AppColors.expiryValid;
  }

  @override
  Widget build(BuildContext context) {
    // Generate dummy batch and expiry for display if not present in model
    // In a real app, these would come from the specific batch selected or the model
    final dummyBatch = 'B24${widget.medicine.medicineId}K';
    final dummyExpiry = DateTime.now().add(Duration(days: (widget.medicine.medicineId * 30) % 365 + 10));
    
    final expiryColor = _getExpiryColor(dummyExpiry);
    final stock = widget.medicine.stock ?? 0;
    final isOutOfStock = widget.medicine.isOutOfStock;
    final isLowStock = widget.medicine.isLowStock;

    return GestureDetector(
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Category Icon / Image placeholder
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    _getCategoryIcon(widget.medicine.categoryName),
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Medicine Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.medicine.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            'Batch: $dummyBatch',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(width: 12),
                          _buildStatusBadge(
                            'Exp: ${DateFormat('MM/yy').format(dummyExpiry)}',
                            expiryColor,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            CurrencyUtils.format(widget.medicine.sellingPrice),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondary,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                isOutOfStock ? Icons.error_outline : Icons.inventory_2_outlined,
                                size: 14,
                                color: isOutOfStock 
                                    ? AppColors.stockCritical 
                                    : (isLowStock ? AppColors.stockLow : AppColors.textSecondary),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Stock: $stock',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isOutOfStock 
                                      ? AppColors.stockCritical 
                                      : (isLowStock ? AppColors.stockLow : AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Add Button
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isOutOfStock ? AppColors.surfaceVariant : AppColors.secondary,
                    shape: BoxShape.circle,
                    boxShadow: isOutOfStock ? null : [
                      BoxShadow(
                        color: AppColors.secondary.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.add,
                    color: isOutOfStock ? AppColors.textHint : Colors.white,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String? category) {
    final cat = category?.toLowerCase() ?? '';
    if (cat.contains('tablet')) return Icons.medication_rounded;
    if (cat.contains('syrup')) return Icons.water_drop_rounded;
    if (cat.contains('injection')) return Icons.vaccines_rounded;
    if (cat.contains('cream') || cat.contains('ointment')) return Icons.clean_hands_rounded;
    return Icons.medication_liquid_rounded;
  }
}
