import 'package:flutter/material.dart';
import 'package:brain_superstorm/l10n/generated/app_localizations.dart';
import 'package:brain_superstorm/core/constants/app_colors.dart';
import 'package:brain_superstorm/core/constants/app_styles.dart';
import 'package:brain_superstorm/core/utils/extensions.dart';
import 'package:brain_superstorm/features/home/models/submission_result.dart';
import 'package:brain_superstorm/features/home/views/widgets/match_result_card.dart';

class SubmissionResultSection extends StatelessWidget {
  final SubmissionResult result;
  final int resultIndex;

  const SubmissionResultSection({
    super.key,
    required this.result,
    required this.resultIndex,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            l10n.resultSectionHeader(
              result.submittedIdea.content.truncate(50),
            ),
            style: AppStyles.labelMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (result.matches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Card(
              color: AppColors.surface,
              child: Padding(
                padding: AppStyles.cardPadding,
                child: Row(
                  children: [
                    const Icon(
                      Icons.lightbulb_outline,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.noMatchesMessage,
                        style: AppStyles.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...result.matches.asMap().entries.map(
                (MapEntry<int, dynamic> entry) => MatchResultCard(
                  match: result.matches[entry.key],
                  sourceIdeaId: result.submittedIdea.id,
                  resultIndex: resultIndex,
                  matchIndex: entry.key,
                ),
              ),
        const Divider(color: AppColors.divider),
      ],
    );
  }
}
