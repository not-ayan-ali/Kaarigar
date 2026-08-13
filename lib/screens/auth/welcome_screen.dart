import 'package:flutter/material.dart';
import 'package:handymatch/generated/app_localizations.dart';
import 'auth_screen.dart';
import '../seed/seed_screen.dart';
import '../../constants/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = context.isDark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            children: [
              const Spacer(flex: 2),
              // ── Logo / brand ───────────────────────────────────────────
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: context.divider),
                ),
                child: const Icon(Icons.handshake_rounded,
                    size: 48, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.appTitle,
                style: AppTextStyles.display.copyWith(
                  color: context.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.findTrustedWorkersNearYou,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: context.onSurfaceVariant,
                ),
              ),
              const Spacer(flex: 3),
              // ── CTAs ──────────────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                  icon: const Icon(Icons.person_search_rounded),
                  onPressed: () => _navigateToAuth(context, 'customer'),
                  label: Text(l10n.iNeedAWorker,
                      style: AppTextStyles.bodyEmph.copyWith(color: Colors.white)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                  icon: const Icon(Icons.construction_rounded),
                  onPressed: () => _navigateToAuth(context, 'worker'),
                  label: Text(l10n.iAmAWorker,
                      style: AppTextStyles.bodyEmph
                          .copyWith(color: AppColors.primary)),
                ),
              ),
              const Spacer(flex: 1),
              TextButton.icon(
                icon: Icon(Icons.storage_rounded,
                    size: 15, color: context.onSurfaceVariant),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SeedScreen()),
                  );
                },
                label: Text(l10n.seedDemoData,
                    style:
                        AppTextStyles.caption.copyWith(color: context.onSurfaceVariant)),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToAuth(BuildContext context, String role) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AuthScreen(selectedRole: role)),
    );
  }
}
