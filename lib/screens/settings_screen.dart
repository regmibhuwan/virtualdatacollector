// ─────────────────────────────────────────────────────────────────────────────
// settings_screen.dart – User preferences.
// ─────────────────────────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _stationCtrl;
  late TextEditingController _toleranceCtrl;
  late TextEditingController _stableReadsCtrl;
  late TextEditingController _ocrIntervalCtrl;
  late String _defaultCustomer;
  late String _defaultProduct;
  late bool _soundEnabled;
  late bool _vibrationEnabled;

  @override
  void initState() {
    super.initState();
    _stationCtrl =
        TextEditingController(text: SettingsService.stationName);
    _toleranceCtrl = TextEditingController(
        text: SettingsService.weightTolerance.toString());
    _stableReadsCtrl = TextEditingController(
        text: SettingsService.stableReadsRequired.toString());
    _ocrIntervalCtrl = TextEditingController(
        text: SettingsService.ocrIntervalMs.toString());
    _defaultCustomer = SettingsService.defaultCustomer;
    _defaultProduct = SettingsService.defaultProduct;
    _soundEnabled = SettingsService.soundEnabled;
    _vibrationEnabled = SettingsService.vibrationEnabled;
  }

  @override
  void dispose() {
    _stationCtrl.dispose();
    _toleranceCtrl.dispose();
    _stableReadsCtrl.dispose();
    _ocrIntervalCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await SettingsService.setStationName(_stationCtrl.text.trim());
    await SettingsService.setWeightTolerance(
        double.tryParse(_toleranceCtrl.text) ?? Defaults.weightTolerance);
    await SettingsService.setStableReadsRequired(
        int.tryParse(_stableReadsCtrl.text) ?? Defaults.stableReadsRequired);
    await SettingsService.setOcrIntervalMs(
        int.tryParse(_ocrIntervalCtrl.text) ?? Defaults.ocrIntervalMs);
    await SettingsService.setDefaultCustomer(_defaultCustomer);
    await SettingsService.setDefaultProduct(_defaultProduct);
    await SettingsService.setSoundEnabled(_soundEnabled);
    await SettingsService.setVibrationEnabled(_vibrationEnabled);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved ✅',
              style: TextStyle(fontSize: 18)),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 2),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Settings',
            style: TextStyle(fontSize: AppFonts.subheading)),
        backgroundColor: AppColors.surface,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('Station'),
          _buildTextField(
            controller: _stationCtrl,
            label: 'Station Name',
            icon: Icons.location_on,
          ),
          const SizedBox(height: 24),

          _buildSectionTitle('Defaults'),
          _buildDropdown(
            label: 'Default Customer',
            value: _defaultCustomer,
            items: Customers.all,
            onChanged: (v) => setState(() => _defaultCustomer = v!),
          ),
          const SizedBox(height: 12),
          _buildDropdown(
            label: 'Default Product',
            value: _defaultProduct,
            items: Products.all,
            onChanged: (v) => setState(() => _defaultProduct = v!),
          ),
          const SizedBox(height: 24),

          _buildSectionTitle('OCR / Auto-Log'),
          _buildTextField(
            controller: _toleranceCtrl,
            label: 'Weight Tolerance (kg)',
            icon: Icons.tune,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _stableReadsCtrl,
            label: 'Stable Reads Required',
            icon: Icons.repeat,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _ocrIntervalCtrl,
            label: 'OCR Interval (ms)',
            icon: Icons.timer,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 24),

          _buildSectionTitle('Feedback'),
          _buildSwitch(
            label: 'Sound on auto-log',
            value: _soundEnabled,
            onChanged: (v) => setState(() => _soundEnabled = v),
          ),
          _buildSwitch(
            label: 'Vibration on auto-log',
            value: _vibrationEnabled,
            onChanged: (v) => setState(() => _vibrationEnabled = v),
          ),
          const SizedBox(height: 32),

          // Save button
          SizedBox(
            height: AppSizes.bigButtonHeight,
            child: ElevatedButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save, size: 28),
              label: const Text('SAVE SETTINGS',
                  style: TextStyle(fontSize: AppFonts.button)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.borderRadius),
                ),
              ),
            ),
          ),
          const SizedBox(height: 48),

          // App info
          Center(
            child: Text(
              'TrayLog AI v1.0.0\nBuilt in Kentville, NS 🇨🇦',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary.withValues(alpha: 0.5),
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppColors.accent,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 18),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        prefixIcon: Icon(icon, color: AppColors.primary),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          dropdownColor: AppColors.surface,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          isExpanded: true,
          items: items
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildSwitch({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label,
                style:
                    const TextStyle(color: Colors.white, fontSize: 18)),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
