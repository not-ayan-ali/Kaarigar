import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/firestore_service.dart';
import '../chat/chat_screen.dart';
import '../rating/rating_screen.dart';
import 'worker_job_feed_screen.dart';
import '../../constants/app_theme.dart';

class WorkerHomeScreen extends StatelessWidget {
  final String uid;
  const WorkerHomeScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // ── Job feed (expandable top section) ──────────────────────────
          Expanded(flex: 3, child: WorkerJobFeedScreen(uid: uid)),
          // ── My Jobs panel ──────────────────────────────────────────────
          _WorkerJobsPanel(uid: uid),
          // ── Stats card row ─────────────────────────────────────────────
          _WorkerStatsCard(uid: uid),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Stats card row — 3 equal-width widget cards: rating, reviews, jobs
// ────────────────────────────────────────────────────────────────────────────
class _WorkerStatsCard extends StatelessWidget {
  final String uid;
  const _WorkerStatsCard({required this.uid});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final l10n = AppLocalizations.of(context)!;

    return FutureBuilder<Map<String, dynamic>>(
      future: firestoreService.getWorkerRatingStats(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 84);
        }
        if (snapshot.hasError) {
          return Container(
            height: 44,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              children: [
                const Icon(Icons.error_outline,
                    color: AppColors.error, size: 16),
                const SizedBox(width: AppSpacing.sm),
                Text(l10n.couldNotLoadRatings,
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.error)),
              ],
            ),
          );
        }

        final stats = snapshot.data ?? {'average': 0.0, 'count': 0};
        final avg = (stats['average'] as num).toDouble();
        final reviewCount = stats['count'] as int;

        return StreamBuilder<QuerySnapshot>(
          stream: firestoreService.getCompletedJobsForWorkerStream(uid),
          builder: (context, jobSnapshot) {
            final completedCount = jobSnapshot.data?.docs.length ?? 0;

            return SafeArea(
              top: false,
              child: Container(
                decoration: BoxDecoration(
                  color: context.surface,
                  border: Border(top: BorderSide(color: context.divider)),
                ),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatWidget(
                        icon: Icons.star_rounded,
                        iconColor: AppColors.starActive,
                        value: avg > 0 ? avg.toStringAsFixed(1) : '—',
                        label: l10n.noRatingsYet.contains('No')
                            ? 'Rating'
                            : l10n.noRatingsYet,
                      ),
                    ),
                    _VerticalDivider(color: context.divider),
                    Expanded(
                      child: _StatWidget(
                        icon: Icons.rate_review_outlined,
                        iconColor: AppColors.chipBlue,
                        value: '$reviewCount',
                        label: reviewCount == 1
                            ? l10n.reviewCount(reviewCount)
                            : l10n.reviewCountPlural(reviewCount),
                      ),
                    ),
                    _VerticalDivider(color: context.divider),
                    Expanded(
                      child: _StatWidget(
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
              ),
            );
          },
        );
      },
    );
  }
}

