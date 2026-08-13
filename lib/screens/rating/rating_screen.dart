import 'package:flutter/material.dart';
import 'package:handymatch/generated/app_localizations.dart';
import '../../services/firestore_service.dart';
import '../../constants/app_theme.dart';

class RatingScreen extends StatefulWidget {
  final String uid;
  final String jobId;
  final String ratedUserId;
  final String title;
  const RatingScreen({
    super.key,
    required this.uid,
    required this.jobId,
    required this.ratedUserId,
    this.title = 'Rate Your Experience',
  });

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  final _firestoreService = FirestoreService();
  final _commentController = TextEditingController();
  int _stars = 0;
  bool _submitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_stars == 0) return;
    setState(() => _submitting = true);
    try {
      await _firestoreService.submitRating(
        jobId: widget.jobId,
        raterId: widget.uid,
        ratedUserId: widget.ratedUserId,
        stars: _stars,
        comment: _commentController.text.trim(),
      );
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.ratingSubmitted)),
      );
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.failedToSubmitRating('$e'))),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final starLabels = [l10n.poor, l10n.fair, l10n.good, l10n.veryGood, l10n.excellent];

    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.starActive.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.star_half,
                          size: 48, color: AppColors.starActive),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.howWasExperience,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg + AppSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final star = index + 1;
                        return GestureDetector(
                          onTap: _submitting
                              ? null
                              : () => setState(() => _stars = star),
                          child: Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                star <= _stars
                                    ? Icons.star
                                    : Icons.star_border,
                                key: ValueKey('star_$star$_stars'),
                                size: 44,
                                color: star <= _stars
                                    ? AppColors.starActive
                                    : AppColors.starInactive,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      _stars == 0
                          ? l10n.tapStarToRate
                          : '$_stars / 5 - ${starLabels[_stars - 1]}',
                      style: TextStyle(
                        fontSize: 15,
                        color: _stars == 0
                            ? context.onSurfaceVariant
                            : AppColors.starActive,
                        fontWeight: _stars == 0
                            ? FontWeight.normal
                            : FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: l10n.shareExperience,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        prefixIcon: const Icon(Icons.edit_outlined),
                        filled: true,
                        fillColor:
                            Theme.of(context).colorScheme.surfaceContainerLow,
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.xl + AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed:
                            _stars == 0 || _submitting ? null : _submit,
                        child: _submitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : Text(
                                AppLocalizations.of(context)!.submitRating),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
