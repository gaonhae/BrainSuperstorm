import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:brain_superstorm/l10n/generated/app_localizations.dart';
import 'package:brain_superstorm/core/constants/app_colors.dart';
import 'package:brain_superstorm/core/constants/app_styles.dart';
import 'package:brain_superstorm/core/utils/extensions.dart';
import 'package:brain_superstorm/features/home/view_models/home_view_model.dart';
import 'package:brain_superstorm/models/match_result.dart';

class MatchResultCard extends StatelessWidget {
  final MatchResult match;
  final String sourceIdeaId;
  final int resultIndex;
  final int matchIndex;

  const MatchResultCard({
    super.key,
    required this.match,
    required this.sourceIdeaId,
    required this.resultIndex,
    required this.matchIndex,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyles.cardBorderRadius),
          side: const BorderSide(color: AppColors.divider),
        ),
        child: Padding(
          padding: AppStyles.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                match.content,
                style: AppStyles.bodyMedium,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        match.createdAt.toRelativeTime(),
                        style: AppStyles.bodySmall,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.linkCount(match.linkCount),
                        style: AppStyles.bodySmall,
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () => _onToggleLink(context, l10n),
                    icon: Icon(
                      match.isLinked ? Icons.link : Icons.link_off,
                      size: 18,
                      color:
                          match.isLinked ? AppColors.linked : AppColors.unlinked,
                    ),
                    label: Text(
                      match.isLinked ? l10n.unlinkAction : l10n.linkAction,
                      style: TextStyle(
                        color: match.isLinked
                            ? AppColors.linked
                            : AppColors.unlinked,
                        fontSize: 13,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onToggleLink(BuildContext context, AppLocalizations l10n) {
    final HomeViewModel viewModel = context.read<HomeViewModel>();
    viewModel.toggleLink(
      resultIndex,
      matchIndex,
      sourceIdeaId,
      match.id,
      match.isLinked,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          match.isLinked ? l10n.unlinkedToast : l10n.linkedToast,
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