class _StatWidget extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;
  const _StatWidget({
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
        Icon(icon, size: 20, color: iconColor),
        const SizedBox(height: 4),
        Text(value,
            style: AppTextStyles.statValue
                .copyWith(color: context.onSurface, fontSize: 18)),
        const SizedBox(height: 2),
        Text(label,
            textAlign: TextAlign.center,
            style: AppTextStyles.label
                .copyWith(color: context.onSurfaceVariant),
            overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

class _VerticalDivider extends StatelessWidget {
  final Color color;
  const _VerticalDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      color: color,
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// My Jobs panel (accepted + completed)
// ────────────────────────────────────────────────────────────────────────────
class _WorkerJobsPanel extends StatelessWidget {
  final String uid;
  const _WorkerJobsPanel({required this.uid});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<QuerySnapshot>(
      stream: firestoreService.getAcceptedJobsForWorkerStream(uid),
      builder: (context, acceptedSnapshot) {
        final acceptedJobs = acceptedSnapshot.data?.docs ?? [];

        return StreamBuilder<QuerySnapshot>(
          stream: firestoreService.getCompletedJobsForWorkerStream(uid),
          builder: (context, completedSnapshot) {
            final completedJobs = completedSnapshot.data?.docs ?? [];

            if (acceptedJobs.isEmpty && completedJobs.isEmpty) {
              return Container(
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.isDark
                      ? AppColors.darkSurfaceVariant
                      : AppColors.surfaceVariant,
                  border: Border.symmetric(
                      horizontal: BorderSide(color: context.divider)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.assignment_outlined,
                        size: 18, color: context.onSurfaceVariant),
                    const SizedBox(width: AppSpacing.sm),
                    Text(l10n.noJobsAcceptedYet,
                        style: AppTextStyles.caption
                            .copyWith(color: context.onSurfaceVariant)),
                  ],
                ),
              );
            }

            return Container(
              constraints: const BoxConstraints(maxHeight: 220),
              decoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.surfaceVariant,
                border: Border.symmetric(
                    horizontal: BorderSide(color: context.divider)),
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm, AppSpacing.xs, AppSpacing.sm, AppSpacing.sm),
                children: [
                  if (acceptedJobs.isNotEmpty) ...[
                    _SectionLabel(
                      icon: Icons.play_circle_rounded,
                      label: l10n.inProgress,
                      color: AppColors.chipGreen,
                    ),
                    ...acceptedJobs.map((doc) =>
                        _JobTile(uid: uid, doc: doc, isCompleted: false)),
                  ],
                  if (completedJobs.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    _SectionLabel(
                      icon: Icons.check_circle_rounded,
                      label: l10n.completed,
                      color: AppColors.statusCompleted,
                    ),
                    ...completedJobs.map((doc) =>
                        _JobTile(uid: uid, doc: doc, isCompleted: true)),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _SectionLabel(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(label,
              style: AppTextStyles.badge.copyWith(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}

class _JobTile extends StatelessWidget {
  final String uid;
  final QueryDocumentSnapshot doc;
  final bool isCompleted;
  const _JobTile(
      {required this.uid, required this.doc, required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final l10n = AppLocalizations.of(context)!;
    final data = doc.data() as Map<String, dynamic>;
    final jobId = doc.id;
    final description = data['description'] as String? ?? '';
    final customerId = data['customerId'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          dense: true,
          leading: Icon(
            isCompleted
                ? Icons.check_circle_outline_rounded
                : Icons.play_circle_outline_rounded,
            color: isCompleted ? AppColors.statusCompleted : AppColors.chipGreen,
            size: 22,
          ),
          title: Text(description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption
                  .copyWith(color: context.onSurface, fontWeight: FontWeight.w500)),
          trailing: isCompleted
              ? FutureBuilder<bool>(
                  future: firestoreService.hasUserRatedJob(jobId, uid),
                  builder: (context, ratedSnapshot) {
                    if (ratedSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2));
                    }
                    if (ratedSnapshot.data == true) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.chipGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(l10n.rated,
                            style: AppTextStyles.badge
                                .copyWith(color: AppColors.chipGreen)),
                      );
                    }
                    return FilledButton.tonal(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RatingScreen(
                              uid: uid,
                              jobId: jobId,
                              ratedUserId: customerId,
                              title: l10n.rate,
                            ),
                          ),
                        );
                      },
                      child: Text(l10n.rate,
                          style: AppTextStyles.badge.copyWith(fontSize: 12)),
                    );
                  },
                )
              : FilledButton.tonal(
                  style: FilledButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => ChatScreen(uid: uid, jobId: jobId)),
                    );
                  },
                  child: Text(l10n.chat,
                      style: AppTextStyles.badge.copyWith(fontSize: 12)),
                ),
        ),
      ),
    );
  }
}
