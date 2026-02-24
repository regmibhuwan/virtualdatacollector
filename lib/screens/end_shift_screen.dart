// ─────────────────────────────────────────────────────────────────────────────
// end_shift_screen.dart – Summary + Excel export.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../providers/shift_provider.dart';
import '../services/excel_service.dart';
import '../utils/constants.dart';
import '../widgets/big_button.dart';

class EndShiftScreen extends StatefulWidget {
  const EndShiftScreen({super.key});

  @override
  State<EndShiftScreen> createState() => _EndShiftScreenState();
}

class _EndShiftScreenState extends State<EndShiftScreen> {
  bool _exporting = false;
  String? _exportedPath;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShiftProvider>();
    final entries = provider.entries;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('End Shift',
            style: TextStyle(fontSize: AppFonts.subheading)),
        backgroundColor: AppColors.surface,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Summary header ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius:
                    BorderRadius.circular(AppSizes.borderRadius),
                border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  const Text(
                    'SHIFT SUMMARY',
                    style: TextStyle(
                      color: AppColors.accent,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.shiftId,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Station: ${provider.stationName}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ── Big stats ────────────────────────────────────────────────
            Row(
              children: [
                _StatCard(
                  label: 'TOTAL TRAYS',
                  value: '${provider.totalTrays}',
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                _StatCard(
                  label: 'TOTAL KG',
                  value: provider.totalKg.toStringAsFixed(2),
                  color: AppColors.accent,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Per-customer breakdown ───────────────────────────────────
            _buildBreakdownSection(
              'BY CUSTOMER',
              provider.kgPerCustomer,
              (name) => Customers.colorFor(name),
            ),
            const SizedBox(height: 16),

            // ── Per-product breakdown ────────────────────────────────────
            _buildBreakdownSection(
              'BY PRODUCT',
              provider.kgPerProduct,
              (_) => AppColors.primary,
            ),
            const SizedBox(height: 24),

            // ── Export button ────────────────────────────────────────────
            if (_exporting)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                ),
              )
            else if (_exportedPath != null)
              Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      borderRadius:
                          BorderRadius.circular(AppSizes.borderRadius),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle,
                            color: AppColors.primary, size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Excel file saved! ✅',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _exportedPath!.split('/').last,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  BigButton(
                    label: 'SHARE FILE',
                    icon: Icons.share,
                    color: AppColors.costco,
                    onPressed: () => _shareFile(),
                  ),
                  const SizedBox(height: 12),
                  BigButton(
                    label: 'BACK TO HOME',
                    icon: Icons.home,
                    color: AppColors.card,
                    onPressed: () =>
                        Navigator.popUntil(context, (r) => r.isFirst),
                  ),
                ],
              )
            else
              BigButton(
                label: 'END SHIFT & EXPORT',
                icon: Icons.file_download,
                color: AppColors.danger,
                fontSize: 26,
                height: 110,
                onPressed: entries.isEmpty ? () => _showEmpty() : () => _export(),
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Future<void> _export() async {
    setState(() => _exporting = true);
    final provider = context.read<ShiftProvider>();

    try {
      final path = await ExcelService.generate(
        provider.entries,
        provider.shiftId,
      );
      await provider.endShift();
      setState(() {
        _exporting = false;
        _exportedPath = path;
      });
    } catch (e) {
      setState(() => _exporting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e',
                style: const TextStyle(fontSize: 16)),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  void _shareFile() {
    if (_exportedPath == null) return;
    Share.shareXFiles(
      [XFile(_exportedPath!)],
      subject: 'TrayLog AI – Shift Export',
    );
  }

  void _showEmpty() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No entries to export!',
            style: TextStyle(fontSize: 18)),
        backgroundColor: AppColors.danger,
      ),
    );
  }

  Widget _buildBreakdownSection(
    String title,
    Map<String, double> data,
    Color Function(String) colorFn,
  ) {
    if (data.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 12),
          ...data.entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colorFn(e.key),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        e.key,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      '${e.value.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ── Small stat card ──────────────────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppSizes.borderRadius),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 40,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
