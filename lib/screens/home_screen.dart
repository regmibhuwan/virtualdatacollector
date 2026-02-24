// ─────────────────────────────────────────────────────────────────────────────
// home_screen.dart – The main screen a factory worker interacts with.
//
// Layout (scrollable):
//   1. Station name + shift ID header
//   2. Camera preview with weight overlay
//   3. Customer selector (3 big cards)
//   4. Product selector (grid)
//   5. START / LOG / END buttons
//   6. Live log list
// ─────────────────────────────────────────────────────────────────────────────
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../providers/shift_provider.dart';
import '../utils/constants.dart';
import '../widgets/big_button.dart';
import '../widgets/camera_preview_widget.dart';
import '../widgets/customer_selector.dart';
import '../widgets/log_list_widget.dart';
import '../widgets/product_selector.dart';
import 'end_shift_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  bool _permissionsGranted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Immersive mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _requestPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-enter immersive on resume
    if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  Future<void> _requestPermissions() async {
    final cameraStatus = await Permission.camera.request();
    final storageStatus = await Permission.storage.request();
    // Android 13+ uses granular permissions
    await Permission.manageExternalStorage.request();

    setState(() {
      _permissionsGranted = cameraStatus.isGranted;
    });

    if (_permissionsGranted) {
      // ignore: use_build_context_synchronously
      final provider = context.read<ShiftProvider>();
      await provider.initCamera();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: _permissionsGranted ? _buildMain() : _buildPermissionNeeded(),
      ),
    );
  }

  Widget _buildPermissionNeeded() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.camera_alt,
                color: AppColors.accent, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Camera permission is required\nto read the scale display.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: AppFonts.body,
              ),
            ),
            const SizedBox(height: 24),
            BigButton(
              label: 'GRANT PERMISSION',
              icon: Icons.security,
              onPressed: _requestPermissions,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMain() {
    return Consumer<ShiftProvider>(
      builder: (context, provider, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Header ────────────────────────────────────────────────
              _buildHeader(provider),
              const SizedBox(height: 12),

              // ── Camera Preview ────────────────────────────────────────
              const CameraPreviewWidget(),
              const SizedBox(height: 12),

              // ── Customer Selector ─────────────────────────────────────
              CustomerSelector(
                selected: provider.selectedCustomer,
                onSelected: (v) => provider.selectedCustomer = v,
              ),
              const SizedBox(height: 12),

              // ── Product Selector ──────────────────────────────────────
              ProductSelector(
                selected: provider.selectedProduct,
                onSelected: (v) => provider.selectedProduct = v,
              ),
              const SizedBox(height: 16),

              // ── Action Buttons ────────────────────────────────────────
              if (!provider.shiftActive) ...[
                BigButton(
                  label: 'START SHIFT',
                  icon: Icons.play_arrow,
                  color: AppColors.primary,
                  height: 110,
                  fontSize: 30,
                  onPressed: () => provider.startShift(),
                ),
              ] else ...[
                Row(
                  children: [
                    // Manual log button
                    Expanded(
                      flex: 3,
                      child: BigButton(
                        label: 'LOG NOW',
                        icon: Icons.add_circle,
                        color: AppColors.primary,
                        height: AppSizes.bigButtonHeight,
                        onPressed: provider.lastDetectedWeight != null
                            ? () => provider.manualLog()
                            : () {},
                      ),
                    ),
                    const SizedBox(width: 12),
                    // End shift button
                    Expanded(
                      flex: 2,
                      child: BigButton(
                        label: 'END',
                        icon: Icons.stop_circle,
                        color: AppColors.danger,
                        height: AppSizes.bigButtonHeight,
                        onPressed: () => _confirmEndShift(),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),

              // ── Log List ──────────────────────────────────────────────
              const LogListWidget(),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(ShiftProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.borderRadius),
      ),
      child: Row(
        children: [
          // App icon + name
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.scale, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TrayLog AI',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Row(
                  children: [
                    // Editable station name
                    GestureDetector(
                      onTap: () => _editStationName(provider),
                      child: Row(
                        children: [
                          const Icon(Icons.location_on,
                              color: AppColors.primary, size: 14),
                          const SizedBox(width: 2),
                          Text(
                            provider.stationName,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.edit,
                              color: AppColors.textSecondary, size: 12),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Shift ID
                    Text(
                      provider.shiftId,
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Shift status indicator
          if (provider.shiftActive)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'ACTIVE',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          const SizedBox(width: 8),
          // Settings icon
          IconButton(
            icon: const Icon(Icons.settings,
                color: AppColors.textSecondary, size: 28),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
    );
  }

  void _editStationName(ShiftProvider provider) {
    final ctrl = TextEditingController(text: provider.stationName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Station Name',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white, fontSize: 20),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              final v = ctrl.text.trim();
              if (v.isNotEmpty) provider.stationName = v;
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary),
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  }

  void _confirmEndShift() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('End Shift?',
            style: TextStyle(color: Colors.white, fontSize: 24)),
        content: const Text(
          'This will stop auto-logging and take you to the export screen.',
          style:
              TextStyle(color: AppColors.textSecondary, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL', style: TextStyle(fontSize: 18)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const EndShiftScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger),
            child: const Text('END SHIFT',
                style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }
}
