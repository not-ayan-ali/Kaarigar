import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import 'worker_home_screen.dart';
import '../../constants/app_theme.dart';

class WorkerProfileScreen extends StatefulWidget {
  final String uid;
  const WorkerProfileScreen({super.key, required this.uid});

  @override
  State<WorkerProfileScreen> createState() => _WorkerProfileScreenState();
}

class _WorkerProfileScreenState extends State<WorkerProfileScreen> {
  final _authService = AuthService();
  final _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _serviceAreaController = TextEditingController();
  final _priceMinController = TextEditingController();
  final _priceMaxController = TextEditingController();
  final _phoneController = TextEditingController();

  String _selectedTrade = 'electrician';
  bool _isLoading = false;
  Position? _currentPosition;
  bool _locationLoading = true;

  static const _trades = [
    'electrician',
    'plumber',
    'tailor',
    'AC technician',
    'carpenter',
  ];

  @override
  void initState() {
    super.initState();
    _prefillPhone();
    _getLocation();
  }

  void _prefillPhone() {
    final user = _authService.currentUser;
    if (user != null && user.phoneNumber != null) {
      _phoneController.text = user.phoneNumber!;
    }
  }

  Future<void> _getLocation() async {
    setState(() => _locationLoading = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _locationLoading = false);
        return;
      }
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() => _locationLoading = false);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() => _locationLoading = false);
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = position;
        _locationLoading = false;
      });
    } catch (e) {
      setState(() => _locationLoading = false);
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState == null ||
        !_formKey.currentState!.validate()) return;

    if (_currentPosition == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.locationRequiredError)),
        );
      }
      return;
    }

    final double? priceMin = double.tryParse(_priceMinController.text.trim());
    final double? priceMax = double.tryParse(_priceMaxController.text.trim());

    if (priceMin == null || priceMax == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.invalidPriceError)),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _firestoreService.createWorkerProfile(
        uid: widget.uid,
        name: _nameController.text.trim(),
        trade: _selectedTrade,
        serviceArea: _serviceAreaController.text.trim(),
        priceMin: priceMin,
        priceMax: priceMax,
        phoneNumber: _phoneController.text.trim(),
        location: GeoPoint(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
        ),
      );

      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: Text(l10n.profileCreated),
          content: Text(l10n.profileCreatedMessage),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkerHomeScreen(uid: widget.uid),
                  ),
                  (_) => false,
                );
              },
              child: Text(l10n.goToHome),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToSaveProfile('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _serviceAreaController.dispose();
    _priceMinController.dispose();
    _priceMaxController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.createWorkerProfile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.fullName,
                  prefixIcon: const Icon(Icons.person_outline),
                  helperText: l10n.idProofHint,
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? l10n.enterName : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _selectedTrade,
                decoration: InputDecoration(
                  labelText: l10n.trade,
                  prefixIcon: const Icon(Icons.build_outlined),
                ),
                items: _trades
                    .map((t) => DropdownMenuItem(
                          value: t,
                          child: Row(
                            children: [
                              Icon(tradeIcons[t] ?? Icons.build,
                                  size: 20, color: AppColors.primary),
                              const SizedBox(width: 10),
                              Text(capitalize(t)),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedTrade = v);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _serviceAreaController,
                decoration: InputDecoration(
                  labelText: l10n.serviceArea,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  helperText: l10n.serviceAreaHint,
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? l10n.enterServiceArea
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceMinController,
                      decoration: InputDecoration(
                        labelText: l10n.priceMin,
                        prefixText: '\$ ',
                        helperText: l10n.minCharge,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? l10n.requiredField : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextFormField(
                      controller: _priceMaxController,
                      decoration: InputDecoration(
                        labelText: l10n.priceMax,
                        prefixText: '\$ ',
                        helperText: l10n.maxCharge,
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? l10n.requiredField : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: l10n.phoneNumber,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  helperText: l10n.phoneHint,
                ),
                keyboardType: TextInputType.phone,
                validator: (v) => v == null || v.trim().isEmpty
                    ? l10n.enterPhone
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: _locationLoading
                      ? Theme.of(context).colorScheme.surfaceContainerLow
                      : _currentPosition != null
                          ? AppColors.success.withValues(alpha: 0.08)
                          : AppColors.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(
                    color: _locationLoading
                        ? context.divider
                        : _currentPosition != null
                            ? AppColors.success.withValues(alpha: 0.3)
                            : AppColors.error.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    if (_locationLoading)
                      const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else if (_currentPosition != null)
                      const Icon(Icons.check_circle,
                          color: AppColors.success, size: 22)
                    else
                      const Icon(Icons.location_off,
                          color: AppColors.error, size: 22),
                    const SizedBox(width: AppSpacing.sm + 2),
                    Text(
                      _locationLoading
                          ? l10n.fetchingLocation
                          : _currentPosition != null
                              ? l10n.locationAcquired
                              : l10n.locationUnavailable,
                      style: TextStyle(
                        color: _currentPosition != null
                            ? AppColors.success
                            : AppColors.error,
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg + AppSpacing.sm),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Text(l10n.saveProfile),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
