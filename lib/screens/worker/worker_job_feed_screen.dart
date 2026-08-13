import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/firestore_service.dart';
import '../../constants/app_theme.dart';

class WorkerJobFeedScreen extends StatefulWidget {
  final String uid;
  const WorkerJobFeedScreen({super.key, required this.uid});

  @override
  State<WorkerJobFeedScreen> createState() => _WorkerJobFeedScreenState();
}

class _WorkerJobFeedScreenState extends State<WorkerJobFeedScreen> {
  final _firestoreService = FirestoreService();

  String? _trade;
  GeoPoint? _workerLocation;
  bool _loadingProfile = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final trade = await _firestoreService.getWorkerTrade(widget.uid);
      final location = await _firestoreService.getWorkerLocation(widget.uid);
      if (!mounted) return;
      setState(() {
        _trade = trade;
        _workerLocation = location;
        _loadingProfile = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _trade = '';
        _workerLocation = null;
        _loadingProfile = false;
      });
    }
  }

  Future<void> _acceptJob(BuildContext context, String jobId) async {
    final hasActive = await _firestoreService.hasAcceptedJob(widget.uid);
    if (hasActive) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Finish your current job before accepting a new one')),
      );
      return;
    }
    try {
      await _firestoreService.acceptJob(
          jobId: jobId, workerId: widget.uid);
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.jobAccepted)),
      );
    } catch (e) {
      if (!context.mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.failedToAcceptJob('$e'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loadingProfile) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(strokeWidth: 2),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.findingWorkersNearYou,
                style: AppTextStyles.caption
                    .copyWith(color: context.onSurfaceVariant)),
          ],
        ),
      );
    }

    if (_trade == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off_outlined,
                size: 48, color: context.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.workerProfileNotFound,
                style: AppTextStyles.body
                    .copyWith(color: context.onSurfaceVariant)),
          ],
        ),
      );
    }

    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestoreService.getOpenJobsForWorkerStream(widget.uid),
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
                  Text(l10n.errorText('${snapshot.error}'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption
                          .copyWith(color: context.onSurfaceVariant)),
                ],
              ),
            );
          }
          final jobs = snapshot.data?.docs ?? <QueryDocumentSnapshot>[];

          jobs.sort((a, b) {
            final dataA = a.data() as Map<String, dynamic>;
            final dataB = b.data() as Map<String, dynamic>;
            final tsA = dataA['createdAt'] as Timestamp?;
            final tsB = dataB['createdAt'] as Timestamp?;
            if (tsA == null || tsB == null) return 0;
            return tsB.compareTo(tsA);
          });

          if (jobs.isEmpty) {
            return _buildEmptyState(context, l10n);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Section header ──────────────────────────────────────────
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md,
                      AppSpacing.md, AppSpacing.md, AppSpacing.sm),
                  child: Row(
                    children: [
                      Text('Open Jobs', style: AppTextStyles.heading),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.chipGreen.withValues(alpha: 0.12),
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text('${jobs.length}',
                            style: AppTextStyles.badge
                                .copyWith(color: AppColors.chipGreen)),
                      ),
                    ],
                  ),
                ),
              ),
              // ── List ────────────────────────────────────────────────────
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
                  itemCount: jobs.length,
                  itemBuilder: (context, index) {
                    final data =
                        jobs[index].data() as Map<String, dynamic>;
                    final jobId = jobs[index].id;
                    final trade = data['trade'] as String? ?? '';
                    final description =
                        data['description'] as String? ?? '';
                    final urgency = data['urgency'] as String? ?? '';
                    final jobLocation = data['location'] as GeoPoint?;
                    final price = (data['price'] as num?)?.toDouble();

                    String distanceStr = '';
                    if (_workerLocation != null && jobLocation != null) {
                      final km = _firestoreService.calculateHaversineDistance(
                          _workerLocation!, jobLocation);
                      distanceStr = km < 1
                          ? '${(km * 1000).toStringAsFixed(0)} m'
                          : '${km.toStringAsFixed(1)} km';
                    }

                    return _AnimatedFeedCard(
                      index: index,
                      child: _WorkerJobCard(
                        uid: widget.uid,
                        jobId: jobId,
                        trade: trade,
                        description: description,
                        urgency: urgency,
                        distanceStr: distanceStr,
                        price: price,
                        onAccept: () => _acceptJob(context, jobId),
                        firestoreService: _firestoreService,
                        l10n: l10n,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSkeletonLoader(BuildContext context) {
    final skeletonColor =
        context.isDark ? AppColors.darkSkeleton : AppColors.skeleton;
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
                  _SkeletonBox(width: 60, height: 26, color: skeletonColor),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _SkeletonBox(
                  width: double.infinity, height: 16, color: skeletonColor),
              const SizedBox(height: AppSpacing.sm),
              _SkeletonBox(width: 80, height: 14, color: skeletonColor),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: _SkeletonBox(
                    width: 100, height: 38, color: skeletonColor),
              ),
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
            child: const Icon(Icons.search_off_rounded,
                size: 48, color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.noOpenJobsRightNow,
              style: AppTextStyles.subheading),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'New jobs matched to your trade will appear here.',
            textAlign: TextAlign.center,
            style:
                AppTextStyles.caption.copyWith(color: context.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Animated feed card wrapper (staggered fade + slide)
// ────────────────────────────────────────────────────────────────────────────
class _AnimatedFeedCard extends StatefulWidget {
  final int index;
  final Widget child;
  const _AnimatedFeedCard({required this.index, required this.child});

  @override
  State<_AnimatedFeedCard> createState() => _AnimatedFeedCardState();
}

class _AnimatedFeedCardState extends State<_AnimatedFeedCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
            begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.index * 70), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _fade,
        child: SlideTransition(position: _slide, child: widget.child),
      );
}

// ────────────────────────────────────────────────────────────────────────────
// Worker job card with inline counter-offer expand
// ────────────────────────────────────────────────────────────────────────────
class _WorkerJobCard extends StatefulWidget {
  final String uid;
  final String jobId;
  final String trade;
  final String description;
  final String urgency;
  final String distanceStr;
  final double? price;
  final VoidCallback onAccept;
  final FirestoreService firestoreService;
  final AppLocalizations l10n;

  const _WorkerJobCard({
    required this.uid,
    required this.jobId,
    required this.trade,
    required this.description,
    required this.urgency,
    required this.distanceStr,
    required this.price,
    required this.onAccept,
    required this.firestoreService,
    required this.l10n,
  });

  @override
  State<_WorkerJobCard> createState() => _WorkerJobCardState();
}

class _WorkerJobCardState extends State<_WorkerJobCard>
    with SingleTickerProviderStateMixin {
  bool _offerExpanded = false;
  late final AnimationController _expandCtrl;
  late final Animation<double> _expandAnim;

  final _priceController = TextEditingController();
  final _noteController = TextEditingController();
  bool _sendingOffer = false;

  @override
  void initState() {
    super.initState();
    _expandCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _expandAnim = CurvedAnimation(
        parent: _expandCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _expandCtrl.dispose();
    _priceController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _toggleOffer() {
    setState(() => _offerExpanded = !_offerExpanded);
    if (_offerExpanded) {
      _expandCtrl.forward();
    } else {
      _expandCtrl.reverse();
    }
  }

  Future<void> _sendOffer() async {
    final hasActive =
        await widget.firestoreService.hasAcceptedJob(widget.uid);
    if (hasActive) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'Finish your current job before sending a counter-offer')));
      return;
    }
    final price = double.tryParse(_priceController.text);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.l10n.invalidPriceError)));
      return;
    }
    setState(() => _sendingOffer = true);
    try {
      await widget.firestoreService.createOffer(
        jobId: widget.jobId,
        workerId: widget.uid,
        offeredPrice: price,
        note: _noteController.text,
      );
      if (!context.mounted) return;
      _priceController.clear();
      _noteController.clear();
      _toggleOffer();
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.l10n.offerSent)));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(widget.l10n.failedToSendOffer('$e'))));
    } finally {
      if (mounted) setState(() => _sendingOffer = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tradeColor = tradeColors[widget.trade] ?? AppColors.primary;
    final isUrgent = widget.urgency == 'Now';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: context.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Card body ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: trade pill + distance pill
                Row(
                  children: [
                    _Pill(
                      icon: tradeIcons[widget.trade] ?? Icons.build_rounded,
                      label: capitalize(widget.trade),
                      color: tradeColor,
                    ),
                    const Spacer(),
                    if (widget.distanceStr.isNotEmpty)
                      _Pill(
                        icon: Icons.location_on_rounded,
                        label: widget.distanceStr,
                        color: AppColors.chipGreen,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(widget.description, style: AppTextStyles.bodyEmph),
                const SizedBox(height: AppSpacing.sm),
                // Meta row
                Row(
                  children: [
                    Icon(
                      isUrgent
                          ? Icons.flash_on_rounded
                          : Icons.schedule_rounded,
                      size: 15,
                      color: isUrgent
                          ? AppColors.chipOrange
                          : context.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(widget.urgency,
                        style: AppTextStyles.caption.copyWith(
                            color: context.onSurfaceVariant)),
                    if (widget.price != null && widget.price! > 0) ...[
                      const SizedBox(width: AppSpacing.md),
                      Icon(Icons.payments_outlined,
                          size: 15, color: context.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(
                          'Rs. ${widget.price!.toStringAsFixed(0)}',
                          style: AppTextStyles.caption.copyWith(
                              color: context.onSurfaceVariant)),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                // Action buttons row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: context.divider),
                          foregroundColor: context.onSurface,
                          padding:
                              const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        onPressed: _toggleOffer,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _offerExpanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.price_change_outlined,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(widget.l10n.counterOffer,
                                style: AppTextStyles.badge.copyWith(
                                    color: context.onSurface,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        onPressed: widget.onAccept,
                        child: Text(widget.l10n.accept,
                            style: AppTextStyles.badge.copyWith(
                                color: Colors.white, fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // ── Inline counter-offer expansion ─────────────────────────────
          SizeTransition(
            sizeFactor: _expandAnim,
            alignment: Alignment.topCenter,
            child: Container(
              decoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.surfaceVariant,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(AppRadius.card),
                  bottomRight: Radius.circular(AppRadius.card),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Divider(height: 1, color: context.divider),
                  const SizedBox(height: AppSpacing.md),
                  Text('Counter Offer',
                      style: AppTextStyles.badge
                          .copyWith(color: context.onSurfaceVariant)),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _priceController,
                    decoration: InputDecoration(
                      labelText: widget.l10n.price,
                      prefixIcon: const Icon(Icons.payments_outlined,
                          size: 18),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: _noteController,
                    decoration: InputDecoration(
                        labelText: widget.l10n.note,
                        prefixIcon:
                            const Icon(Icons.notes_rounded, size: 18)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppRadius.sm),
                        ),
                      ),
                      onPressed: _sendingOffer ? null : _sendOffer,
                      child: _sendingOffer
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white),
                            )
                          : Text(widget.l10n.sendOffer,
                              style: AppTextStyles.bodyEmph
                                  .copyWith(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────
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
