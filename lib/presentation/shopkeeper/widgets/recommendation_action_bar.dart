import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/colors.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../data/models/insight_model.dart';
import '../../../../presentation/providers/shopkeeper_providers.dart';

/// Shared interactive owner action bar for recommendations.
/// Enforces neutral status transitions via `update_recommendation_action_rpc`.
class RecommendationActionBar extends ConsumerWidget {
  final RecommendationModel recommendation;

  const RecommendationActionBar({
    super.key,
    required this.recommendation,
  });

  @override
  Widget build(final BuildContext context, final WidgetRef ref) {
    final status = recommendation.status;
    if (status != 'approved' && status != 'in_progress' && status != 'completed') {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        if (status == 'approved')
          FilledButton.tonalIcon(
            onPressed: () => _handleTransition(context, ref, 'in_progress'),
            icon: const Icon(Icons.play_arrow_rounded, size: 16),
            label: Text(l10n.t('rec_start')),
          ),
        if (status == 'approved' || status == 'in_progress')
          FilledButton.icon(
            onPressed: () => _promptNoteAndTransition(
              context,
              ref,
              targetStatus: 'completed',
              title: 'Mark Action Completed',
              hint: 'Optional: share what you changed (e.g., launched weekday combo)',
              required: false,
            ),
            icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
            label: Text(l10n.t('rec_complete')),
          ),
        if (status == 'approved' || status == 'in_progress')
          OutlinedButton.icon(
            onPressed: () => _promptNoteAndTransition(
              context,
              ref,
              targetStatus: 'cancelled',
              title: 'Decline Recommendation',
              hint: 'Brief reason (required), e.g., staff shortage or seasonal constraint',
              required: true,
            ),
            icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.danger),
            label: Text(
              l10n.t('rec_decline'),
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        if (status == 'completed')
          TextButton.icon(
            onPressed: () => _handleTransition(context, ref, 'in_progress'),
            icon: const Icon(Icons.replay_rounded, size: 16),
            label: const Text('Reopen'),
          ),
      ],
    );
  }

  Future<void> _handleTransition(
    final BuildContext context,
    final WidgetRef ref,
    final String targetStatus, {
    final String? note,
  }) async {
    final res = await ref.read(recommendationsProvider.notifier).updateRecommendationStatus(
          recommendationId: recommendation.id,
          newStatus: targetStatus,
          note: note,
        );

    if (!context.mounted) return;
    res.fold(
      (final failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not update recommendation: ${failure.message}'),
            backgroundColor: AppColors.danger,
          ),
        );
      },
      (final _) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to ${targetStatus.replaceAll('_', ' ')}.'),
            backgroundColor: AppColors.success,
          ),
        );
      },
    );
  }

  Future<void> _promptNoteAndTransition(
    final BuildContext context,
    final WidgetRef ref, {
    required final String targetStatus,
    required final String title,
    required final String hint,
    required final bool required,
  }) async {
    final controller = TextEditingController();
    final submitted = await showDialog<String>(
      context: context,
      builder: (final dialogCtx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (required && text.isEmpty) {
                ScaffoldMessenger.of(dialogCtx).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a brief reason.'),
                    backgroundColor: AppColors.warning,
                  ),
                );
                return;
              }
              Navigator.pop(dialogCtx, text);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (submitted == null || !context.mounted) return;
    await _handleTransition(
      context,
      ref,
      targetStatus,
      note: submitted.isEmpty ? null : submitted,
    );
  }
}
