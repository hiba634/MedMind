import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:medmind/core/theme/app_theme.dart';
import 'package:medmind/core/widgets/common_widgets.dart';
import 'package:medmind/models/models.dart';
import 'package:medmind/services/auth_service.dart';
import 'package:medmind/services/barcode_service.dart';
import 'package:medmind/services/groq_service.dart';
import 'package:medmind/services/medicine_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Store Setup Screen
// ─────────────────────────────────────────────────────────────────────────────
class StoreSetupScreen extends StatefulWidget {
  const StoreSetupScreen({super.key});

  @override
  State<StoreSetupScreen> createState() => _StoreSetupScreenState();
}

class _StoreSetupScreenState extends State<StoreSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController();
  bool _isLoading = false;

  double _lat = 30.9743; // Toba Tek Singh
  double _lng = 72.4827;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _licenseCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveStore() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final uid = AuthService().currentUser!.uid;
      await MedicineService().createStore(StoreModel(
        id: '',
        ownerId: uid,
        storeName: _nameCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        latitude: _lat,
        longitude: _lng,
        phone: _phoneCtrl.text.trim(),
        licenseNumber: _licenseCtrl.text.trim(),
        createdAt: DateTime.now(),
      ));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/dispenser/home');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()),
          backgroundColor: AppTheme.danger));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      message: 'Setting up your store...',
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                          color: AppTheme.textPrimary, size: 20),
                      ),
                    ),
                    const SizedBox(height: 24),

                    GradientHeaderCard(
                      title: 'Store Setup',
                      subtitle: 'Register your pharmacy on MedMind',
                      gradient: AppTheme.dispenserGradient,
                      icon: Icons.store_mall_directory_rounded,
                    ),
                    const SizedBox(height: 28),

                    AppTextField(
                      label: 'PHARMACY NAME',
                      hint: 'e.g. City Pharmacy',
                      controller: _nameCtrl,
                      prefixIcon: Icons.storefront_rounded,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'FULL ADDRESS',
                      hint: 'Street, Area, City',
                      controller: _addressCtrl,
                      prefixIcon: Icons.location_on_outlined,
                      maxLines: 2,
                      validator: (v) =>
                          v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'PHONE NUMBER',
                      hint: '0300-1234567',
                      controller: _phoneCtrl,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'DRUG LICENSE NUMBER',
                      hint: 'e.g. DL-2024-1234',
                      controller: _licenseCtrl,
                      prefixIcon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 16),

                    // Location indicator
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.bgElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.primary.withOpacity(0.25)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: AppTheme.primaryGradient,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.my_location_rounded,
                              color: Colors.black, size: 16),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Location',
                                  style: AppTheme.labelLarge),
                                Text('Toba Tek Singh, Punjab (auto-detected)',
                                  style: AppTheme.bodySmall),
                              ],
                            ),
                          ),
                          NeonBadge(
                            label: 'GPS Active',
                            color: AppTheme.primary,
                            icon: Icons.gps_fixed_rounded,
                            small: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),

                    GradientButton(
                      label: 'Save & Continue',
                      onTap: _saveStore,
                      icon: Icons.arrow_forward_rounded,
                      colors: AppTheme.dispenserGradient.colors,
                      textColor: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Dispenser Home Dashboard
// ─────────────────────────────────────────────────────────────────────────────
class DispenserHomeScreen extends StatefulWidget {
  const DispenserHomeScreen({super.key});

  @override
  State<DispenserHomeScreen> createState() => _DispenserHomeScreenState();
}

class _DispenserHomeScreenState extends State<DispenserHomeScreen> {
  UserModel? _user;
  StoreModel? _store;
  bool _loadingStore = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final uid = AuthService().currentUser?.uid;
      if (uid == null) {
        if (mounted) Navigator.pushReplacementNamed(context, '/login');
        return;
      }
      final user = await AuthService().getUserProfile(uid);
      final store = await MedicineService().getStoreByOwner(uid);
      if (mounted) {
        setState(() {
          _user = user;
          _store = store;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load: $e'),
            backgroundColor: AppTheme.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingStore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      floatingActionButton: _store != null
          ? Container(
              height: 56,
              decoration: BoxDecoration(
                gradient: AppTheme.dispenserGradient,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.purple.withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.pushNamed(
                    context, '/dispenser/add-medicine',
                    arguments: _store?.id,
                  ).then((_) => _loadData()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.qr_code_scanner_rounded,
                          color: Colors.white, size: 20),
                        const SizedBox(width: 10),
                        Text('Add Medicine',
                          style: AppTheme.labelLarge.copyWith(
                            color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: _loadingStore
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.purple))
            : RefreshIndicator(
                onRefresh: _loadData,
                color: AppTheme.purple,
                backgroundColor: AppTheme.bgCard,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Top bar
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('MedMind',
                                style: AppTheme.headingLarge.copyWith(
                                  foreground: Paint()
                                    ..shader = AppTheme.dispenserGradient
                                        .createShader(
                                          const Rect.fromLTWH(
                                              0, 0, 150, 30)))),
                              Text('Dispenser Portal',
                                style: AppTheme.bodySmall),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            await AuthService().signOut();
                            if (mounted) {
                              Navigator.pushReplacementNamed(context, '/');
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.bgCard,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppTheme.border),
                            ),
                            child: const Icon(Icons.logout_rounded,
                              color: AppTheme.danger, size: 20),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Welcome header card
                    GradientHeaderCard(
                      title: 'Welcome, ${_user?.name.split(' ').first ?? 'Dispenser'}',
                      subtitle: _store?.storeName ?? 'Your Pharmacy Portal',
                      gradient: AppTheme.dispenserGradient,
                      icon: Icons.storefront_rounded,
                      trailing: _store != null
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                NeonBadge(
                                  label: 'Active',
                                  color: AppTheme.success,
                                  icon: Icons.circle,
                                  small: true,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _store!.address.length > 24
                                      ? '${_store!.address.substring(0, 24)}...'
                                      : _store!.address,
                                  style: AppTheme.bodySmall.copyWith(
                                    color: Colors.white70, fontSize: 11),
                                  textAlign: TextAlign.right,
                                ),
                              ],
                            )
                          : null,
                    ),
                    const SizedBox(height: 20),

                    // Store info row
                    if (_store != null) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _StatCard(
                              label: 'Store Phone',
                              value: (_store!.phone ?? '').isNotEmpty
                                  ? _store!.phone!
                                  : 'N/A',
                              icon: Icons.phone_rounded,
                              color: AppTheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              label: 'License',
                              value: (_store!.licenseNumber ?? '').isNotEmpty
                                  ? _store!.licenseNumber!
                                  : 'N/A',
                              icon: Icons.badge_rounded,
                              color: AppTheme.purple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],

                    if (_store == null)
                      _EmptyStore(
                        onSetup: () => Navigator.pushNamed(
                            context, '/dispenser/setup'))
                    else ...[
                      SectionHeader(
                        title: 'Medicine Inventory',
                        subtitle: 'All medicines in your store',
                        accentColor: AppTheme.purple,
                        trailing: GestureDetector(
                          onTap: () => Navigator.pushNamed(
                            context, '/dispenser/add-medicine',
                            arguments: _store!.id,
                          ).then((_) => _loadData()),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: AppTheme.dispenserGradient,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.add_rounded,
                              color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      StreamBuilder<List<MedicineModel>>(
                        stream:
                            MedicineService().getMedicinesByStore(_store!.id),
                        builder: (context, snap) {
                          if (snap.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(40),
                                child: CircularProgressIndicator(
                                    color: AppTheme.purple),
                              ),
                            );
                          }
                          final meds = snap.data ?? [];
                          if (meds.isEmpty) {
                            return _EmptyMeds(
                              onScan: () => Navigator.pushNamed(
                                context, '/dispenser/add-medicine',
                                arguments: _store!.id,
                              ).then((_) => _loadData()),
                            );
                          }
                          return Column(
                            children: meds
                                .map((m) =>
                                    _MedicineInventoryCard(medicine: m))
                                .toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 80),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTheme.label.copyWith(fontSize: 10)),
                Text(value,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStore extends StatelessWidget {
  final VoidCallback onSetup;
  const _EmptyStore({required this.onSetup});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.store_outlined,
            size: 48, color: AppTheme.textMuted),
          const SizedBox(height: 16),
          Text('Store not configured',
            style: AppTheme.headingSmall),
          const SizedBox(height: 6),
          Text('Set up your store to start managing inventory',
            style: AppTheme.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          GradientButton(
            label: 'Set Up Store',
            onTap: onSetup,
            icon: Icons.storefront_rounded,
            colors: AppTheme.dispenserGradient.colors,
            textColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _EmptyMeds extends StatelessWidget {
  final VoidCallback onScan;
  const _EmptyMeds({required this.onScan});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.medication_outlined,
            size: 48, color: AppTheme.textMuted),
          const SizedBox(height: 16),
          Text('No medicines added yet', style: AppTheme.headingSmall),
          const SizedBox(height: 6),
          Text('Scan a barcode or add manually to populate inventory',
            style: AppTheme.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          GradientButton(
            label: 'Scan & Add',
            onTap: onScan,
            icon: Icons.qr_code_scanner_rounded,
            colors: AppTheme.dispenserGradient.colors,
            textColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

class _MedicineInventoryCard extends StatelessWidget {
  final MedicineModel medicine;
  const _MedicineInventoryCard({required this.medicine});

  @override
  Widget build(BuildContext context) {
    final isLowStock = medicine.stockQuantity <= 5;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isLowStock
              ? AppTheme.warning.withOpacity(0.4)
              : AppTheme.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppTheme.dispenserGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.medication_rounded,
              color: Colors.white, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(medicine.name,
                  style: AppTheme.labelLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
                if (medicine.genericName != null) ...[
                  const SizedBox(height: 2),
                  Text(medicine.genericName!,
                    style: AppTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    NeonBadge(
                      label: 'PKR ${medicine.price.toStringAsFixed(0)}',
                      color: AppTheme.success,
                      icon: Icons.payments_outlined,
                      small: true,
                    ),
                    const SizedBox(width: 6),
                    NeonBadge(
                      label: 'Qty: ${medicine.stockQuantity}',
                      color: isLowStock
                          ? AppTheme.warning
                          : AppTheme.primary,
                      icon: isLowStock
                          ? Icons.warning_amber_rounded
                          : Icons.inventory_2_outlined,
                      small: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert_rounded,
              color: AppTheme.textMuted, size: 20),
            color: AppTheme.bgElevated,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(Icons.edit_outlined,
                      color: AppTheme.primary, size: 18),
                    const SizedBox(width: 10),
                    Text('Edit', style: AppTheme.body),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(Icons.delete_outline_rounded,
                      color: AppTheme.danger, size: 18),
                    const SizedBox(width: 10),
                    Text('Delete',
                      style: AppTheme.body.copyWith(color: AppTheme.danger)),
                  ],
                ),
              ),
            ],
            onSelected: (val) async {
              if (val == 'delete') {
                await MedicineService().deleteMedicine(medicine.id);
              }
            },
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Add Medicine Screen (Upgraded Scanner)
// ─────────────────────────────────────────────────────────────────────────────
class AddMedicineScreen extends StatefulWidget {
  final String storeId;
  const AddMedicineScreen({super.key, required this.storeId});

  @override
  State<AddMedicineScreen> createState() => _AddMedicineScreenState();
}

class _AddMedicineScreenState extends State<AddMedicineScreen> {
  final MobileScannerController _scannerCtrl = MobileScannerController(
    formats: [BarcodeFormat.all],
  );
  bool _scanned = false;
  bool _isManual = false;
  bool _loading = false;
  String? _barcode;
  Map<String, dynamic>? _enriched;
  Map<String, dynamic>? _rawData;

  // Form controllers
  final _nameCtrl = TextEditingController();
  final _genericNameCtrl = TextEditingController();
  final _manufacturerCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  bool _requiresPrescription = false;

  @override
  void dispose() {
    _scannerCtrl.dispose();
    _nameCtrl.dispose();
    _genericNameCtrl.dispose();
    _manufacturerCtrl.dispose();
    _categoryCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _expiryCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    if (_scanned) return;
    final barcode = BarcodeService().extractBarcode(capture);
    if (barcode == null) return;

    setState(() {
      _scanned = true;
      _loading = true;
      _barcode = barcode;
    });
    _scannerCtrl.stop();

    try {
      final raw = await BarcodeService().lookupBarcode(barcode);
      final enriched = await GroqService().enrichMedicineData(
          barcode: barcode, rawData: raw);
      if (mounted) {
        setState(() {
          _rawData = raw;
          _enriched = enriched;
          _loading = false;
        });
        _prefillForm();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _enriched = {'name': '', 'found': false};
        });
      }
    }
  }

  void _prefillForm() {
    if (_enriched == null) return;
    _nameCtrl.text = _enriched!['name'] ?? '';
    _genericNameCtrl.text = _enriched!['genericName'] ?? '';
    _manufacturerCtrl.text = _enriched!['manufacturer'] ?? '';
    _categoryCtrl.text = _enriched!['category'] ?? '';
  }

  List<String> _list(String key) {
    final val = _enriched?[key];
    if (val == null) return [];
    if (val is List) return val.cast<String>();
    return [val.toString()];
  }

  Future<void> _saveMedicine() async {
    if (_enriched == null && !_isManual) return;
    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medicine name is required'),
          backgroundColor: AppTheme.danger));
      return;
    }
    setState(() => _loading = true);

    try {
      await MedicineService().addMedicine(MedicineModel(
        id: '',
        storeId: widget.storeId,
        name: _nameCtrl.text.trim(),
        genericName: _genericNameCtrl.text.trim().isEmpty
            ? null
            : _genericNameCtrl.text.trim(),
        manufacturer: _manufacturerCtrl.text.trim().isEmpty
            ? null
            : _manufacturerCtrl.text.trim(),
        description: _enriched?['description'],
        ingredients: _list('ingredients'),
        activeIngredients: _list('activeIngredients'),
        sideEffects: _list('sideEffects'),
        usages: _list('usages'),
        allergenWarnings: _list('allergenWarnings'),
        price: double.tryParse(_priceCtrl.text) ?? 0,
        dosage: _enriched?['dosage'],
        category: _categoryCtrl.text.trim().isEmpty
            ? null
            : _categoryCtrl.text.trim(),
        imageUrl: _rawData?['imageUrl'],
        stockQuantity: int.tryParse(_stockCtrl.text) ?? 0,
        requiresPrescription: _requiresPrescription,
        barcode: _barcode ??
            'MANUAL_${DateTime.now().millisecondsSinceEpoch}',
        addedAt: DateTime.now(),
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Medicine added successfully'),
          backgroundColor: AppTheme.success,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()),
          backgroundColor: AppTheme.danger));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _reset() {
    setState(() {
      _scanned = false;
      _isManual = false;
      _barcode = null;
      _enriched = null;
      _rawData = null;
      _nameCtrl.clear();
      _genericNameCtrl.clear();
      _manufacturerCtrl.clear();
      _categoryCtrl.clear();
      _priceCtrl.clear();
      _stockCtrl.clear();
      _expiryCtrl.clear();
      _requiresPrescription = false;
      _scannerCtrl.start();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bgCard,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: const Icon(Icons.arrow_back_rounded,
            color: AppTheme.textPrimary),
        ),
        title: Text(
          _isManual ? 'Manual Entry' : 'Scan Medicine',
          style: AppTheme.headingSmall,
        ),
        actions: [
          if (_scanned || _isManual)
            GestureDetector(
              onTap: _reset,
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.bgElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.refresh_rounded,
                      color: AppTheme.purple, size: 16),
                    const SizedBox(width: 4),
                    Text('Reset',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.purple,
                        fontWeight: FontWeight.w600,
                      )),
                  ],
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: AppTheme.border,
          ),
        ),
      ),
      body: _isManual
          ? _buildForm()
          : _scanned
              ? _buildReviewPanel()
              : _buildScanner(),
    );
  }

  Widget _buildScanner() {
    return Column(
      children: [
        // Scanner with animated frame
        Padding(
          padding: const EdgeInsets.all(20),
          child: ScanFrame(
            color: AppTheme.purple,
            active: true,
            child: SizedBox(
              height: 300,
              child: MobileScanner(
                controller: _scannerCtrl,
                onDetect: _onDetect,
              ),
            ),
          ),
        ),

        // Controls
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _scannerCtrl.toggleTorch(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.flash_on_rounded,
                          color: AppTheme.warning, size: 18),
                        const SizedBox(width: 6),
                        Text('Flash',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.warning)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => _scannerCtrl.switchCamera(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.bgElevated,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.flip_camera_ios_rounded,
                          color: AppTheme.secondary, size: 18),
                        const SizedBox(width: 6),
                        Text('Flip',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.secondary)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.qr_code_scanner_rounded,
                  size: 40, color: AppTheme.purple),
                const SizedBox(height: 14),
                Text('Scan Medicine Barcode',
                  style: AppTheme.headingSmall),
                const SizedBox(height: 8),
                Text(
                  'Point the camera at a barcode or QR code. We will auto-fetch medicine details via OpenFDA and AI.',
                  style: AppTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                GradientButton(
                  label: 'Add Manually Instead',
                  onTap: () {
                    setState(() {
                      _isManual = true;
                      _scannerCtrl.stop();
                    });
                  },
                  outlined: true,
                  colors: [AppTheme.purple, AppTheme.secondary],
                  icon: Icons.edit_note_rounded,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewPanel() {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.dispenserGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.purple.withOpacity(0.4),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                color: Colors.white, size: 32),
            ),
            const SizedBox(height: 20),
            Text('Fetching medicine data...',
              style: AppTheme.headingSmall),
            const SizedBox(height: 6),
            Text('OpenFDA + AI enrichment in progress',
              style: AppTheme.bodySmall),
            const SizedBox(height: 24),
            SizedBox(
              width: 120,
              child: LinearProgressIndicator(
                backgroundColor: AppTheme.bgElevated,
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.purple),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      );
    }

    return LoadingOverlay(
      isLoading: _loading,
      child: _buildForm(),
    );
  }

  Widget _buildForm() {
    final notFound = _enriched?['found'] == false;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Barcode + source info
          if (_barcode != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.bgElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: notFound
                      ? AppTheme.warning.withOpacity(0.3)
                      : AppTheme.primary.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(
                    notFound
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_rounded,
                    color: notFound ? AppTheme.warning : AppTheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notFound
                              ? 'Medicine not found in database'
                              : 'Data fetched from ${_enriched?['source'] ?? 'API'}',
                          style: AppTheme.bodySmall.copyWith(
                            color: notFound
                                ? AppTheme.warning
                                : AppTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(_barcode!,
                          style: AppTheme.mono.copyWith(fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          AppTextField(
            label: 'MEDICINE NAME *',
            hint: 'e.g. Panadol',
            controller: _nameCtrl,
            prefixIcon: Icons.medication_rounded,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'GENERIC NAME',
            hint: 'e.g. Paracetamol',
            controller: _genericNameCtrl,
            prefixIcon: Icons.biotech_rounded,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'MANUFACTURER',
            hint: 'e.g. GSK Pakistan',
            controller: _manufacturerCtrl,
            prefixIcon: Icons.factory_outlined,
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'CATEGORY',
            hint: 'e.g. Analgesic',
            controller: _categoryCtrl,
            prefixIcon: Icons.category_outlined,
          ),
          const SizedBox(height: 24),

          SectionHeader(
            title: 'Pricing & Stock',
            accentColor: AppTheme.purple,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  label: 'PRICE (PKR)',
                  hint: '0.00',
                  controller: _priceCtrl,
                  prefixIcon: Icons.payments_outlined,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: AppTextField(
                  label: 'STOCK QTY',
                  hint: '0',
                  controller: _stockCtrl,
                  prefixIcon: Icons.inventory_2_outlined,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'EXPIRY DATE',
            hint: 'YYYY-MM-DD',
            controller: _expiryCtrl,
            prefixIcon: Icons.calendar_today_outlined,
            keyboardType: TextInputType.datetime,
          ),
          const SizedBox(height: 16),

          // Prescription toggle
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.bgElevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_rounded,
                  color: AppTheme.warning, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Requires Prescription',
                        style: AppTheme.labelLarge),
                      Text('Rx-only medicine',
                        style: AppTheme.bodySmall),
                    ],
                  ),
                ),
                Switch(
                  value: _requiresPrescription,
                  activeColor: AppTheme.purple,
                  onChanged: (v) =>
                      setState(() => _requiresPrescription = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          GradientButton(
            label: 'Save Medicine',
            onTap: _saveMedicine,
            isLoading: _loading,
            icon: Icons.save_rounded,
            colors: AppTheme.dispenserGradient.colors,
            textColor: Colors.white,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
