import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/color_constants.dart';
import '../models/sale_model.dart';
import '../services/invoice_pdf_generator.dart';
import '../../../core/utils/currency_utils.dart';

class SuccessInvoiceModal extends StatefulWidget {
  final Sale sale;

  const SuccessInvoiceModal({super.key, required this.sale});

  @override
  State<SuccessInvoiceModal> createState() => _SuccessInvoiceModalState();
}

class _SuccessInvoiceModalState extends State<SuccessInvoiceModal> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnimation = CurvedAnimation(parent: _animController, curve: Curves.elasticOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _shareOnWhatsApp(BuildContext context) async {
    final phone = widget.sale.customerPhone ?? '';
    final message = Uri.encodeComponent("Thank you for purchasing from MediStock Pharmacy.\nYour invoice is attached.\nFor any support contact us anytime.");
    
    final whatsappUrl = "whatsapp://send?text=$message${phone.isNotEmpty ? '&phone=$phone' : ''}";
    
    if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
      await launchUrl(Uri.parse(whatsappUrl), mode: LaunchMode.externalApplication);
    } else {
      _sharePdf(context);
    }
  }

  Future<void> _sharePdf(BuildContext context) async {
    final pdfBytes = await InvoicePdfGenerator.generate(widget.sale);
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/Invoice_MS_${widget.sale.saleId}.pdf');
    await file.writeAsBytes(pdfBytes);
    
    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Invoice from MediStock Pharmacy',
    );
  }

  Future<void> _printInvoice() async {
    final pdfBytes = await InvoicePdfGenerator.generate(widget.sale);
    await Printing.layoutPdf(onLayout: (format) async => pdfBytes);
  }

  void _newSale() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: AppColors.successLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 64),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Bill Generated!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                'Invoice #MS-${widget.sale.saleId}',
                style: const TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.divider),
                ),
                child: Column(
                  children: [
                    _buildInfoRow('Customer', widget.sale.customerName ?? 'Walk-in Customer'),
                    const SizedBox(height: 8),
                    _buildInfoRow('Phone', widget.sale.customerPhone ?? 'N/A'),
                    const SizedBox(height: 8),
                    _buildInfoRow('Date & Time', DateFormat('dd MMM yyyy, hh:mm a').format(widget.sale.saleDate)),
                    const SizedBox(height: 8),
                    _buildInfoRow('Payment', widget.sale.paymentMethod.toValue()),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        Text(
                          CurrencyUtils.format(widget.sale.totalAmount),
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.secondary),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary, fontSize: 13)),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        _buildActionButton(
          onPressed: () => _shareOnWhatsApp(context),
          icon: Icons.chat_rounded,
          label: 'Share via WhatsApp',
          color: const Color(0xFF25D366),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                onPressed: () => _sharePdf(context),
                icon: Icons.download_rounded,
                label: 'Download PDF',
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                onPressed: _printInvoice,
                icon: Icons.print_rounded,
                label: 'Print Bill',
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionButton(
                onPressed: () => _sharePdf(context),
                icon: Icons.ios_share_rounded,
                label: 'Send to Customer',
                color: AppColors.secondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                onPressed: _newSale,
                icon: Icons.refresh_rounded,
                label: 'New Sale',
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    );
  }
}
