import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:medmind/core/constants/app_constants.dart';
import 'package:medmind/core/theme/app_theme.dart';
import 'package:medmind/core/widgets/common_widgets.dart';
import 'package:medmind/models/models.dart';
import 'package:medmind/services/auth_service.dart';
import 'package:medmind/services/barcode_service.dart';
import 'package:medmind/services/groq_service.dart';
import 'package:medmind/services/medicine_service.dart';
import 'package:medmind/services/reminder_service.dart';
import 'package:medmind/services/database_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

// ─────────────────────────────────────────────────────────────────────────────
// User Profile Setup Screen
// ─────────────────────────────────────────────────────────────────────────────
class UserProfileSetupScreen extends StatefulWidget {
  const UserProfileSetupScreen({super.key});

  @override
  State<UserProfileSetupScreen> createState() => _UserProfileSetupScreenState();
}

class _UserProfileSetupScreenState extends State<UserProfileSetupScreen> {
  final _ageCtrl = TextEditingController();
  final _diseaseInputCtrl = TextEditingController();
  final _allergyInputCtrl = TextEditingController();
  String _selectedGender = 'Male';
  String _selectedBloodGroup = 'O+';
  final List<String> _diseases = [];
  final List<String> _allergies = [];
  bool _isLoading = false;

  static const _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
  static const _bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'
  ];

  void _addTag(String value, List<String> list) {
    final trimmed = value.trim();
    if (trimmed.isEmpty || list.contains(trimmed)) return;
    setState(() => list.add(trimmed));
  }

  void _removeTag(String value, List<String> list) =>
      setState(() => list.remove(value));

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      final uid = AuthService().currentUser!.uid;
      final existing = await AuthService().getUserProfile(uid);
      if (existing == null) return;

      final updated = existing.copyWith(
        diseases: _diseases,
        allergies: _allergies,
        bloodGroup: _selectedBloodGroup,
        age: int.tryParse(_ageCtrl.text),
        gender: _selectedGender,
      );
      await AuthService().updateUserProfile(updated);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/user/home');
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
  void dispose() {
    _ageCtrl.dispose();
    _diseaseInputCtrl.dispose();
    _allergyInputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LoadingOverlay(
      isLoading: _isLoading,
      message: 'Saving profile...',
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  GradientHeaderCard(
                    title: 'Health Profile',
                    subtitle: 'Personalize your AI medicine guidance',
                    gradient: AppTheme.primaryGradient,
                    icon: Icons.health_and_safety_rounded,
                  ),
                  const SizedBox(height: 28),

                  // Gender + Age
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('GENDER', style: AppTheme.label),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _selectedGender,
                              dropdownColor: AppTheme.bgElevated,
                              style: AppTheme.body,
                              decoration: const InputDecoration(),
                              items: _genders
                                  .map((g) => DropdownMenuItem(
                                      value: g,
                                      child: Text(g,
                                        style: AppTheme.body)))
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _selectedGender = v!),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: AppTextField(
                          label: 'AGE',
                          hint: 'e.g. 25',
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.cake_outlined,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Blood Group
                  Text('BLOOD GROUP', style: AppTheme.label),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _bloodGroups.map((bg) {
                      final selected = _selectedBloodGroup == bg;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedBloodGroup = bg),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: selected
                                ? AppTheme.primaryGradient
                                : null,
                            color: selected ? null : AppTheme.bgElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? Colors.transparent
                                  : AppTheme.border,
                            ),
                          ),
                          child: Text(bg,
                            style: AppTheme.labelLarge.copyWith(
                              color: selected
                                  ? Colors.black
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Diseases
                  _TagInput(
                    label: 'KNOWN CONDITIONS',
                    hint: 'e.g. Diabetes, Hypertension',
                    controller: _diseaseInputCtrl,
                    tags: _diseases,
                    color: AppTheme.warning,
                    icon: Icons.medical_information_outlined,
                    onAdd: (v) => _addTag(v, _diseases),
                    onRemove: (v) => _removeTag(v, _diseases),
                  ),
                  const SizedBox(height: 24),

                  // Allergies
                  _TagInput(
                    label: 'KNOWN ALLERGIES',
                    hint: 'e.g. Penicillin, Aspirin',
                    controller: _allergyInputCtrl,
                    tags: _allergies,
                    color: AppTheme.danger,
                    icon: Icons.warning_amber_rounded,
                    onAdd: (v) => _addTag(v, _allergies),
                    onRemove: (v) => _removeTag(v, _allergies),
                  ),
                  const SizedBox(height: 32),

                  GradientButton(
                    label: 'Save & Continue',
                    onTap: _saveProfile,
                    icon: Icons.arrow_forward_rounded,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 14),
                  Center(
                    child: TextButton(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/user/home'),
                      child: Text('Skip for now',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textMuted)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tag Input Widget
// ─────────────────────────────────────────────────────────────────────────────
class _TagInput extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final List<String> tags;
  final Color color;
  final IconData icon;
  final void Function(String) onAdd;
  final void Function(String) onRemove;

  const _TagInput({
    required this.label,
    required this.hint,
    required this.controller,
    required this.tags,
    required this.color,
    required this.icon,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTheme.label),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: controller,
                style: AppTheme.body,
                cursorColor: color,
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: AppTheme.bodySmall,
                  prefixIcon: Icon(icon, size: 18, color: color.withOpacity(0.7)),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: color, width: 1.5),
                  ),
                ),
                onFieldSubmitted: (v) {
                  onAdd(v);
                  controller.clear();
                },
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                onAdd(controller.text);
                controller.clear();
              },
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withOpacity(0.3)),
                ),
                child: Icon(Icons.add_rounded, color: color, size: 22),
              ),
            ),
          ],
        ),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: tags
                .map((t) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: color.withOpacity(0.3), width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t,
                            style: AppTheme.bodySmall.copyWith(
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => onRemove(t),
                            child: Icon(Icons.close_rounded,
                              size: 14, color: color),
                          ),
                        ],
                      ),
                    ))
                .toList(),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// User Home Screen
