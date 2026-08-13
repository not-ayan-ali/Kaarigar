import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import 'package:handymatch/services/firestore_service.dart';
import 'package:handymatch/constants/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  final String uid;
  final String role;
  const EditProfileScreen({super.key, required this.uid, required this.role});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firestoreService = FirestoreService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _priceMinController = TextEditingController();
  final _priceMaxController = TextEditingController();

  String _selectedTrade = 'electrician';
  bool _isLoading = true;
  bool _isSaving = false;
  bool _isWorker = false;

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
    _isWorker = widget.role == 'worker';
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    try {
      if (_isWorker) {
        final data = await _firestoreService.getWorkerProfile(widget.uid);
        if (data != null) {
          _nameController.text = data['name'] as String? ?? '';
          _phoneController.text = data['phoneNumber'] as String? ?? '';
          _selectedTrade = data['trade'] as String? ?? 'electrician';
          final priceMin = (data['priceMin'] as num?)?.toDouble() ?? 0;
          final priceMax = (data['priceMax'] as num?)?.toDouble() ?? 0;
          if (priceMin > 0) _priceMinController.text = priceMin.toStringAsFixed(0);
          if (priceMax > 0) _priceMaxController.text = priceMax.toStringAsFixed(0);
        }
      } else {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(widget.uid)
            .get();
        final data = doc.data();
        if (data != null) {
          _nameController.text = data['name'] as String? ?? '';
          _phoneController.text = data['phoneNumber'] as String? ?? '';
        }
        final email = doc.data()?['email'] as String? ?? '';
        if (_nameController.text.isEmpty && email.isNotEmpty) {
          final nameFromEmail = email.split('@').first;
          _nameController.text = nameFromEmail.isNotEmpty
              ? '${nameFromEmail[0].toUpperCase()}${nameFromEmail.substring(1)}'
              : '';
        }
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final l10n = AppLocalizations.of(context)!;

      if (_isWorker) {
        final data = <String, dynamic>{
          'name': _nameController.text.trim(),
          'phoneNumber': _phoneController.text.trim(),
          'trade': _selectedTrade,
        };
        if (_priceMinController.text.trim().isNotEmpty) {
          data['priceMin'] = double.parse(_priceMinController.text.trim());
        }
        if (_priceMaxController.text.trim().isNotEmpty) {
          data['priceMax'] = double.parse(_priceMaxController.text.trim());
        }
        await _firestoreService.updateWorkerProfile(widget.uid, data);
      } else {
        await _firestoreService.updateUserProfile(widget.uid, {
          'name': _nameController.text.trim(),
          'phoneNumber': _phoneController.text.trim(),
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileUpdated)),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.errorText('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _priceMinController.dispose();
    _priceMaxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: l10n.fullName,
                        hintText: l10n.fullNameHint,
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? l10n.enterName : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: l10n.phoneNumber,
                        hintText: l10n.phoneHint,
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? l10n.enterPhone : null,
                    ),
                    if (_isWorker) ...[
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        value: _selectedTrade,
                        decoration: InputDecoration(
                          labelText: l10n.trade,
                          prefixIcon: const Icon(Icons.build_outlined),
                        ),
                        items: _trades.map((t) {
                          return DropdownMenuItem(
                            value: t,
                            child: Row(
                              children: [
                                Icon(tradeIcons[t] ?? Icons.build, size: 20),
                                const SizedBox(width: 8),
                                Text(capitalize(t)),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedTrade = v);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _priceMinController,
                              decoration: InputDecoration(
                                labelText: l10n.priceMin,
                                hintText: l10n.minCharge,
                                prefixIcon: const Icon(Icons.money_outlined),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: TextFormField(
                              controller: _priceMaxController,
                              decoration: InputDecoration(
                                labelText: l10n.priceMax,
                                hintText: l10n.maxCharge,
                                prefixIcon: const Icon(Icons.money_outlined),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isSaving ? null : _save,
                        child: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(l10n.saveChanges),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
