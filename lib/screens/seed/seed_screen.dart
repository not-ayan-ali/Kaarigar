import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../seeds/seed_data.dart';
import '../../constants/app_theme.dart';

class SeedScreen extends StatefulWidget {
  const SeedScreen({super.key});

  @override
  State<SeedScreen> createState() => _SeedScreenState();
}

class _SeedScreenState extends State<SeedScreen> {
  bool _seeding = false;
  String _result = '';

  Future<void> _seed() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _seeding = true;
      _result = l10n.seedingDatabase;
    });
    try {
      await SeedData.seedDatabase(FirebaseFirestore.instance);
      if (!mounted) return;
      setState(() {
        _seeding = false;
        _result = l10n.seedSuccess;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _seeding = false;
        final msg = e.toString();
      if (msg.contains('permission') || msg.contains('PERMISSION_DENIED')) {
        _result = l10n.seedPermissionDenied;
      } else {
        _result = 'Error: $e';
      }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.seedDemoData)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.storage,
                    size: 48, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.seedDatabase,
                style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.seedDescription,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 14, color: context.onSurfaceVariant),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_result.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: _result.startsWith('Error')
                        ? AppColors.error.withValues(alpha: 0.1)
                        : AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(_result,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _result.startsWith('Error')
                            ? AppColors.error
                            : AppColors.success,
                        fontWeight: FontWeight.w500,
                      )),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _seeding ? null : _seed,
                  icon: _seeding
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.play_arrow),
                  label: Text(_seeding ? l10n.seeding : l10n.seedDatabaseBtn),
                ),
              ),
              const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l10n.back),
              ),
            ],
          ),
        ),
      ),
    );
  }
}