// ─────────────────────────────────────────────────────────────────────────────
class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  int _tab = 0;
  UserModel? _user;
  StreamSubscription<ReminderModel>? _alarmSub;
  bool _isAlarmDialogShowing = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _alarmSub?.cancel();
    ReminderService().stopAlarmEngine();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final uid = AuthService().currentUser?.uid;
    if (uid == null) return;
    final user = await AuthService().getUserProfile(uid);
    if (mounted) {
      setState(() => _user = user);
      
      // Start background alarm polling
      ReminderService().startAlarmEngine(uid);
      _alarmSub?.cancel();
      _alarmSub = ReminderService().onAlarmTriggered.listen((reminder) {
        _showAlarmAlert(reminder);
      });
    }
  }

  void _showAlarmAlert(ReminderModel reminder) {
    if (!mounted || _isAlarmDialogShowing) return;
    setState(() => _isAlarmDialogShowing = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
                ),
                child: const Icon(Icons.alarm_on_rounded, size: 48, color: AppTheme.primary),
              ),
              const SizedBox(height: 20),
              Text('Medicine Reminder!', style: AppTheme.headingMedium),
              const SizedBox(height: 12),
              Text(
                'It is time to take your medicine:',
                style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: AppTheme.bg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    Text(
                      reminder.medicineName,
                      style: AppTheme.headingSmall.copyWith(color: AppTheme.primary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Dosage: ${reminder.dosage}',
                      style: AppTheme.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Scheduled: ${_formatTimeAMPM(reminder.time)}',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              GradientButton(
                label: 'Took It',
                onTap: () async {
                  await DatabaseService().markAsTaken(reminder.id);
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  if (mounted) {
                    setState(() => _isAlarmDialogShowing = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Medication marked as taken! ✅'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                  }
                },
                icon: Icons.check_circle_outline_rounded,
              ),
              const SizedBox(height: 12),
              GradientButton(
                label: 'Dismiss',
                onTap: () async {
                  await DatabaseService().markAsMissed(reminder.id);
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  if (mounted) {
                    setState(() => _isAlarmDialogShowing = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Reminder dismissed.'),
                        backgroundColor: AppTheme.warning,
                      ),
                    );
                  }
                },
                outlined: true,
                colors: [AppTheme.textSecondary, AppTheme.textSecondary],
                icon: Icons.cancel_outlined,
              ),
            ],
          ),
        ),
      ),
    ).then((_) {
      if (mounted) {
        setState(() => _isAlarmDialogShowing = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _SearchMedicineTab(user: _user),
      _ScanMedicineTab(user: _user),
      _RemindersPrescriptionsTab(user: _user),
      _ProfileTab(user: _user, onUpdated: _loadUser),
    ];

    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: screens[_tab],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          border: const Border(
            top: BorderSide(color: AppTheme.border, width: 1),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          backgroundColor: Colors.transparent,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              label: 'Find',
            ),
            NavigationDestination(
              icon: Icon(Icons.qr_code_scanner_rounded),
              label: 'Scan',
            ),
            NavigationDestination(
              icon: Icon(Icons.alarm_rounded),
              label: 'Reminders',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 1 – Search Medicine
// ─────────────────────────────────────────────────────────────────────────────
class _SearchMedicineTab extends StatefulWidget {
  final UserModel? user;
  const _SearchMedicineTab({this.user});

  @override
  State<_SearchMedicineTab> createState() => _SearchMedicineTabState();
}

class _SearchMedicineTabState extends State<_SearchMedicineTab> {
  final _searchCtrl = TextEditingController();
  List<MedicineModel> _results = [];
  List<MedicineModel> _recommendations = [];
  Map<String, StoreModel> _storesMap = {};
  bool _loading = false;
  bool _loadingRecs = false;
  String? _aiSuggestion;
  bool _aiLoading = false;
  bool _searched = false;

  double _lat = AppConstants.defaultLat;
  double _lng = AppConstants.defaultLng;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  @override
  void didUpdateWidget(covariant _SearchMedicineTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.user != oldWidget.user) {
      _loadRecommendations();
    }
  }

  Future<void> _loadRecommendations() async {
    if (widget.user == null) return;
    setState(() => _loadingRecs = true);
    try {
      final recs = await MedicineService().getRecommendedMedicines(
        user: widget.user!, lat: _lat, lng: _lng);
      if (recs.isNotEmpty) {
        final storeIds = recs.map((m) => m.storeId).toSet().toList();
        final stores = await MedicineService().getStoresMap(storeIds);
        if (mounted) {
          setState(() {
            _recommendations = recs;
            _storesMap.addAll(stores);
          });
        }
      }
    } finally {
      if (mounted) setState(() => _loadingRecs = false);
    }
  }

  Future<void> _search() async {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _loading = true;
      _searched = true;
      _aiSuggestion = null;
    });

    try {
      final results = await MedicineService().getNearbyMedicines(
          lat: _lat, lng: _lng, nameQuery: q);

      if (results.isNotEmpty) {
        final storeIds = results.map((m) => m.storeId).toSet().toList();
        final stores = await MedicineService().getStoresMap(storeIds);
        if (mounted) setState(() => _storesMap.addAll(stores));
      }

      setState(() {
        _results = results;
        _loading = false;
      });

      if (widget.user != null && results.isNotEmpty) {
        setState(() => _aiLoading = true);
        final suggestion = await GroqService().helpFindMedicine(
          query: q, user: widget.user!, nearbyMedicines: results);
        if (mounted) {
          setState(() {
            _aiSuggestion = suggestion;
            _aiLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Find Medicine',
                            style: AppTheme.headingLarge),
                          Text('Search medicines near Toba Tek Singh',
                            style: AppTheme.bodySmall),
                        ],
                      ),
                    ),
                    if (widget.user != null)
                      NeonBadge(
                        label: widget.user!.name.split(' ').first,
                        color: AppTheme.primary,
                        icon: Icons.person_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search bar
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppTheme.bgElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: TextField(
                          controller: _searchCtrl,
                          style: AppTheme.body,
                          cursorColor: AppTheme.primary,
                          onSubmitted: (_) => _search(),
                          decoration: InputDecoration(
                            hintText: 'Paracetamol, Cough syrup...',
                            hintStyle: AppTheme.bodySmall,
                            prefixIcon: const Icon(Icons.search_rounded,
                              color: AppTheme.textMuted, size: 20),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _search,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.search_rounded,
                          color: Colors.black, size: 22),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),

          // Results
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary))
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // AI suggestion
                      if (_aiLoading)
                        _AiLoadingChip()
                      else if (_aiSuggestion != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AiResponseCard(response: _aiSuggestion!),
                        ),

                      // Search results
                      if (_searched) ...[
                        SectionHeader(
                          title: _results.isEmpty
                              ? 'No results'
                              : '${_results.length} matches',
                          subtitle: _results.isEmpty
                              ? 'Try a different search or scan the barcode'
                              : null,
                          accentColor: AppTheme.primary,
                        ),
                        const SizedBox(height: 12),
                        ..._results.map((m) {
                          final store = _storesMap[m.storeId];
                          final hasAlert = widget.user != null &&
                              m.checkAllergiesFor(widget.user!.allergies).isNotEmpty;
                          return MedicineCard(
                            name: m.name,
                            genericName: m.genericName,
                            manufacturer: m.manufacturer,
                            price: m.price,
                            storeName: store?.storeName,
                            address: store?.address,
                            phone: store?.phone,
                            hasAllergyAlert: hasAlert,
                            onTap: () => Navigator.pushNamed(
                              context, '/user/medicine-detail',
                              arguments: {
                                'medicine': m,
                                'user': widget.user,
                              },
                            ),
                          );
                        }),
                      ] else if (!_loadingRecs &&
                          _recommendations.isNotEmpty) ...[
                        SectionHeader(
                          title: 'Recommended for You',
                          subtitle: 'Based on your health profile',
                          accentColor: AppTheme.secondary,
                        ),
                        const SizedBox(height: 12),
                        ..._recommendations.map((m) {
                          final store = _storesMap[m.storeId];
                          final hasAlert = widget.user != null &&
                              m.checkAllergiesFor(widget.user!.allergies).isNotEmpty;
                          return MedicineCard(
                            name: m.name,
                            genericName: m.genericName,
                            manufacturer: m.manufacturer,
                            price: m.price,
                            storeName: store?.storeName,
                            address: store?.address,
                            phone: store?.phone,
                            hasAllergyAlert: hasAlert,
                            onTap: () => Navigator.pushNamed(
                              context, '/user/medicine-detail',
                              arguments: {
                                'medicine': m,
                                'user': widget.user,
                              },
                            ),
                          );
                        }),
                      ] else if (!_searched && _recommendations.isEmpty) ...[
                        const SizedBox(height: 60),
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: AppTheme.bgElevated,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: const Icon(Icons.medication_rounded,
                                  size: 40, color: AppTheme.textMuted),
                              ),
                              const SizedBox(height: 16),
                              Text('Search for medicines',
                                style: AppTheme.headingSmall),
                              const SizedBox(height: 6),
                              Text(
                                'Type a medicine name above to\nfind it near you',
                                style: AppTheme.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AiLoadingChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgElevated,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color: AppTheme.primary.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Text('AI is analyzing...',
            style: AppTheme.bodySmall.copyWith(color: AppTheme.primary)),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 2 – Scan Medicine (UPGRADED SCANNER)
// ─────────────────────────────────────────────────────────────────────────────
class _ScanMedicineTab extends StatefulWidget {
  final UserModel? user;
  const _ScanMedicineTab({this.user});

  @override
  State<_ScanMedicineTab> createState() => _ScanMedicineTabState();
}

class _ScanMedicineTabState extends State<_ScanMedicineTab>
    with SingleTickerProviderStateMixin {
  final MobileScannerController _ctrl = MobileScannerController(
    formats: [BarcodeFormat.all],
  );
  bool _scanned = false;
  bool _loading = false;
  ScanResultModel? _result;
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) async {
    final barcode = BarcodeService().extractBarcode(capture);
    if (barcode != null && !_scanned) {
      _processBarcode(barcode);
    }
  }

  void _showManualEntry() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: Text('Manual Barcode Entry', style: AppTheme.headingSmall),
        content: TextField(
          controller: ctrl,
          style: AppTheme.body,
          decoration: const InputDecoration(
            hintText: 'Enter barcode number...',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: AppTheme.bodySmall),
          ),
          GradientButton(
            label: 'Lookup',
            onTap: () {
              final b = ctrl.text.trim();
              if (b.isNotEmpty) {
                Navigator.pop(context);
                _processBarcode(b);
              }
            },
          ),
        ],
      ),
    );
  }

  void _processBarcode(String barcode) async {
    setState(() {
      _scanned = true;
      _loading = true;
    });
    _ctrl.stop();

    try {
      MedicineModel? storeMatch =
          await MedicineService().getMedicineByBarcode(barcode);

      String aiResponse;
      List<String> allergyMatches = [];

      if (storeMatch != null && widget.user != null) {
        allergyMatches =
            storeMatch.checkAllergiesFor(widget.user!.allergies);
        aiResponse = await GroqService().explainMedicine(
          medicine: storeMatch, user: widget.user!);
      } else {
        final rawData = await BarcodeService().lookupBarcode(barcode);
        aiResponse = widget.user != null
            ? await GroqService().explainMedicineFromBarcode(
                barcode: barcode, fdaData: rawData, user: widget.user!)
            : 'Sign in to get personalized AI analysis.';
      }

      if (mounted) {
        setState(() {
          _result = ScanResultModel(
            barcode: barcode,
            medicine: storeMatch,
            aiResponse: aiResponse,
            allergyMatches: allergyMatches,
            foundInStore: storeMatch != null,
            storeId: storeMatch?.storeId,
            scannedAt: DateTime.now(),
          );
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'),
            backgroundColor: AppTheme.danger));
      }
    }
  }

  void _rescan() {
    setState(() {
      _scanned = false;
      _result = null;
      _loading = false;
    });
    _ctrl.start();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Header bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Scan Medicine', style: AppTheme.headingLarge),
                      Text('Point camera at any barcode',
                        style: AppTheme.bodySmall),
                    ],
                  ),
                ),
                if (_scanned)
                  GestureDetector(
                    onTap: _rescan,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.bgElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.refresh_rounded,
                            color: AppTheme.primary, size: 16),
                          const SizedBox(width: 6),
                          Text('Rescan',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Scanner viewport / scanned barcode display
          if (!_scanned) ...[
            // Live scanner with animated frame
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ScanFrame(
                color: AppTheme.primary,
                active: true,
                child: SizedBox(
                  height: 260,
                  child: MobileScanner(
                    controller: _ctrl,
                    onDetect: _onDetect,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Flash and flip controls
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ScannerControl(
                  icon: Icons.flash_on_rounded,
                  label: 'Flash',
                  onTap: () => _ctrl.toggleTorch(),
                ),
                const SizedBox(width: 16),
                _ScannerControl(
                  icon: Icons.flip_camera_ios_rounded,
                  label: 'Flip',
                  onTap: () => _ctrl.switchCamera(),
                ),
                const SizedBox(width: 16),
                _ScannerControl(
                  icon: Icons.keyboard_rounded,
                  label: 'Manual',
                  onTap: _showManualEntry,
                ),
              ],
            ),
          ] else ...[
            // Scanned result pill
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgElevated,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppTheme.primary.withOpacity(0.3), width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.qr_code_rounded,
                      color: Colors.black, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Barcode captured',
                          style: AppTheme.label.copyWith(
                            color: AppTheme.primary, fontSize: 11)),
                        Text(_result?.barcode ?? '...',
                          style: AppTheme.mono,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  NeonBadge(
                    label: _result?.foundInStore == true
                        ? 'In stock'
                        : 'Online lookup',
                    color: _result?.foundInStore == true
                        ? AppTheme.success
                        : AppTheme.secondary,
                    small: true,
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Content area
          Expanded(
            child: _loading
                ? _LoadingAnalysis()
                : _result == null
                    ? _ScanPrompt()
                    : _buildScanResult(),
          ),
        ],
      ),
    );
  }

  Widget _buildScanResult() {
    final r = _result!;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      children: [
        // Allergy alert banner
        if (r.hasAllergyWarning) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.dangerGradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.danger.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(Icons.warning_rounded,
                  color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('⚠️ Allergy Alert',
                        style: AppTheme.headingSmall
                            .copyWith(color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(
                        'Contains: ${r.allergyMatches.join(', ')}',
                        style: AppTheme.bodySmall
                            .copyWith(color: Colors.white70)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Availability chips
        if (r.foundInStore && r.medicine != null) ...[
          Row(
            children: [
              InfoChip(
                label: 'Available Nearby',
                color: AppTheme.success,
                icon: Icons.store_rounded,
              ),
              const SizedBox(width: 8),
              InfoChip(
                label: 'PKR ${r.medicine!.price.toStringAsFixed(0)}',
                color: AppTheme.primary,
                icon: Icons.payments_outlined,
              ),
              if (r.medicine!.requiresPrescription) ...[
                const SizedBox(width: 8),
                InfoChip(
                  label: 'Rx Required',
                  color: AppTheme.warning,
                  icon: Icons.receipt_long_rounded,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
        ],

        // AI response card
        AiResponseCard(
          response: r.aiResponse,
          hasAllergyWarning: r.hasAllergyWarning,
        ),
        const SizedBox(height: 20),

        // View full detail button
        if (r.medicine != null)
          GradientButton(
            label: 'View Full Details',
            icon: Icons.info_outline_rounded,
            onTap: () => Navigator.pushNamed(
              context, '/user/medicine-detail',
              arguments: {
                'medicine': r.medicine,
                'user': widget.user,
              },
            ),
          ),
        const SizedBox(height: 20),
      ],
    );
  }
}

class _ScannerControl extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ScannerControl({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.bgElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.textSecondary, size: 18),
            const SizedBox(width: 8),
            Text(label, style: AppTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _LoadingAnalysis extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.35),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: const Icon(Icons.auto_awesome_rounded,
              color: Colors.black, size: 32),
          ),
          const SizedBox(height: 20),
          Text('Analyzing medicine...', style: AppTheme.headingSmall),
          const SizedBox(height: 6),
          Text('AI is checking ingredients & your allergies',
            style: AppTheme.bodySmall),
          const SizedBox(height: 24),
          SizedBox(
            width: 120,
            child: LinearProgressIndicator(
              backgroundColor: AppTheme.bgElevated,
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanPrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppTheme.bgElevated,
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppTheme.primary.withOpacity(0.2), width: 1),
              ),
              child: const Icon(Icons.qr_code_scanner_rounded,
                size: 48, color: AppTheme.primary),
            ),
            const SizedBox(height: 20),
            Text('Ready to scan', style: AppTheme.headingSmall),
            const SizedBox(height: 8),
            Text(
              'Point your camera at any medicine barcode or QR code. AI will instantly explain its uses and check against your allergy profile.',
              style: AppTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NeonBadge(label: 'Barcode', color: AppTheme.primary,
                  icon: Icons.qr_code_rounded, small: true),
                const SizedBox(width: 8),
                NeonBadge(label: 'QR Code', color: AppTheme.secondary,
                  icon: Icons.qr_code_2_rounded, small: true),
                const SizedBox(width: 8),
                NeonBadge(label: 'OpenFDA', color: AppTheme.purple,
                  icon: Icons.cloud_rounded, small: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tab 3 – Profile
// ─────────────────────────────────────────────────────────────────────────────
class _ProfileTab extends StatelessWidget {
  final UserModel? user;
  final VoidCallback onUpdated;

  const _ProfileTab({this.user, required this.onUpdated});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Text('My Profile', style: AppTheme.headingLarge),
              const Spacer(),
              GestureDetector(
                onTap: () async {
                  await AuthService().signOut();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, '/');
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.bgElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: const Icon(Icons.logout_rounded,
                    color: AppTheme.danger, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (user == null)
            const Center(
              child: CircularProgressIndicator(color: AppTheme.primary))
          else ...[
            // Avatar card
            GlassCard(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        user!.name.isNotEmpty
                            ? user!.name[0].toUpperCase()
                            : '?',
                        style: AppTheme.display.copyWith(
                          color: Colors.black, fontSize: 28),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user!.name, style: AppTheme.headingSmall),
                        const SizedBox(height: 4),
                        Text(user!.email, style: AppTheme.bodySmall),
                        const SizedBox(height: 8),
                        NeonBadge(
                          label: 'Patient',
                          color: AppTheme.primary,
                          icon: Icons.person_rounded,
                          small: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Health summary
            GlassCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(
                    title: 'Health Summary',
                    accentColor: AppTheme.primary,
                  ),
                  const SizedBox(height: 16),
                  _ProfileRow(
                    icon: Icons.cake_outlined,
                    label: 'Age',
                    value: user!.age?.toString() ?? 'Not set',
                  ),
                  _divider(),
                  _ProfileRow(
                    icon: Icons.wc_rounded,
                    label: 'Gender',
                    value: user!.gender ?? 'Not set',
                  ),
                  _divider(),
                  _ProfileRow(
                    icon: Icons.bloodtype_rounded,
                    label: 'Blood Group',
                    value: user!.bloodGroup ?? 'Not set',
                    valueColor: AppTheme.danger,
                  ),
                  if (user!.diseases.isNotEmpty) ...[
                    _divider(),
                    _TagRow(
                      icon: Icons.medical_information_outlined,
                      label: 'Conditions',
                      tags: user!.diseases,
                      color: AppTheme.warning,
                    ),
                  ],
                  if (user!.allergies.isNotEmpty) ...[
                    _divider(),
                    _TagRow(
                      icon: Icons.warning_amber_rounded,
                      label: 'Allergies',
                      tags: user!.allergies,
                      color: AppTheme.danger,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            GradientButton(
              label: 'Medication Adherence History',
              onTap: () => Navigator.pushNamed(context, '/user/history'),
              colors: [AppTheme.primary, AppTheme.secondary],
              icon: Icons.history_rounded,
            ),
            const SizedBox(height: 12),
            GradientButton(
              label: 'Edit Profile',
              onTap: () => Navigator.pushNamed(
                context, '/user/profile-setup'),
              outlined: true,
              colors: [AppTheme.primary, AppTheme.secondary],
              icon: Icons.edit_outlined,
            ),
          ],
        ],
      ),
    );
  }

  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: Divider(height: 1, color: AppTheme.border),
  );
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textMuted, size: 18),
        const SizedBox(width: 12),
        Text(label, style: AppTheme.bodySmall),
        const Spacer(),
        Text(value,
          style: AppTheme.labelLarge.copyWith(
            color: valueColor ?? AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _TagRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<String> tags;
  final Color color;

  const _TagRow({
    required this.icon,
    required this.label,
    required this.tags,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 12),
            Text(label, style: AppTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: tags
              .map((t) => NeonBadge(label: t, color: color, small: true))
              .toList(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Medicine Detail Screen
// ─────────────────────────────────────────────────────────────────────────────
class MedicineDetailScreen extends StatefulWidget {
  final MedicineModel medicine;
  final UserModel? user;

  const MedicineDetailScreen({
    super.key,
    required this.medicine,
    this.user,
  });

  @override
  State<MedicineDetailScreen> createState() => _MedicineDetailScreenState();
}

class _MedicineDetailScreenState extends State<MedicineDetailScreen> {
  String? _aiResponse;
  bool _aiLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAi();
  }

  Future<void> _fetchAi() async {
    if (widget.user == null) {
      setState(() { _aiResponse = null; _aiLoading = false; });
      return;
    }
    try {
      final res = await GroqService().explainMedicine(
        medicine: widget.medicine, user: widget.user!);
      if (mounted) setState(() { _aiResponse = res; _aiLoading = false; });
    } catch (_) {
      if (mounted) setState(() => _aiLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.medicine;
    final allergyMatches = widget.user != null
        ? m.checkAllergiesFor(widget.user!.allergies)
        : <String>[];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.bgGradient),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: const Icon(Icons.arrow_back_rounded,
                          color: AppTheme.textPrimary, size: 20),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(m.name,
                        style: AppTheme.headingMedium,
                        overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  children: [
                    // Hero card
                    GlassCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.primaryGradient,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.medication_rounded,
                                  color: Colors.black, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(m.name, style: AppTheme.headingSmall),
                                    if (m.genericName != null)
                                      Text(m.genericName!,
                                        style: AppTheme.bodySmall),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (m.manufacturer != null)
                                NeonBadge(
                                  label: m.manufacturer!,
                                  color: AppTheme.secondary,
                                  icon: Icons.factory_outlined,
                                ),
                              if (m.category != null)
                                NeonBadge(
                                  label: m.category!,
                                  color: AppTheme.purple,
                                  icon: Icons.category_outlined,
                                ),
                              if (m.requiresPrescription)
                                NeonBadge(
                                  label: 'Rx Required',
                                  color: AppTheme.warning,
                                  icon: Icons.receipt_long_rounded,
                                ),
                              NeonBadge(
                                label: 'PKR ${m.price.toStringAsFixed(0)}',
                                color: AppTheme.primary,
                                icon: Icons.payments_outlined,
                              ),
                              NeonBadge(
                                label: 'Stock: ${m.stockQuantity}',
                                color: m.stockQuantity > 5
                                    ? AppTheme.success
                                    : AppTheme.danger,
                                icon: Icons.inventory_2_outlined,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Allergy alert
                    if (allergyMatches.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: AppTheme.dangerGradient,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_rounded,
                              color: Colors.white, size: 24),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Allergy Alert',
                                    style: AppTheme.labelLarge
                                        .copyWith(color: Colors.white)),
                                  Text(
                                    'This medicine contains: ${allergyMatches.join(', ')}',
                                    style: AppTheme.bodySmall
                                        .copyWith(color: Colors.white70)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // AI Analysis
                    if (_aiLoading)
                      _LoadingAnalysis()
                    else if (_aiResponse != null) ...[
                      AiResponseCard(
                        response: _aiResponse!,
                        hasAllergyWarning: allergyMatches.isNotEmpty,
                      ),
                      const SizedBox(height: 14),
                    ],

                    // Medicine details
                    if (m.usages.isNotEmpty) ...[
                      _DetailSection(
                        title: 'Uses',
                        icon: Icons.check_circle_outline_rounded,
                        color: AppTheme.success,
                        items: m.usages,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (m.sideEffects.isNotEmpty) ...[
                      _DetailSection(
                        title: 'Side Effects',
                        icon: Icons.info_outline_rounded,
                        color: AppTheme.warning,
                        items: m.sideEffects,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (m.allergenWarnings.isNotEmpty) ...[
                      _DetailSection(
                        title: 'Allergen Warnings',
                        icon: Icons.warning_amber_rounded,
                        color: AppTheme.danger,
                        items: m.allergenWarnings,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (m.dosage != null && m.dosage!.isNotEmpty) ...[
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.medication_liquid_rounded,
                                  color: AppTheme.secondary, size: 18),
                                const SizedBox(width: 8),
                                Text('Dosage',
                                  style: AppTheme.headingSmall
                                      .copyWith(color: AppTheme.secondary)),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(m.dosage!, style: AppTheme.body),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;

  const _DetailSection({
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(title,
                style: AppTheme.headingSmall.copyWith(color: color)),
            ],
          ),
          const SizedBox(height: 10),
          ...items.take(3).map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(top: 8, right: 10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    item.length > 200 ? '${item.substring(0, 200)}...' : item,
                    style: AppTheme.bodySmall,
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

// ─────────────────────────────────────────────────────────────────────────────
// Tab 3 – Reminders & Prescriptions Tab
// ─────────────────────────────────────────────────────────────────────────────
class _RemindersPrescriptionsTab extends StatefulWidget {
  final UserModel? user;
  const _RemindersPrescriptionsTab({this.user});

  @override
  State<_RemindersPrescriptionsTab> createState() => _RemindersPrescriptionsTabState();
}

class _RemindersPrescriptionsTabState extends State<_RemindersPrescriptionsTab> {
  int _subTab = 0; // 0 = Reminders, 1 = Prescriptions
  List<ReminderModel> _reminders = [];
  List<PrescriptionModel> _prescriptions = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant _RemindersPrescriptionsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.user != oldWidget.user) {
      _loadData();
    }
  }

  Future<void> _loadData() async {
    if (widget.user == null) return;
    setState(() => _loading = true);
    try {
      final rems = await ReminderService().getReminders(widget.user!.uid);
      final prescs = await ReminderService().getPrescriptions(widget.user!.uid);
      if (mounted) {
        setState(() {
          _reminders = rems;
          _prescriptions = prescs;
          _loading = false;
        });
      }
    } catch (e) {
      debugPrint("ERROR LOADING DATA: $e");
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  // Add Reminder Dialog
  void _addReminderDialog() {
    final nameCtrl = TextEditingController();
    final dosageCtrl = TextEditingController();
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text('Add Medication Reminder', style: AppTheme.headingMedium),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: nameCtrl,
                  label: 'Medicine Name',
                  hint: 'e.g. Panadol',
                  prefixIcon: Icons.medication_rounded,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: dosageCtrl,
                  label: 'Dosage',
                  hint: 'e.g. 1 Tablet / 10ml',
                  prefixIcon: Icons.straighten_rounded,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Time: ${selectedTime.format(context)}',
                        style: AppTheme.body.copyWith(fontWeight: FontWeight.w600),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.access_time_rounded, size: 18),
                        label: const Text('Pick Time'),
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: selectedTime,
                          );
                          if (t != null) {
                            setDialogState(() => selectedTime = t);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty || widget.user == null) return;
                final hour = selectedTime.hour.toString().padLeft(2, '0');
                final min = selectedTime.minute.toString().padLeft(2, '0');
                final timeStr = '$hour:$min';

                final r = ReminderModel(
                  id: '',
                  userId: widget.user!.uid,
                  medicineName: nameCtrl.text.trim(),
                  dosage: dosageCtrl.text.trim().isEmpty ? '1 Dose' : dosageCtrl.text.trim(),
                  time: timeStr,
                  createdAt: DateTime.now(),
                );

                await ReminderService().addReminder(r);
                Navigator.pop(context);
                _loadData();
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  // Upload/Simulate Prescription Dialog
  void _uploadPrescriptionDialog() {
    final docCtrl = TextEditingController();
    final customTextCtrl = TextEditingController();
    
    // Default Templates
    final templates = [
      {
        'doc': 'Dr. Zafar Ali (General Physician)',
        'text': 'Panadol 500mg - 1 tablet three times a day (08:00, 14:00, 20:00). Rigix 10mg - 1 tablet at night (21:00).'
      },
      {
        'doc': 'Dr. Ayesha Khan (ENT Specialist)',
        'text': 'Arinac - 1 tablet twice a day (08:00, 20:00). Augmentin 625mg - 1 tablet twice a day (08:00, 20:00).'
      },
      {
        'doc': 'Dr. M. Ahmad (Pediatrician)',
        'text': 'Panadol Syrup - 1 spoon at night (20:00).'
      }
    ];

    int selectedTemplateIdx = 0;
    bool isCustom = false;
    bool parsing = false;
    XFile? pickedFile;
    Uint8List? imageBytes;

    showDialog(
      context: context,
      barrierDismissible: !parsing,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          scrollable: true,
          backgroundColor: AppTheme.bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            parsing ? 'Processing Prescription...' : 'Digital Prescription Upload',
            style: AppTheme.headingMedium,
          ),
          content: parsing
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(color: AppTheme.primary),
                    const SizedBox(height: 20),
                    Text(
                      'AI is reading prescription image and extracting dosage schedules...',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upload a prescription image and use AI to extract medication timings:',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 16),
                    
                    // Image picker section
                    if (imageBytes != null) ...[
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                           child: kIsWeb && pickedFile != null
                               ? Image.network(
                                   pickedFile!.path,
                                   height: 160,
                                   width: double.infinity,
                                   fit: BoxFit.cover,
                                   errorBuilder: (context, error, stackTrace) {
                                     return Container(
                                       height: 160,
                                       width: double.infinity,
                                       color: Colors.grey[800],
                                       child: const Icon(Icons.broken_image, color: Colors.white),
                                     );
                                   },
                                 )
                               : Image.memory(
                                   imageBytes!,
                                   height: 160,
                                   width: double.infinity,
                                   fit: BoxFit.cover,
                                   errorBuilder: (context, error, stackTrace) {
                                     return Container(
                                       height: 160,
                                       width: double.infinity,
                                       color: Colors.grey[800],
                                       child: const Icon(Icons.broken_image, color: Colors.white),
                                     );
                                   },
                                 ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () {
                                setDialogState(() {
                                  pickedFile = null;
                                  imageBytes = null;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 18),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ] else ...[
                      // Camera + Gallery options available everywhere when no image is loaded
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                try {
                                  final picker = ImagePicker();
                                  final file = await picker.pickImage(
                                    source: ImageSource.camera,
                                    imageQuality: 80,
                                  );
                                  if (file != null) {
                                    final bytes = await file.readAsBytes();
                                    setDialogState(() {
                                      pickedFile = file;
                                      imageBytes = bytes;
                                    });
                                  }
                                } catch (e) {
                                  debugPrint("Camera access error: $e");
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Camera access not supported or blocked by browser. Please use "Upload Image" instead!'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppTheme.bg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.camera_alt_rounded, size: 36, color: AppTheme.primary),
                                    const SizedBox(height: 10),
                                    Text('Take Photo', style: AppTheme.labelLarge.copyWith(color: AppTheme.primary, fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Text('Use camera', style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted), textAlign: TextAlign.center),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () async {
                                try {
                                  final picker = ImagePicker();
                                  final file = await picker.pickImage(
                                    source: ImageSource.gallery,
                                    imageQuality: 80,
                                  );
                                  if (file != null) {
                                    final bytes = await file.readAsBytes();
                                    setDialogState(() {
                                      pickedFile = file;
                                      imageBytes = bytes;
                                    });
                                  }
                                } catch (e) {
                                  debugPrint("Gallery access error: $e");
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Failed to load gallery: $e'),
                                      backgroundColor: Colors.redAccent,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppTheme.bg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppTheme.border),
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.photo_library_rounded, size: 36, color: AppTheme.primary),
                                    const SizedBox(height: 10),
                                    Text('Upload Image', style: AppTheme.labelLarge.copyWith(color: AppTheme.primary, fontSize: 13)),
                                    const SizedBox(height: 4),
                                    Text('JPG, PNG, PDF', style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted), textAlign: TextAlign.center),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                    ],

                    // OCR / Text Simulation details or Success Banner
                    if (imageBytes != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.success.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            const Icon(Icons.check_circle_outline_rounded, color: AppTheme.success, size: 28),
                            const SizedBox(height: 10),
                            Text(
                              'Prescription Image Loaded!',
                              style: AppTheme.body.copyWith(fontWeight: FontWeight.bold, color: AppTheme.success),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Click "Process with AI" below. MedMind AI will automatically read the prescription image, extract the doctor\'s name, medicines, dosages, and timings, and set your alarms instantly without manual entry.',
                              style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      Text('SIMULATED AI SCANNING DETAILS', style: AppTheme.label.copyWith(fontSize: 10, color: AppTheme.primary)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: AppTheme.bg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: DropdownButton<int>(
                          value: isCustom ? -1 : selectedTemplateIdx,
                          isExpanded: true,
                          dropdownColor: AppTheme.bgCard,
                          underline: const SizedBox(),
                          items: [
                            ...List.generate(templates.length, (index) {
                              return DropdownMenuItem(
                                value: index,
                                child: Text(
                                  templates[index]['doc']!,
                                  style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600),
                                ),
                              );
                            }),
                            DropdownMenuItem(
                              value: -1,
                              child: Text(
                                'Type Custom OCR Text',
                                style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w600, color: AppTheme.primary),
                              ),
                            )
                          ],
                          onChanged: (val) {
                            if (val == null) return;
                            setDialogState(() {
                              if (val == -1) {
                                isCustom = true;
                              } else {
                                isCustom = false;
                                selectedTemplateIdx = val;
                                docCtrl.text = templates[val]['doc']!;
                              }
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 14),

                      if (isCustom) ...[
                        AppTextField(
                          controller: docCtrl,
                          label: 'Doctor Name',
                          hint: 'e.g. Dr. Ali',
                          prefixIcon: Icons.person_rounded,
                        ),
                        const SizedBox(height: 10),
                        AppTextField(
                          controller: customTextCtrl,
                          label: 'AI Recognized OCR Text',
                          hint: 'Type simulated doctor prescription details here...',
                          maxLines: 4,
                          prefixIcon: Icons.text_snippet_rounded,
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Recognized Prescription Text (AI):',
                                style: AppTheme.bodySmall.copyWith(color: AppTheme.primary, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                templates[selectedTemplateIdx]['text']!,
                                style: AppTheme.bodySmall.copyWith(fontStyle: FontStyle.italic),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
          actions: parsing
              ? null
              : [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () async {
                      if (widget.user == null) return;
                      
                      setDialogState(() => parsing = true);

                      try {
                        String doctor = '';
                        String textContent = '';
                        List<Map<String, String>> list = [];

                        if (imageBytes != null) {
                          // Real Image Upload -> Run Multimodal Vision AI!
                          final visionResult = await ReminderService().parsePrescriptionBytes(imageBytes!);
                          doctor = visionResult['doctorName'] ?? 'Prescribed Doctor';
                          list = visionResult['medications'] ?? [];
                          
                          // Generate text notes/summary of extracted items
                          textContent = "Prescription parsed from uploaded image:\n" + 
                            list.map((m) => "- ${m['medicineName']} (${m['dosage']}) at ${m['time']}").join("\n");
                        } else {
                          // Simulation Template / Custom Text
                          doctor = isCustom ? docCtrl.text.trim() : templates[selectedTemplateIdx]['doc']!;
                          textContent = isCustom ? customTextCtrl.text.trim() : templates[selectedTemplateIdx]['text']!;
                          if (textContent.isEmpty) return;
                          
                          list = await ReminderService().parsePrescriptionText(textContent);
                        }

                        // Add prescription record
                        final presc = PrescriptionModel(
                          id: '',
                          userId: widget.user!.uid,
                          doctorName: doctor.isEmpty ? 'Unknown Doctor' : doctor,
                          date: DateTime.now().toLocal().toString().substring(0, 16),
                          notes: textContent,
                          imageUrl: pickedFile != null ? pickedFile!.name : 'assets/images/prescription_placeholder.png',
                          createdAt: DateTime.now(),
                        );
                        await ReminderService().addPrescription(presc);

                        // Auto generate reminders
                        for (var item in list) {
                          final r = ReminderModel(
                            id: '',
                            userId: widget.user!.uid,
                            medicineName: item['medicineName'] ?? 'Prescribed Drug',
                            dosage: item['dosage'] ?? '1 Dose',
                            time: item['time'] ?? '08:00',
                            createdAt: DateTime.now(),
                          );
                          await ReminderService().addReminder(r);
                        }

                        Navigator.pop(context);
                        _loadData();
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Prescription processed! Generated ${list.length} reminders.'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      } catch (e) {
                        debugPrint('ERROR PROCESSING PRESCRIPTION: $e');
                        setDialogState(() => parsing = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to process prescription: $e'),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                      }
                    },
                    child: const Text('Process with AI', style: TextStyle(color: Colors.white)),
                  ),
                ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.user == null) {
      return const Center(child: Text('Please log in to manage reminders'));
    }

    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        backgroundColor: AppTheme.bgCard,
        elevation: 0,
        title: Text('Reminders & Prescriptions', style: AppTheme.headingMedium),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded, color: AppTheme.primary),
            tooltip: 'Adherence History',
            onPressed: () => Navigator.pushNamed(context, '/user/history'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Sub tabs Selector
          Container(
            color: AppTheme.bgCard,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _subTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _subTab == 0 ? AppTheme.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Reminders (${_reminders.length})',
                        textAlign: TextAlign.center,
                        style: AppTheme.body.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _subTab == 0 ? Colors.white : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _subTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _subTab == 1 ? AppTheme.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Prescriptions (${_prescriptions.length})',
                        textAlign: TextAlign.center,
                        style: AppTheme.body.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _subTab == 1 ? Colors.white : AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primary))
                : _subTab == 0
                    ? _buildRemindersList()
                    : _buildPrescriptionsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        onPressed: _subTab == 0 ? _addReminderDialog : _uploadPrescriptionDialog,
        icon: Icon(_subTab == 0 ? Icons.add_alarm_rounded : Icons.cloud_upload_rounded, color: Colors.white),
        label: Text(_subTab == 0 ? 'Add Reminder' : 'Upload Prescription', style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildRemindersList() {
    if (_reminders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_none_rounded, size: 64, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text('No Reminders Set', style: AppTheme.headingSmall),
            const SizedBox(height: 8),
            Text(
              'Add manual reminders or upload prescription\nto auto-generate timers.',
              style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _reminders.length,
      itemBuilder: (context, index) {
        final r = _reminders[index];
        return Card(
          color: AppTheme.bgCard,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppTheme.border),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: r.isActive ? AppTheme.primary.withOpacity(0.1) : AppTheme.bg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.access_time_filled_rounded,
                    color: r.isActive ? AppTheme.primary : AppTheme.textMuted,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.medicineName,
                        style: AppTheme.body.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dosage: ${r.dosage}  •  Scheduled: ${_formatTimeAMPM(r.time)}',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: r.isActive,
                  activeColor: AppTheme.primary,
                  onChanged: (val) async {
                    await ReminderService().toggleReminder(r.id, val);
                    _loadData();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger),
                  onPressed: () async {
                    await ReminderService().deleteReminder(r.id);
                    _loadData();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrescriptionsList() {
    if (_prescriptions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.text_snippet_outlined, size: 64, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            Text('No Prescriptions Uploaded', style: AppTheme.headingSmall),
            const SizedBox(height: 8),
            Text(
              'Upload your prescription to auto-extract dosage.',
              style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _prescriptions.length,
      itemBuilder: (context, index) {
        final p = _prescriptions[index];
        return Card(
          color: AppTheme.bgCard,
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: AppTheme.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.description_rounded, color: AppTheme.primary, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          p.doctorName ?? 'Unknown Doctor',
                          style: AppTheme.body.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Text(
                      p.date ?? '',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  p.notes ?? '',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.danger, size: 18),
                    label: const Text('Delete', style: TextStyle(color: AppTheme.danger)),
                    onPressed: () async {
                      await ReminderService().deletePrescription(p.id);
                      _loadData();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _formatTimeAMPM(String time24) {
  try {
    final parts = time24.split(':');
    if (parts.length != 2) return time24;
    int hour = int.parse(parts[0]);
    final min = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    if (hour == 0) hour = 12;
    else if (hour > 12) hour -= 12;
    return '${hour.toString().padLeft(2, '0')}:$min $period';
  } catch (_) {
    return time24;
  }
}
