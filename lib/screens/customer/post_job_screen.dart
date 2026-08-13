import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/firestore_service.dart';
import 'waiting_screen.dart';
import '../../constants/app_theme.dart';

class PostJobScreen extends StatefulWidget {
  final String uid;
  final String? initialTrade;
  const PostJobScreen({super.key, required this.uid, this.initialTrade});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  late String _selectedTrade;
  String _urgency = 'Now';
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
    _selectedTrade = widget.initialTrade ?? 'electrician';
    _getLocation();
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
        !_formKey.currentState!.validate()) {
      return;
    }

    if (_currentPosition == null) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.locationRequiredError)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final jobId = await _firestoreService.createJob(
        customerId: widget.uid,
        trade: _selectedTrade,
        description: _descriptionController.text.trim(),
        urgency: _urgency,
        price: double.parse(_priceController.text.trim()),
        location: GeoPoint(
          _currentPosition!.latitude,
          _currentPosition!.longitude,
        ),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => WaitingScreen(uid: widget.uid, jobId: jobId),
        ),
      );
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorText('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.postAJob)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedTrade,
                decoration: InputDecoration(
                  labelText: l10n.selectTrade,
                  prefixIcon: const Icon(Icons.build_outlined),
                  helperText: l10n.whatWorkerNeeded,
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
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: l10n.shortDescription,
                  prefixIcon: const Icon(Icons.description_outlined),
                  helperText: l10n.describeWorkNeeded,
                ),
                maxLines: 3,
                validator: (v) => v == null || v.trim().isEmpty
                    ? l10n.enterDescription
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Price (Rs.)',
                  prefixIcon: Icon(Icons.money_outlined),
                  helperText: 'Set a price for this job',
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter a price';
                  if (double.tryParse(v.trim()) == null ||
                      double.parse(v.trim()) <= 0) {
                    return 'Enter a valid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.urgency,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: context.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                      value: 'Now',
                      label: Text(l10n.now),
                      icon: const Icon(Icons.flash_on)),
                  ButtonSegment(
                      value: 'Scheduled',
                      label: Text(l10n.scheduled),
                      icon: const Icon(Icons.schedule)),
                ],
                selected: {_urgency},
                onSelectionChanged: (v) {
                  setState(() => _urgency = v.first);
                },
              ),
              const SizedBox(height: AppSpacing.md),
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
                    Expanded(
                      child: Text(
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
                      : Text(l10n.postJob),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
