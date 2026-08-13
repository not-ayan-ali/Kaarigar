import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/firestore_service.dart';
import 'post_job_screen.dart';
import 'waiting_screen.dart';
import '../../constants/app_theme.dart';

class CustomerHomeScreen extends StatelessWidget {
  final String uid;
  const CustomerHomeScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────────
          _HomeHeader(l10n: l10n),
          // ── Job list ──────────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firestoreService.getCustomerJobsStream(uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildSkeletonLoader(context);
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: AppColors.error),
                        const SizedBox(height: AppSpacing.md),
                        Text(l10n.errorLoadingJobs('${snapshot.error}'),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.caption
                                .copyWith(color: context.onSurfaceVariant)),
                      ],
                    ),
                  );
                }
                final jobs = snapshot.data?.docs ?? [];
                final displayedJobs = jobs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final status = data['status'] as String? ?? '';
                  return status == 'open' || status == 'accepted';
                }).toList();

                if (displayedJobs.isEmpty) {
                  return _buildEmptyState(context, l10n);
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
                  itemCount: displayedJobs.length,
                  itemBuilder: (context, index) {
                    final doc = displayedJobs[index];
                    return _AnimatedJobCard(
                      index: index,
                      child: _CustomerJobCard(
                        uid: uid,
                        doc: doc,
                        firestoreService: firestoreService,
                        l10n: l10n,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          // ── Post Job CTA ──────────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
            decoration: BoxDecoration(
              color: context.surface,
              border: Border(top: BorderSide(color: context.divider)),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => PostJobScreen(uid: uid)),
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l10n.postANewJob,
                      style: AppTextStyles.bodyEmph
                          .copyWith(color: Colors.white)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonLoader(BuildContext context) {
    final skeletonColor = context.isDark
        ? AppColors.darkSkeleton
        : AppColors.skeleton;
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: context.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: context.divider),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SkeletonBox(width: 90, height: 26, color: skeletonColor),
                  _SkeletonBox(width: 70, height: 26, color: skeletonColor),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _SkeletonBox(
                  width: double.infinity, height: 16, color: skeletonColor),
              const SizedBox(height: AppSpacing.sm),
              _SkeletonBox(width: 120, height: 14, color: skeletonColor),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.work_outline_rounded,
                size: 48, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.noActiveJobs, style: AppTextStyles.subheading),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.tapToPostJob,
            style: AppTextStyles.caption.copyWith(color: context.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Header widget
// ────────────────────────────────────────────────────────────────────────────
class _HomeHeader extends StatelessWidget {
  final AppLocalizations l10n;
  const _HomeHeader({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
        child: Row(
          children: [
            Text('My Jobs', style: AppTextStyles.heading),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text('Active',
                  style: AppTextStyles.badge
                      .copyWith(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Animated list entry wrapper
// ────────────────────────────────────────────────────────────────────────────
class _AnimatedJobCard extends StatefulWidget {
  final int index;
  final Widget child;
  const _AnimatedJobCard({required this.index, required this.child});

  @override
  State<_AnimatedJobCard> createState() => _AnimatedJobCardState();
}

class _AnimatedJobCardState extends State<_AnimatedJobCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));

    Future.delayed(Duration(milliseconds: widget.index * 60), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Customer job card — flat dashboard widget style
// ────────────────────────────────────────────────────────────────────────────
class _CustomerJobCard extends StatelessWidget {
  final String uid;
  final QueryDocumentSnapshot doc;
  final FirestoreService firestoreService;
  final AppLocalizations l10n;
  const _CustomerJobCard({
    required this.uid,
    required this.doc,
    required this.firestoreService,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final data = doc.data() as Map<String, dynamic>;
    final jobId = doc.id;
    final status = data['status'] as String? ?? '';
    final trade = data['trade'] as String? ?? '';
    final description = data['description'] as String? ?? '';
    final urgency = data['urgency'] as String? ?? '';
    final price = (data['price'] as num?)?.toDouble();

    final statusColor = statusColorMap[status] ?? AppColors.primary;
    final tradeColor = tradeColors[trade] ?? AppColors.primary;

    String statusLabel = status == 'completed'
        ? l10n.completed
        : status == 'accepted'
            ? l10n.inProgress
            : l10n.open;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: context.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top row: trade pill + status pill ─────────────────────────
          Row(
            children: [
              _Pill(
                icon: tradeIcons[trade] ?? Icons.build_rounded,
                label: capitalize(trade),
                color: tradeColor,
              ),
              const Spacer(),
              _Pill(
                label: statusLabel,
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // ── Description ───────────────────────────────────────────────
          Text(description, style: AppTextStyles.bodyEmph),
          const SizedBox(height: AppSpacing.sm),
          // ── Meta row: urgency + price ──────────────────────────────────
          Row(
            children: [
              Icon(
                urgency == 'Now'
                    ? Icons.flash_on_rounded
                    : Icons.schedule_rounded,
                size: 15,
                color: urgency == 'Now'
                    ? AppColors.chipOrange
                    : context.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(urgency,
                  style: AppTextStyles.caption
                      .copyWith(color: context.onSurfaceVariant)),
              if (price != null && price > 0) ...{
                const SizedBox(width: AppSpacing.md),
                Icon(Icons.payments_outlined,
                    size: 15, color: context.onSurfaceVariant),
                const SizedBox(width: 4),
                Text('Rs. ${price.toStringAsFixed(0)}',
                    style: AppTextStyles.caption
                        .copyWith(color: context.onSurfaceVariant)),
              },
            ],
          ),
          // ── Action row ────────────────────────────────────────────────
          if (status == 'open') ...[
            const SizedBox(height: AppSpacing.sm),
            Divider(height: 1, color: context.divider),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(Icons.edit_outlined,
                      size: 18, color: context.onSurfaceVariant),
                  tooltip: 'Edit job',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _showEditJobDialog(
                    context,
                    firestoreService,
                    jobId,
                    data['description'] as String? ?? '',
                    (data['price'] as num?)?.toDouble() ?? 0,
                    data['urgency'] as String? ?? '',
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      size: 18, color: AppColors.error),
                  tooltip: 'Delete job',
                  visualDensity: VisualDensity.compact,
                  onPressed: () =>
                      _confirmDeleteJob(context, firestoreService, jobId),
                ),
              ],
            ),
          ],
          if (status == 'accepted' || status == 'completed') ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(
                  backgroundColor:
                      statusColor.withValues(alpha: 0.12),
                  foregroundColor: statusColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          WaitingScreen(uid: uid, jobId: jobId),
                    ),
                  );
                },
                child: Text(l10n.viewDetails,
                    style: AppTextStyles.badge.copyWith(
                        color: statusColor,
                        fontSize: 13)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Reusable accent pill/chip
// ────────────────────────────────────────────────────────────────────────────
class _Pill extends StatelessWidget {
  final IconData? icon;
  final String label;
  final Color color;
  const _Pill({this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(label, style: AppTextStyles.badge.copyWith(color: color)),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Skeleton box
// ────────────────────────────────────────────────────────────────────────────
class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  const _SkeletonBox(
      {required this.width, required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Edit / Delete dialogs (unchanged logic, restyled)
// ────────────────────────────────────────────────────────────────────────────
Future<void> _showEditJobDialog(
  BuildContext context,
  FirestoreService firestoreService,
  String jobId,
  String currentDescription,
  double currentPrice,
  String currentUrgency,
) {
  final descriptionController =
      TextEditingController(text: currentDescription);
  final priceController =
      TextEditingController(text: currentPrice.toStringAsFixed(0));
  String selectedUrgency = currentUrgency;

  return showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setDialogState) {
        return AlertDialog(
          title: Text('Edit Job', style: AppTextStyles.subheading),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: descriptionController,
                  decoration:
                      const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  decoration:
                      const InputDecoration(labelText: 'Price (Rs.)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                        value: 'Now',
                        label: Text('Now'),
                        icon: Icon(Icons.flash_on_rounded)),
                    ButtonSegment(
                        value: 'Scheduled',
                        label: Text('Scheduled'),
                        icon: Icon(Icons.schedule_rounded)),
                  ],
                  selected: {selectedUrgency},
                  onSelectionChanged: (v) {
                    setDialogState(() => selectedUrgency = v.first);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final desc = descriptionController.text.trim();
                final price =
                    double.tryParse(priceController.text.trim());
                if (desc.isEmpty || price == null || price <= 0) return;
                try {
                  await firestoreService.updateJob(
                    jobId: jobId,
                    description: desc,
                    price: price,
                    urgency: selectedUrgency,
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Job updated')));
                } catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text('Failed to update job: $e')));
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ),
  );
}

Future<void> _confirmDeleteJob(
  BuildContext context,
  FirestoreService firestoreService,
  String jobId,
) {
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Delete Job'),
      content: const Text(
          'Are you sure you want to delete this job? This cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: () async {
            try {
              await firestoreService.deleteJob(jobId);
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Job deleted')));
            } catch (e) {
              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Failed to delete job: $e')));
            }
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}
