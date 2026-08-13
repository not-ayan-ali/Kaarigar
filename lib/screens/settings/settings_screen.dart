import 'package:flutter/material.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/theme_service.dart';
import '../../services/locale_service.dart';
import '../../constants/app_theme.dart';
import '../onboarding/onboarding_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeService = ThemeService.instance;
    final localeService = LocaleService.instance;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.palette_outlined,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(l10n.appTheme,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ListenableBuilder(
                    listenable: themeService,
                    builder: (context, _) {
                      return Column(
                        children: [
                          RadioListTile<ThemeMode>(
                            title: Text(l10n.systemDefault),
                            subtitle: Text(l10n.followDeviceTheme),
                            value: ThemeMode.system,
                            groupValue: themeService.themeMode,
                            onChanged: (v) { if (v != null) themeService.setThemeMode(v); },
                          ),
                          RadioListTile<ThemeMode>(
                            title: Text(l10n.light),
                            subtitle: Text(l10n.alwaysUseLightMode),
                            value: ThemeMode.light,
                            groupValue: themeService.themeMode,
                            onChanged: (v) { if (v != null) themeService.setThemeMode(v); },
                          ),
                          RadioListTile<ThemeMode>(
                            title: Text(l10n.dark),
                            subtitle: Text(l10n.alwaysUseDarkMode),
                            value: ThemeMode.dark,
                            groupValue: themeService.themeMode,
                            onChanged: (v) { if (v != null) themeService.setThemeMode(v); },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.language,
                            color: AppColors.primary),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Text(l10n.language,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ListenableBuilder(
                    listenable: localeService,
                    builder: (context, _) {
                      final currentLocale = localeService.locale ?? const Locale('en');
                      return Column(
                        children: [
                          RadioListTile<Locale>(
                            title: Text(l10n.english),
                            value: const Locale('en'),
                            groupValue: currentLocale,
                            onChanged: (v) { if (v != null) localeService.setLocale(v); },
                          ),
                          RadioListTile<Locale>(
                            title: Text(l10n.urdu),
                            value: const Locale('ur'),
                            groupValue: currentLocale,
                            onChanged: (v) { if (v != null) localeService.setLocale(v); },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.help_outline, color: AppColors.primary),
              ),
              title: Text(l10n.howItWorks),
              trailing: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const OnboardingScreen(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
