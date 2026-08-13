import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/firestore_service.dart';
import 'post_job_screen.dart';
import 'waiting_screen.dart';
import '../../constants/app_theme.dart';

class CustomerHistoryScreen extends StatelessWidget {
  final String uid;
  const CustomerHistoryScreen({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('History'),
          bottom: TabBar(
            tabs: const [
              Tab(text: 'Past Jobs'),
              Tab(text: 'Saved Workers'),
            ],
            labelColor: AppColors.primary,
            unselectedLabelColor: context.onSurfaceVariant,
            indicatorColor: AppColors.primary,
          ),
        ),
        body: TabBarView(
          children: [
            _PastJobsTab(uid: uid),
            _SavedWorkersTab(uid: uid),
          ],
        ),
      ),
    );
  }
}

class _PastJobsTab extends StatelessWidget {
  final String uid;
  const _PastJobsTab({required this.uid});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return StreamBuilder<QuerySnapshot>(
      stream: firestoreService.getCustomerJobsStream(uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppColors.error),
                const SizedBox(height: AppSpacing.md),
                Text('Could not load history',
                    style: TextStyle(color: context.onSurfaceVariant)),
              ],
            ),
          );
        }

        final jobs = snapshot.data?.docs ?? [];
        final completedJobs = jobs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return data['status'] == 'completed';
        }).toList();

        if (completedJobs.isEmpty) {
          return _buildEmpty(context,
              icon: Icons.history,
              title: 'No completed jobs',
              subtitle: 'Jobs you complete will appear here');
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: completedJobs.length,
          itemBuilder: (context, index) {
            final doc = completedJobs[index];
            final data = doc.data() as Map<String, dynamic>;
            final jobId = doc.id;
            final trade = data['trade'] as String? ?? '';
            final description = data['description'] as String? ?? '';
            final workerId = data['acceptedWorkerId'] as String? ?? '';
            final ts = data['createdAt'] as Timestamp?;
            final dateStr = ts != null
                ? _formatDate(
                    DateTime.fromMillisecondsSinceEpoch(
                        ts.millisecondsSinceEpoch))
                : '';

            return FutureBuilder<_JobDetailData>(
              future: _loadJobDetail(
                  firestoreService, workerId, jobId, uid, trade),
              builder: (context, futureSnapshot) {
                final detail = futureSnapshot.data;
                final workers = detail?.workers ?? [];
                final ratingData = detail?.rating ?? {};
                final workerName =
                    workers.isNotEmpty ? workers[0]['name'] as String? ?? 'Worker' : 'Worker';
                final workerTrade =
                    workers.isNotEmpty ? workers[0]['trade'] as String? ?? trade : trade;
                final stars = (ratingData['stars'] as num?)?.toInt() ?? 0;

                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              WaitingScreen(uid: uid, jobId: jobId),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    AppColors.primary.withValues(alpha: 0.1),
                                radius: 18,
                                child:
                                    Icon(tradeIcons[workerTrade] ?? Icons.person,
                                        color: AppColors.primary, size: 20),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(workerName,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15)),
                                    Text(capitalize(workerTrade),
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: context.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              if (stars > 0)
                                Row(
                                  children: [
                                    const Icon(Icons.star,
                                        color: AppColors.starActive,
                                        size: 18),
                                    const SizedBox(width: 2),
                                    Text('$stars',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                            ],
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 14,
                                    color: context.onSurfaceVariant)),
                          ],
                          if (dateStr.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs + 2),
                            Row(
                              children: [
                                Icon(Icons.calendar_today,
                                    size: 14,
                                    color: context.onSurfaceVariant),
                                const SizedBox(width: 4),
                                Text(dateStr,
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: context.onSurfaceVariant)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmpty(BuildContext context,
      {required IconData icon, required String title, required String subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.onSurface)),
            const SizedBox(height: AppSpacing.sm),
            Text(subtitle,
                style:
                    TextStyle(fontSize: 14, color: context.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }
}

class _SavedWorkersTab extends StatefulWidget {
  final String uid;
  const _SavedWorkersTab({required this.uid});

  @override
  State<_SavedWorkersTab> createState() => _SavedWorkersTabState();
}

class _SavedWorkersTabState extends State<_SavedWorkersTab> {
  final _firestoreService = FirestoreService();
  late Future<List<String>> _savedFuture;

  @override
  void initState() {
    super.initState();
    _savedFuture = _firestoreService.getSavedWorkers(widget.uid);
  }

  void _refresh() {
    setState(() {
      _savedFuture = _firestoreService.getSavedWorkers(widget.uid);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _savedFuture,
      builder: (context, savedSnapshot) {
        if (savedSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (savedSnapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppColors.error),
                const SizedBox(height: AppSpacing.md),
                Text('Could not load saved workers',
                    style: TextStyle(color: context.onSurfaceVariant)),
              ],
            ),
          );
        }

        final workerIds = savedSnapshot.data ?? [];

        if (workerIds.isEmpty) {
          return _buildEmpty(context,
              icon: Icons.favorite_border,
              title: 'No saved workers',
              subtitle: 'Tap the heart icon on a worker to save them');
        }

        return FutureBuilder<List<Map<String, dynamic>>>(
          future: _firestoreService.getWorkersByIds(workerIds),
          builder: (context, workerSnapshot) {
            if (workerSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (workerSnapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AppColors.error),
                    const SizedBox(height: AppSpacing.md),
                    Text('Could not load worker details',
                        style: TextStyle(color: context.onSurfaceVariant)),
                  ],
                ),
              );
            }

            final workers = workerSnapshot.data ?? [];

            if (workers.isEmpty) {
              return _buildEmpty(context,
                  icon: Icons.person_off,
                  title: 'Workers not found',
                  subtitle: 'Saved workers may have deleted their profiles');
            }

            return ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: workers.length,
              itemBuilder: (context, index) {
                final w = workers[index];
                final workerId = w['uid'] as String? ?? '';
                final name = w['name'] as String? ?? 'Worker';
                final trade = w['trade'] as String? ?? '';
                final serviceArea = w['serviceArea'] as String? ?? '';
                final phone = w['phoneNumber'] as String? ?? '';

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor:
                                  AppColors.primary.withValues(alpha: 0.1),
                              radius: 22,
                              child: Icon(tradeIcons[trade] ?? Icons.person,
                                  color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16)),
                                  Text(capitalize(trade),
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: context.onSurfaceVariant)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.favorite,
                                  color: AppColors.error),
                              onPressed: () {
                                _firestoreService
                                    .removeSavedWorker(widget.uid, workerId);
                                _refresh();
                              },
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        if (serviceArea.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 16,
                                  color: context.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(serviceArea,
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: context.onSurfaceVariant)),
                            ],
                          ),
                        ],
                        if (phone.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(Icons.phone_outlined,
                                  size: 16,
                                  color: context.onSurfaceVariant),
                              const SizedBox(width: 4),
                              Text(phone,
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: context.onSurfaceVariant)),
                            ],
                          ),
                        ],
                        const SizedBox(height: AppSpacing.sm + 2),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.replay, size: 18),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => PostJobScreen(
                                          uid: widget.uid,
                                          initialTrade: trade),
                                    ),
                                  );
                                },
                                label: const Text('Rebook',
                                    style: TextStyle(fontSize: 13)),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.person_outline,
                                    size: 18),
                                onPressed: () {
                                  _showWorkerProfile(
                                      context, w, _firestoreService, widget.uid);
                                },
                                label: const Text('View',
                                    style: TextStyle(fontSize: 13)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _showWorkerProfile(BuildContext context, Map<String, dynamic> worker,
      FirestoreService firestoreService, String customerUid) {
    final name = worker['name'] as String? ?? 'Worker';
    final trade = worker['trade'] as String? ?? '';
    final serviceArea = worker['serviceArea'] as String? ?? '';
    final phone = worker['phoneNumber'] as String? ?? '';
    final priceMin = (worker['priceMin'] as num?)?.toDouble() ?? 0;
    final priceMax = (worker['priceMax'] as num?)?.toDouble() ?? 0;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                radius: 32,
                child: Icon(tradeIcons[trade] ?? Icons.person,
                    color: AppColors.primary, size: 36),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: AppSpacing.xs),
              Text(capitalize(trade),
                  style:
                      TextStyle(fontSize: 15, color: context.onSurfaceVariant)),
              const SizedBox(height: AppSpacing.md),
              if (serviceArea.isNotEmpty)
                _infoRow(ctx, Icons.location_on_outlined, serviceArea),
              if (phone.isNotEmpty) _infoRow(ctx, Icons.phone_outlined, phone),
              _infoRow(ctx, Icons.money_outlined,
                  'Rs. $priceMin - Rs. $priceMax'),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.replay),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PostJobScreen(
                            uid: customerUid, initialTrade: trade),
                      ),
                    );
                  },
                  label: const Text('Rebook this Worker'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        );
      },
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.onSurfaceVariant),
          const SizedBox(width: 8),
          Text(text,
              style: TextStyle(fontSize: 14, color: context.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _buildEmpty(BuildContext context,
      {required IconData icon, required String title, required String subtitle}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(title,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.onSurface)),
            const SizedBox(height: AppSpacing.sm),
            Text(subtitle,
                style:
                    TextStyle(fontSize: 14, color: context.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

class _JobDetailData {
  final List<Map<String, dynamic>> workers;
  final Map<String, dynamic> rating;
  _JobDetailData({required this.workers, required this.rating});
}

Future<_JobDetailData> _loadJobDetail(
  FirestoreService service,
  String workerId,
  String jobId,
  String customerUid,
  String fallbackTrade,
) async {
  final workers = await service.getWorkersByIds(
      workerId.isNotEmpty ? [workerId] : []);
  final rating = await service.getRatingForJob(jobId, customerUid);
  return _JobDetailData(workers: workers, rating: rating ?? {});
}
