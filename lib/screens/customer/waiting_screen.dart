import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/firestore_service.dart';
import '../../models/offer_model.dart';
import '../chat/chat_screen.dart';
import '../rating/rating_screen.dart';
import 'customer_home_screen.dart';
import '../../constants/app_theme.dart';

// ────────────────────────────────────────────────────────────────────────────
// Favourite toggle button
// ────────────────────────────────────────────────────────────────────────────
class _FavoriteButton extends StatefulWidget {
  final String customerUid;
  final String workerUid;
  const _FavoriteButton(
      {required this.customerUid, required this.workerUid});

  @override
  State<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<_FavoriteButton> {
  final _firestoreService = FirestoreService();
  late Future<bool> _isSaved;

  @override
  void initState() {
    super.initState();
    _isSaved = _firestoreService.isWorkerSaved(
        widget.customerUid, widget.workerUid);
  }

  Future<void> _toggle() async {
    final saved = await _isSaved;
    if (saved) {
      await _firestoreService.removeSavedWorker(
          widget.customerUid, widget.workerUid);
    } else {
      await _firestoreService.addSavedWorker(
          widget.customerUid, widget.workerUid);
    }
    setState(() {
      _isSaved = _firestoreService.isWorkerSaved(
          widget.customerUid, widget.workerUid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _isSaved,
      builder: (context, snapshot) {
        final saved = snapshot.data ?? false;
        return IconButton(
          icon: Icon(
            saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: saved ? AppColors.error : context.onSurfaceVariant,
            size: 20,
          ),
          onPressed: _toggle,
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
        );
      },
    );
  }
}

// ────────────────────────────────────────────────────────────────────────────
// Main screen
// ────────────────────────────────────────────────────────────────────────────
class WaitingScreen extends StatelessWidget {
  final String uid;
  final String jobId;
  const WaitingScreen(
      {super.key, required this.uid, required this.jobId});

  void _markComplete(
      BuildContext context, String acceptedWorkerId) async {
    final firestoreService = FirestoreService();
    final l10n = AppLocalizations.of(context)!;
    try {
      await firestoreService.completeJob(jobId);
      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => RatingScreen(
            uid: uid,
            jobId: jobId,
            ratedUserId: acceptedWorkerId,
            title: l10n.rate,
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.failedToCompleteJob)));
    }
  }

  Widget _buildOfferCard(
      BuildContext context, String jobId, Offer offer) {
    final firestoreService = FirestoreService();
    final isPending = offer.status == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: context.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Rs. ${offer.offeredPrice.toStringAsFixed(0)}',
                    style: AppTextStyles.bodyEmph),
                if (offer.note.isNotEmpty)
                  Text(offer.note,
                      style: AppTextStyles.caption.copyWith(
                          color: context.onSurfaceVariant)),
              ],
            ),
          ),
          if (isPending) ...[
            GestureDetector(
              onTap: () => firestoreService.acceptOffer(
                jobId: jobId,
                offerId: offer.id,
                workerId: offer.workerId,
                offeredPrice: offer.offeredPrice,
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.chipGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text('Accept',
                    style: AppTextStyles.badge
                        .copyWith(color: AppColors.chipGreen)),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            GestureDetector(
              onTap: () => firestoreService.updateOfferStatus(
                jobId: jobId,
                offerId: offer.id,
                status: 'rejected',
              ),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text('Reject',
                    style: AppTextStyles.badge
                        .copyWith(color: AppColors.error)),
              ),
            ),
          ] else
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: context.isDark
                    ? AppColors.darkSurfaceVariant
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(capitalize(offer.status),
                  style: AppTextStyles.badge
                      .copyWith(color: context.onSurfaceVariant)),
            ),
        ],
      ),
    );
  }

  Widget _buildOffersList(BuildContext context, String jobId) {
    final firestoreService = FirestoreService();
    return StreamBuilder<QuerySnapshot>(
      stream: firestoreService.getOffersStream(jobId),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const SizedBox.shrink();
        }
        final offers = snapshot.data!.docs
            .map((doc) => Offer.fromFirestore(doc))
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Text('Incoming Offers',
                  style: AppTextStyles.badge.copyWith(
                      color: context.onSurfaceVariant)),
            ),
            ...offers
                .map((offer) =>
                    _buildOfferCard(context, jobId, offer))
                ,
            const SizedBox(height: AppSpacing.sm),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    final l10n = AppLocalizations.of(context)!;

    return StreamBuilder<DocumentSnapshot>(
      stream: firestoreService.getJobStream(jobId),
      builder: (context, snapshot) {
        // ── Loading ────────────────────────────────────────────────────
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.jobPosted)),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(strokeWidth: 2),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.loadingJobDetails,
                      style: AppTextStyles.caption
                          .copyWith(color: context.onSurfaceVariant)),
                ],
              ),
            ),
          );
        }

        // ── Error ──────────────────────────────────────────────────────
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline,
                      size: 48, color: AppColors.error),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.somethingWentWrong('${snapshot.error}'),
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption
                          .copyWith(color: context.onSurfaceVariant)),
                ],
              ),
            ),
          );
        }

        final data = snapshot.data?.data() as Map<String, dynamic>?;
        final status = data?['status'] as String? ?? 'open';
        final acceptedWorkerId = data?['acceptedWorkerId'] as String?;

        // ── Accepted (in-progress) ──────────────────────────────────────
        if (status == 'accepted') {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.jobInProgress)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.chipGreen.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.construction_rounded,
                          size: 56, color: AppColors.chipGreen),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.jobInProgress,
                        style: AppTextStyles.heading),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.workerAcceptedJob,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                          color: context.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: 260,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        icon: const Icon(Icons.chat_rounded),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ChatScreen(uid: uid, jobId: jobId),
                            ),
                          );
                        },
                        label: Text(l10n.chatWithWorker),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: 260,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.chipGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        icon: const Icon(Icons.check_circle_rounded),
                        onPressed: acceptedWorkerId != null
                            ? () =>
                                _markComplete(context, acceptedWorkerId)
                            : null,
                        label: Text(l10n.markComplete),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: 260,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: context.divider),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    CustomerHomeScreen(uid: uid)),
                            (_) => false,
                          );
                        },
                        child: Text(l10n.backToHome),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // ── Completed ──────────────────────────────────────────────────
        if (status == 'completed') {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.jobCompleted)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.chipGreen.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check_circle_rounded,
                          size: 56, color: AppColors.chipGreen),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.jobCompleted,
                        style: AppTextStyles.heading),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.jobMarkedComplete,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body.copyWith(
                          color: context.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: 260,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: context.divider),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    CustomerHomeScreen(uid: uid)),
                            (_) => false,
                          );
                        },
                        child: Text(l10n.backToHome),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // ── Open — notifying workers ────────────────────────────────────
        final matchedRaw = data?['matchedWorkers'];
        final matchedWorkerIds = (matchedRaw is List)
            ? matchedRaw.whereType<String>().toList()
            : <String>[];
        final jobLocation = data?['location'] as GeoPoint?;

        return Scaffold(
          appBar: AppBar(title: Text(l10n.notifyingNearbyWorkers)),
          body: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                // ── Radar icon + headline ──────────────────────────────
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.radar_rounded,
                      size: 48, color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.notifyingNearbyWorkers,
                  style: AppTextStyles.heading
                      .copyWith(color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.searchingWorkers,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.caption
                      .copyWith(color: context.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.md),

                // ── Offers list ────────────────────────────────────────
                _buildOffersList(context, jobId),

                // ── Worker cards ───────────────────────────────────────
                if (matchedWorkerIds.isNotEmpty)
                  Expanded(
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: firestoreService
                          .getWorkersByIds(matchedWorkerIds),
                      builder: (context, workerSnapshot) {
                        if (workerSnapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(
                                    strokeWidth: 2),
                                const SizedBox(height: AppSpacing.md),
                                Text(l10n.loadingWorkerDetails,
                                    style: AppTextStyles.caption.copyWith(
                                        color: context.onSurfaceVariant)),
                              ],
                            ),
                          );
                        }
                        if (workerSnapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.wifi_off_rounded,
                                    size: 48, color: AppColors.error),
                                const SizedBox(height: AppSpacing.md),
                                Text(l10n.couldNotLoadWorkerDetails,
                                    style: AppTextStyles.caption.copyWith(
                                        color: context.onSurfaceVariant)),
                              ],
                            ),
                          );
                        }
                        final workers = workerSnapshot.data ?? [];
                        if (workers.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.person_off_outlined,
                                    size: 48,
                                    color: context.onSurfaceVariant),
                                const SizedBox(height: AppSpacing.md),
                                Text(l10n.noWorkerDetailsFound,
                                    style: AppTextStyles.caption.copyWith(
                                        color: context.onSurfaceVariant)),
                              ],
                            ),
                          );
                        }
                        return ListView.builder(
                          itemCount: workers.length,
                          itemBuilder: (context, index) {
                            final w = workers[index];
                            final name =
                                w['name'] as String? ?? 'Worker';
                            final trade =
                                w['trade'] as String? ?? '';
                            final wLoc =
                                w['location'] as GeoPoint?;
                            final tradeColor =
                                tradeColors[trade] ?? AppColors.primary;

                            String distStr = '';
                            if (jobLocation != null &&
                                wLoc != null) {
                              final km = firestoreService
                                  .calculateHaversineDistance(
                                      jobLocation, wLoc);
                              distStr = km < 1
                                  ? '${(km * 1000).toStringAsFixed(0)} m away'
                                  : '${km.toStringAsFixed(1)} km away';
                            }

                            return Container(
                              margin: const EdgeInsets.only(
                                  bottom: AppSpacing.sm),
                              padding:
                                  const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: context.surface,
                                borderRadius: BorderRadius.circular(
                                    AppRadius.card),
                                border:
                                    Border.all(color: context.divider),
                              ),
                              child: Row(
                                children: [
                                  // Trade avatar
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: tradeColor
                                          .withValues(alpha: 0.12),
                                      borderRadius:
                                          BorderRadius.circular(
                                              AppRadius.md),
                                    ),
                                    child: Icon(
                                        tradeIcons[trade] ??
                                            Icons.person_rounded,
                                        color: tradeColor,
                                        size: 22),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  // Name + meta
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(name,
                                            style:
                                                AppTextStyles.bodyEmph),
                                        if (distStr.isNotEmpty)
                                          Row(
                                            children: [
                                              Icon(
                                                  Icons
                                                      .location_on_rounded,
                                                  size: 12,
                                                  color: AppColors
                                                      .chipGreen),
                                              const SizedBox(width: 3),
                                              Text(distStr,
                                                  style: AppTextStyles
                                                      .caption
                                                      .copyWith(
                                                          color: AppColors
                                                              .chipGreen)),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                  // Actions
                                  Row(
                                    children: [
                                      _FavoriteButton(
                                          customerUid: uid,
                                          workerUid:
                                              w['uid'] as String? ??
                                                  ''),
                                      const SizedBox(width: 4),
                                      Container(
                                        padding: const EdgeInsets.all(7),
                                        decoration: BoxDecoration(
                                          color: AppColors.chipGreen
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(
                                                  AppRadius.sm),
                                        ),
                                        child: const Icon(
                                            Icons
                                                .notifications_active_rounded,
                                            color: AppColors.chipGreen,
                                            size: 18),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  )
                else
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person_off_outlined,
                              size: 48,
                              color: context.onSurfaceVariant),
                          const SizedBox(height: AppSpacing.md),
                          Text(l10n.noWorkersForTrade,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.caption.copyWith(
                                  color: context.onSurfaceVariant)),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: context.divider),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                CustomerHomeScreen(uid: uid)),
                        (_) => false,
                      );
                    },
                    child: Text(l10n.backToHome),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
