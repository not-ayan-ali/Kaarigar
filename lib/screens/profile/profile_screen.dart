import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import 'package:handymatch/services/auth_service.dart';
import 'package:handymatch/services/firestore_service.dart';
import 'package:handymatch/services/theme_service.dart';
import 'package:handymatch/services/locale_service.dart';
import 'package:handymatch/constants/app_theme.dart';
import '../onboarding/onboarding_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  final String uid;
  final String role;
  const ProfileScreen({super.key, required this.uid, required this.role});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final firestoreService = FirestoreService();
    final themeService = ThemeService.instance;
    final localeService = LocaleService.instance;
    final isWorker = role == 'worker';
    final authService = AuthService();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            // ── Profile header ───────────────────────────────────────────
            if (isWorker)
              _WorkerProfileHeader(
                  uid: uid,
                  firestoreService: firestoreService,
                  l10n: l10n)
            else
              _CustomerProfileHeader(
                  uid: uid,
                  firestoreService: firestoreService,
                  l10n: l10n),

            const SizedBox(height: AppSpacing.lg),

            // ── Edit Profile ─────────────────────────────────────────────
            _SettingsCard(
              leading: _IconBadge(
                icon: Icons.edit_outlined,
                color: AppColors.primary,
              ),
              title: l10n.editProfile,
              showChevron: true,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        EditProfileScreen(uid: uid, role: role)),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // ── Theme ────────────────────────────────────────────────────
            _ExpandableCard(
              leading: _IconBadge(
                  icon: Icons.palette_outlined, color: AppColors.primary),
              title: l10n.appTheme,
              child: ListenableBuilder(
                listenable: themeService,
                builder: (context, _) => Column(
                  children: [
                    _RadioTile<ThemeMode>(
                      title: l10n.systemDefault,
                      subtitle: l10n.followDeviceTheme,
                      value: ThemeMode.system,
                      groupValue: themeService.themeMode,
                      onChanged: (v) {
                        if (v != null) themeService.setThemeMode(v);
                      },
                    ),
                    _RadioTile<ThemeMode>(
                      title: l10n.light,
                      subtitle: l10n.alwaysUseLightMode,
                      value: ThemeMode.light,
                      groupValue: themeService.themeMode,
                      onChanged: (v) {
                        if (v != null) themeService.setThemeMode(v);
                      },
                    ),
                    _RadioTile<ThemeMode>(
                      title: l10n.dark,
                      subtitle: l10n.alwaysUseDarkMode,
                      value: ThemeMode.dark,
                      groupValue: themeService.themeMode,
                      onChanged: (v) {
                        if (v != null) themeService.setThemeMode(v);
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // ── Language ─────────────────────────────────────────────────
            _ExpandableCard(
              leading: _IconBadge(
                  icon: Icons.language_rounded, color: AppColors.chipTeal),
              title: l10n.language,
              child: ListenableBuilder(
                listenable: localeService,
                builder: (context, _) {
                  final currentLocale =
                      localeService.locale ?? const Locale('en');
                  return Column(
                    children: [
                      _RadioTile<Locale>(
                        title: l10n.english,
                        value: const Locale('en'),
                        groupValue: currentLocale,
                        onChanged: (v) {
                          if (v != null) localeService.setLocale(v);
                        },
                      ),
                      _RadioTile<Locale>(
                        title: l10n.urdu,
                        value: const Locale('ur'),
                        groupValue: currentLocale,
                        onChanged: (v) {
                          if (v != null) localeService.setLocale(v);
                        },
                      ),
                    ],
                  );
                },
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // ── How it works ─────────────────────────────────────────────
            _SettingsCard(
              leading: _IconBadge(
                  icon: Icons.help_outline_rounded,
                  color: AppColors.chipPurple),
              title: l10n.howItWorks,
              showChevron: true,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const OnboardingScreen()),
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // ── Sign out ─────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout_rounded,
                    color: AppColors.error, size: 18),
                onPressed: () =>
                    _confirmSignOut(context, authService, l10n),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                ),
                label: Text(l10n.signOut,
                    style: AppTextStyles.bodyEmph
                        .copyWith(color: AppColors.error)),
              ),
            ),
            SizedBox(
                height:
                    AppSpacing.xl + MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  void _confirmSignOut(
      BuildContext context, AuthService authService, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.signOut),
        content: Text(l10n.signOutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              authService.signOut();
            },
            child: Text(l10n.signOut),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// UI helpers
// ────────────────────────────────────────────────────────────────────────────
class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget leading;
  final String title;
  final bool showChevron;
  final VoidCallback? onTap;
  const _SettingsCard({
    required this.leading,
    required this.title,
    this.showChevron = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: context.divider),
      ),
      child: ListTile(
        leading: leading,
        title: Text(title, style: AppTextStyles.bodyEmph),
        trailing: showChevron
            ? Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
                size: 18,
                color: context.onSurfaceVariant,
              )
            : null,
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
      ),
    );
  }
}

class _ExpandableCard extends StatelessWidget {
  final Widget leading;
  final String title;
  final Widget child;
  const _ExpandableCard({
    required this.leading,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: context.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
            child: Row(
              children: [
                leading,
                const SizedBox(width: AppSpacing.md),
                Text(title, style: AppTextStyles.bodyEmph),
              ],
            ),
          ),
          Divider(height: 1, color: context.divider),
          child,
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }
}

class _RadioTile<T> extends StatelessWidget {
  final String title;
  final String? subtitle;
  final T value;
  final T groupValue;
  final ValueChanged<T?> onChanged;
  const _RadioTile({
    required this.title,
    this.subtitle,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioListTile<T>(
      title: Text(title, style: AppTextStyles.body),
      subtitle: subtitle != null
          ? Text(subtitle!,
              style:
                  AppTextStyles.caption.copyWith(color: context.onSurfaceVariant))
          : null,
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      dense: true,
      activeColor: AppColors.primary,
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Worker profile header
// ────────────────────────────────────────────────────────────────────────────
class _WorkerProfileHeader extends StatelessWidget {
  final String uid;
  final FirestoreService firestoreService;
  final AppLocalizations l10n;
  const _WorkerProfileHeader({
    required this.uid,
    required this.firestoreService,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: firestoreService.getWorkerProfile(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppColors.error),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.couldNotLoadYourProfile,
                    style: AppTextStyles.caption),
              ],
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Text(l10n.workerProfileNotFound),
          );
        }

        final name = data['name'] as String? ?? 'Worker';
        final trade = data['trade'] as String? ?? '';
        final phone = data['phoneNumber'] as String? ?? '';
        final initial = name.isNotEmpty ? name[0].toUpperCase() : 'W';
        final tradeColor = tradeColors[trade] ?? AppColors.primary;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: context.divider),
          ),
          child: Column(
            children: [
              // Avatar
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.12),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      width: 2),
                ),
                child: Center(
                  child: Text(initial,
                      style: AppTextStyles.display.copyWith(
                          color: AppColors.primary, fontSize: 28)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(name, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.xs),
              // Trade pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: tradeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(tradeIcons[trade] ?? Icons.build_rounded,
                        size: 14, color: tradeColor),
                    const SizedBox(width: 5),
                    Text(capitalize(trade),
                        style:
                            AppTextStyles.badge.copyWith(color: tradeColor)),
                  ],
                ),
              ),
              if (phone.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phone_outlined,
                        size: 14, color: context.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(phone,
                        style: AppTextStyles.caption
                            .copyWith(color: context.onSurfaceVariant)),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              // Stats row
              _WorkerStatsRow(
                  uid: uid, firestoreService: firestoreService, l10n: l10n),
            ],
          ),
        );
      },
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Customer profile header
// ────────────────────────────────────────────────────────────────────────────
class _CustomerProfileHeader extends StatelessWidget {
  final String uid;
  final FirestoreService firestoreService;
  final AppLocalizations l10n;
  const _CustomerProfileHeader({
    required this.uid,
    required this.firestoreService,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final email = authService.currentUser?.email ?? 'user@example.com';
    final nameFromEmail = email.split('@').first;
    final displayName = nameFromEmail.isNotEmpty
        ? '${nameFromEmail[0].toUpperCase()}${nameFromEmail.substring(1)}'
        : 'User';

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get(),
      builder: (context, snapshot) {
        final docData =
            snapshot.data?.data() as Map<String, dynamic>?;
        final storedName = docData?['name'] as String?;
        final storedPhone = docData?['phoneNumber'] as String?;
        final name = storedName ?? displayName;
        final phone = storedPhone ?? '';
        final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: context.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: context.divider),
          ),
          child: Column(
            children: [
              // Avatar
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary.withValues(alpha: 0.12),
                  border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      width: 2),
                ),
                child: Center(
                  child: Text(initial,
                      style: AppTextStyles.display.copyWith(
                          color: AppColors.primary, fontSize: 28)),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(name, style: AppTextStyles.heading),
              const SizedBox(height: AppSpacing.xs),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.chipBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_rounded,
                        size: 14, color: AppColors.chipBlue),
                    const SizedBox(width: 5),
                    Text(l10n.customerRole,
                        style: AppTextStyles.badge
                            .copyWith(color: AppColors.chipBlue)),
                  ],
                ),
              ),
              if (phone.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phone_outlined,
                        size: 14, color: context.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(phone,
                        style: AppTextStyles.caption
                            .copyWith(color: context.onSurfaceVariant)),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Worker stats row — 3-cell card row inside the profile header
// ────────────────────────────────────────────────────────────────────────────
class _WorkerStatsRow extends StatelessWidget {
  final String uid;
  final FirestoreService firestoreService;
  final AppLocalizations l10n;
  const _WorkerStatsRow({
    required this.uid,
    required this.firestoreService,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: firestoreService.getWorkerRatingStats(uid),
      builder: (context, ratingSnapshot) {
        final stats = ratingSnapshot.data ?? {'average': 0.0, 'count': 0};
        final avg = (stats['average'] as num).toDouble();
        final reviewCount = stats['count'] as int;

        return StreamBuilder<QuerySnapshot>(
          stream: firestoreService.getCompletedJobsForWorkerStream(uid),
          builder: (context, jobSnapshot) {
            final completedCount =
                jobSnapshot.data?.docs.length ?? 0;

            return Container(
              decoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: context.divider),
              ),
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: _StatCell(
                      icon: Icons.star_rounded,
                      iconColor: AppColors.starActive,
                      value: avg > 0 ? avg.toStringAsFixed(1) : '—',
                      label: 'Rating',
                    ),
                  ),
                  Container(
                      width: 1,
                      height: 40,
                      color: context.divider),
                  Expanded(
                    child: _StatCell(
                      icon: Icons.rate_review_outlined,
                      iconColor: AppColors.chipBlue,
                      value: '$reviewCount',
                      label: reviewCount == 1
                          ? l10n.reviewCount(reviewCount)
                          : l10n.reviewCountPlural(reviewCount),
                    ),
                  ),
                  Container(
                      width: 1,
                      height: 40,
                      color: context.divider),
                  Expanded(
                    child: _StatCell(
                      icon: Icons.check_circle_rounded,
                      iconColor: AppColors.chipGreen,
                      value: '$completedCount',
                      label: completedCount == 1
                          ? l10n.jobsCompleted(completedCount)
                          : l10n.jobsCompletedPlural(completedCount),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatCell extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  const _StatCell({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(height: 3),
        Text(value,
            style: AppTextStyles.statValue.copyWith(fontSize: 16)),
        const SizedBox(height: 2),
        Text(label,
            textAlign: TextAlign.center,
            style: AppTextStyles.label
                .copyWith(color: context.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
            maxLines: 1),
      ],
    );
  }
}
